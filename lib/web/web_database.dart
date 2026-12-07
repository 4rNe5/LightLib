// The web's settings and library database: sqlite (WebAssembly) kept in
// IndexedDB, run by a shared worker (sqflite_common_ffi_web).
//
// When that worker cannot start, every call answers
// "Unsupported operation: unsupported result null (null)" and the app
// can do nothing, sync included. The worker fails that way when it cannot
// get sqlite3.wasm (a network that filters it) or cannot open its
// IndexedDB (a store a crash left broken, another version of it). So the
// database is tried once before the app uses it and, when it fails, the
// page finds out why and goes on where it can: in the page itself when it
// is the worker, in a new store when the old one cannot be opened (the
// old one is left as it is; the account gives the library back).

// Dart imports:
import 'dart:async';
import 'dart:js_interop';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:web/web.dart' as web;

/// What went wrong with this browser's database, said to the reader; null
/// while it works as it should.
final webDatabaseProblem = ValueNotifier<String?>(null);

const _defaultStore = 'sqflite_databases';
const _storeKey = 'lightlib.dbStore';

final _ready = Completer<DatabaseFactory>();

/// Tries the database, and when it fails, finds why and what can work;
/// then makes that sqflite's factory. Call once at start, before anything
/// opens a database (MyLibraryDb waits for it: `MyLibraryDb.ready`).
Future<void> prepareWebDatabase({
  Duration timeout = const Duration(seconds: 12),
}) async {
  if (!_ready.isCompleted) _ready.complete(await _choose(timeout));
  databaseFactory = await _ready.future;
}

Future<DatabaseFactory> _choose(Duration timeout) async {
  final store = _storedName() ?? _defaultStore;
  final first = _factory(store, worker: true);
  final error = await _probe(first, timeout);
  if (error == null) {
    return first;
  }
  final why = await diagnoseWebDatabase(store);
  debugPrint('Web database: $error; $why');
  if (!why.wasmOk) {
    webDatabaseProblem.value =
        'sqlite3.wasm을 받지 못했습니다 (${why.wasm}). 이 네트워크나 브라우저가 '
        '막고 있을 수 있습니다: 다른 주소(Cloudflare, GitHub Pages)나 다른 '
        '네트워크에서 열어 보세요.';
    return first;
  }
  if (why.storeOk) {
    // The store opens here: the worker is what fails. The page runs it.
    final inPage = _factory(store, worker: false);
    if (await _probe(inPage, timeout) == null) {
      webDatabaseProblem.value = null;
      return inPage;
    }
  }
  // The store cannot be opened: a new one, the old one left as it is.
  final fresh = 'sqflite_databases_${DateTime.now().millisecondsSinceEpoch}';
  for (final worker in [true, false]) {
    final f = _factory(fresh, worker: worker);
    if (await _probe(f, timeout) == null) {
      _storeName(fresh);
      webDatabaseProblem.value =
          '이 브라우저의 DB를 열 수 없어(${why.store}) 새 DB로 시작했습니다. '
          '책, 읽은 위치, 번역은 동기화로 계정에서 다시 받습니다.';
      return f;
    }
  }
  webDatabaseProblem.value =
      '이 브라우저에서 DB를 열 수 없습니다 ($error; ${why.store}). 다른 '
      '브라우저나 시크릿 창이 아닌 창에서 열어 보세요.';
  return first;
}

DatabaseFactory _factory(String store, {required bool worker}) {
  final options = store == _defaultStore
      ? null
      : SqfliteFfiWebOptions(indexedDbName: store);
  if (worker && options == null) return databaseFactoryFfiWeb;
  return createDatabaseFactoryFfiWeb(
      options: options, noWebWorker: !worker, tag: 'lightlib_$store');
}

/// Null when [factory] opens a database, else what it said.
Future<String?> _probe(DatabaseFactory factory, Duration timeout) async {
  try {
    final db = await factory
        .openDatabase(inMemoryDatabasePath)
        .timeout(timeout);
    await db.close();
    return null;
  } catch (e) {
    return '$e';
  }
}

/// What the page can find out about the database's two parts.
class WebDatabaseDiagnosis {
  WebDatabaseDiagnosis(this.wasm, this.wasmOk, this.store, this.storeOk);

  /// How sqlite3.wasm came: status, type, size.
  final String wasm;
  final bool wasmOk;

  /// How the store opened, or why not.
  final String store;
  final bool storeOk;

  @override
  String toString() => 'wasm: $wasm; store: $store';
}

Future<WebDatabaseDiagnosis> diagnoseWebDatabase(String store) async {
  var wasm = '';
  var wasmOk = false;
  try {
    final r = await web.window.fetch('sqlite3.wasm'.toJS).toDart;
    final type = r.headers.get('content-type') ?? '';
    final bytes = (await r.arrayBuffer().toDart).toDart.lengthInBytes;
    wasm = 'HTTP ${r.status}, $type, $bytes bytes';
    wasmOk = r.ok && type.contains('wasm') && bytes > 100000;
  } catch (e) {
    wasm = 'fetch failed: $e';
  }
  var storeText = '';
  var storeOk = false;
  try {
    final names = [
      for (final d in (await web.window.indexedDB.databases().toDart).toDart)
        d.name,
    ];
    if (!names.contains(store)) {
      // Not made yet: opening it here would make it without its tables.
      storeText = 'none yet';
      storeOk = true;
    } else {
      final done = Completer<String>();
      final request = web.window.indexedDB.open(store);
      request.onsuccess = ((web.Event _) {
        final db = request.result as web.IDBDatabase;
        final stores = db.objectStoreNames;
        final ok = stores.contains('files') && stores.contains('blocks');
        final v = db.version;
        db.close();
        done.complete(ok ? 'v$v' : 'v$v without its tables');
      }).toJS;
      request.onerror = ((web.Event _) {
        final e = request.error;
        done.complete('${e?.name}: ${e?.message}');
      }).toJS;
      request.onblocked = ((web.Event _) {
        if (!done.isCompleted) done.complete('blocked by another tab');
      }).toJS;
      storeText = await done.future.timeout(const Duration(seconds: 5),
          onTimeout: () => 'no answer');
      storeOk = storeText.startsWith('v') && !storeText.contains('without');
    }
  } catch (e) {
    storeText = '$e';
  }
  return WebDatabaseDiagnosis(wasm, wasmOk, storeText, storeOk);
}

String? _storedName() {
  try {
    return web.window.localStorage.getItem(_storeKey);
  } catch (_) {
    return null;
  }
}

void _storeName(String name) {
  try {
    web.window.localStorage.setItem(_storeKey, name);
  } catch (_) {
    // Without storage the next visit tries the old store first again.
  }
}
