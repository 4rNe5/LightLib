// Claude's Message Batches: requests held for a moment and sent as one
// batch, its progress read from the API's counts, its results handed to
// the requests that wait for them and kept (asked again, even by a new
// client after a restart, a request is not paid for twice), billed at
// half the price. And the queue of books: several books' paragraphs in
// one batch, into each book's translations.

// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:io';

// Package imports:
import 'package:archive/archive.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Project imports:
import 'package:openlib/services/database.dart';
import 'package:openlib/services/sync/sync_notifier.dart';
import 'package:openlib/services/translation/batch_translation_service.dart';
import 'package:openlib/services/translation/book_glossary.dart';
import 'package:openlib/services/translation/book_translation_service.dart';
import 'package:openlib/services/translation/claude/claude_api.dart';
import 'package:openlib/services/translation/claude/claude_batch_api.dart';
import 'package:openlib/services/translation/claude/claude_batch_client.dart';
import 'package:openlib/services/translation/claude/claude_settings.dart';
import 'package:openlib/services/translation/gemini/gemini_api.dart';
import 'package:openlib/services/translation/translation_cache.dart';

class _FakePathProvider extends PathProviderPlatform {
  _FakePathProvider(this.root);
  final String root;
  Future<String> _dir(String name) async {
    final dir = Directory('$root/$name');
    await dir.create(recursive: true);
    return dir.path;
  }

  @override
  Future<String?> getApplicationSupportPath() => _dir('support');
  @override
  Future<String?> getApplicationDocumentsPath() => _dir('documents');
  @override
  Future<String?> getTemporaryPath() => _dir('temp');
  @override
  Future<String?> getLibraryPath() => _dir('library');
}

Map<String, Object?> _said(String text, {int input = 1000, int output = 200}) =>
    {
      'content': [
        {'type': 'text', 'text': text},
      ],
      'stop_reason': 'end_turn',
      'usage': {'input_tokens': input, 'output_tokens': output},
    };

/// The Batches API's stand-in. Each batch is in progress the first time
/// it is asked about, and over the next; [answer] says what each request
/// is answered with (null: errored).
class _Batches implements HttpClientAdapter {
  _Batches(this.answer, {this.reverse = false});
  final Map<String, Object?>? Function(Map params) answer;

  /// Results in the reverse of the order sent (the API keeps no order).
  final bool reverse;

  /// Each batch sent: its requests by custom id.
  final sent = <String, Map<String, Map>>{};
  final asked = <String, int>{};
  final canceled = <String>[];
  final headers = <Map<String, dynamic>>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<List<int>>? requestStream, Future<void>? cancelFuture) async {
    headers.add(options.headers);
    final path = options.uri.path;
    ResponseBody json(Object data, [int status = 200]) =>
        ResponseBody.fromString(jsonEncode(data), status, headers: {
          'content-type': ['application/json'],
        });
    if (options.method == 'POST' && path == '/v1/messages/batches') {
      final id = 'msgbatch_${sent.length + 1}';
      sent[id] = {
        for (final r in (options.data as Map)['requests'] as List)
          (r as Map)['custom_id'] as String: r['params'] as Map,
      };
      return json({
        'id': id,
        'processing_status': 'in_progress',
        'request_counts': {'processing': sent[id]!.length},
      });
    }
    if (options.method == 'POST' && path.endsWith('/cancel')) {
      canceled.add(path.split('/')[4]);
      return json({});
    }
    final parts = path.split('/');
    final id = parts.length > 4 ? parts[4] : '';
    final requests = sent[id];
    if (requests == null) return json({'type': 'error'}, 404);
    if (path.endsWith('/results')) {
      final lines = [
        for (final MapEntry(key: cid, value: params) in requests.entries)
          jsonEncode({
            'custom_id': cid,
            'result': answer(params) == null
                ? {
                    'type': 'errored',
                    'error': {
                      'type': 'error',
                      'error': {'type': 'overloaded_error'},
                    },
                  }
                : {'type': 'succeeded', 'message': answer(params)},
          }),
      ];
      return ResponseBody.fromString(
          (reverse ? lines.reversed : lines).join('\n'), 200);
    }
    final n = asked[id] = (asked[id] ?? 0) + 1;
    final over = n > 1;
    final errored =
        over ? requests.values.where((p) => answer(p) == null).length : 0;
    return json({
      'id': id,
      'processing_status': over ? 'ended' : 'in_progress',
      'request_counts': {
        'processing': over ? 0 : requests.length,
        'succeeded': over ? requests.length - errored : 0,
        'errored': errored,
      },
      if (over)
        'results_url':
            'https://api.anthropic.com/v1/messages/batches/$id/results',
    });
  }

  @override
  void close({bool force = false}) {}
}

/// Every paragraph of a translation request answered in numbered lines,
/// from [korean]; a correction request answered with its drafts.
Map<String, Object?>? _translate(Map params, Map<String, String> korean) {
  final user =
      ((params['messages'] as List).single as Map)['content'] as String;
  final json = jsonDecode(user.substring(user.indexOf('\n') + 1)) as Map;
  final paragraphs = json['paragraphs'] as List?;
  if (paragraphs != null) {
    return _said([
      for (final p in paragraphs)
        '[${(p as Map)['n']}] ${korean[p['text']] ?? '번역문이었다.'}',
    ].join('\n'));
  }
  final items = json['items'] as List? ?? const [];
  return _said([
    for (final i in items) '[${(i as Map)['n']}] ${i['draft'] ?? i['text']}',
  ].join('\n'));
}

List<int> _epub(List<String> paragraphs) {
  final a = Archive()
    ..add(ArchiveFile.bytes('mimetype', ascii.encode('application/epub+zip')))
    ..add(ArchiveFile.string('META-INF/container.xml',
        '<?xml version="1.0"?><container><rootfiles><rootfile full-path="OEBPS/book.opf"/></rootfiles></container>'))
    ..add(ArchiveFile.string(
        'OEBPS/book.opf',
        '<?xml version="1.0"?><package><metadata><dc:title>t</dc:title>'
            '<dc:language>ja</dc:language></metadata>'
            '<manifest><item id="c1" href="c1.xhtml" media-type="application/xhtml+xml"/></manifest>'
            '<spine><itemref idref="c1"/></spine></package>'))
    ..add(ArchiveFile.string(
        'OEBPS/c1.xhtml',
        '<html xmlns="http://www.w3.org/1999/xhtml"><head><title>t</title></head><body>'
            '${[
          for (final p in paragraphs) '<p>$p</p>'
        ].join()}</body></html>'));
  return ZipEncoder().encodeBytes(a);
}

Future<void> _until(bool Function() done,
    {Duration limit = const Duration(seconds: 20)}) async {
  final end = DateTime.now().add(limit);
  while (!done()) {
    if (DateTime.now().isAfter(end)) fail('timed out');
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final settings = ClaudeSettings.instance;
  final sonnet = claudeModelFor('claude-sonnet-5-5');
  late Directory dir;

  // (The database stays open between tests: its folder too.)
  final root = Directory.systemTemp.createTempSync('batch_translation_app');
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    PathProviderPlatform.instance = _FakePathProvider(root.path);
    SyncNotifier.batchTranslation = SilentSyncNotifier();
  });
  tearDownAll(() => root.deleteSync(recursive: true));

  setUp(() {
    dir = Directory.systemTemp.createTempSync('batch_translation');
    settings.debugSet(
        useClaude: true,
        key: 'sk-ant-test',
        workspace: '',
        model: sonnet,
        thinking: GeminiThinking.speed,
        deviceFallback: false,
        polish: false,
        usageBy: {});
  });
  tearDown(() => dir.deleteSync(recursive: true));

  ClaudeBatchClient client(_Batches api,
          {Duration pollEvery = const Duration(milliseconds: 20)}) =>
      ClaudeBatchClient(
        dio: Dio()..httpClientAdapter = api,
        settle: const Duration(milliseconds: 20),
        pollEvery: pollEvery,
        folder: () async => '${dir.path}/batch',
      );

  group('the batch client', () {
    test('requests at once go in one batch; answered when it ends', () async {
      final api =
          _Batches((p) => _said('ok ${(p['messages'] as List).length}'));
      final c = client(api);
      final counts = <ClaudeBatchCounts>[];
      c.addListener(() {
        if (c.batches.isNotEmpty) counts.add(c.batches.first.counts);
      });
      final a = c.generate(system: 's', user: 'one', paragraphs: 3);
      final b = c.generate(system: 's', user: 'two', paragraphs: 2);
      final results = await Future.wait([a, b]);
      expect(results.map((r) => r.text), ['ok 1', 'ok 1']);
      expect(api.sent.length, 1);
      expect(api.sent.values.single.length, 2);
      // The key goes in the header, never in the body.
      expect(api.headers.first['x-api-key'], 'sk-ant-test');
      expect(jsonEncode(api.sent), isNot(contains('sk-ant-test')));
      // The API's counts while it ran.
      expect(counts.any((x) => x.processing == 2 && x.total == 2), isTrue);
      expect(c.batches, isEmpty);
      // Billed at half the price.
      final full = sonnet.cost(2000, 400);
      expect(settings.batchSavedOf(sonnet), closeTo(full / 2, 1e-9));
      expect(settings.costOf(sonnet), closeTo(full / 2, 1e-9));
      expect(settings.usageOf(sonnet).paragraphs, 5);
      c.dispose();
    });

    test('results in another order: each to the request it answers', () async {
      final api = _Batches(
          (p) => _said(
              'for ${((p['messages'] as List).single as Map)['content']}'),
          reverse: true);
      final c = client(api);
      final users = [for (var i = 0; i < 5; i++) 'u$i'];
      final results = await Future.wait(
          [for (final u in users) c.generate(system: 's', user: u)]);
      expect(results.map((r) => r.text), [for (final u in users) 'for $u']);
      expect(api.sent.length, 1);
      c.dispose();
    });

    test('the results file read by custom id, whatever its order', () {
      String line(String id, String text) => jsonEncode({
            'custom_id': id,
            'result': {'type': 'succeeded', 'message': _said(text)},
          });
      final out = parseClaudeBatchResults(
          [line('b', 'second'), line('a', 'first')].join('\n'));
      expect(claudeResult(out['a']!.message!).text, 'first');
      expect(claudeResult(out['b']!.message!).text, 'second');
    });

    test('the same request again is answered from what was kept', () async {
      final api = _Batches((p) => _said('kept'));
      final first = client(api);
      await first.generate(system: 's', user: 'u');
      first.dispose();
      // A new client (the app restarted) finds it on the device.
      final again = client(api);
      expect((await again.generate(system: 's', user: 'u')).text, 'kept');
      expect(api.sent.length, 1);
      again.dispose();
    });

    test('a kept answer comes after a turn of the event loop', () async {
      final api = _Batches((p) => _said('kept'));
      final c = client(api);
      await c.generate(system: 's', user: 'u');
      // A frame due now is drawn before the answer is handed over: a
      // book's every request answered from what was kept must not run
      // its checks back to back (the app froze on six books).
      var turned = false;
      Timer.run(() => turned = true);
      await c.generate(system: 's', user: 'u');
      expect(turned, isTrue);
      c.dispose();
    });

    test('a batch still running after a restart is waited for', () async {
      final api = _Batches((p) => _said('late'));
      // (Closed before it asks how the batch is doing.)
      final first = client(api, pollEvery: const Duration(hours: 1));
      unawaited(
          first.generate(system: 's', user: 'u').then((_) {}, onError: (_) {}));
      // (Once the batch is written down: what a restart reads.)
      final state = File('${dir.path}/batch/state.json');
      await _until(() =>
          state.existsSync() &&
          state.readAsStringSync().contains('msgbatch_1'));
      first.dispose();
      final again = client(api);
      expect((await again.generate(system: 's', user: 'u')).text, 'late');
      expect(api.sent.length, 1, reason: 'not sent a second time');
      again.dispose();
    });

    test('an errored request fails, and is not kept', () async {
      final api = _Batches((p) => null);
      final c = client(api);
      await expectLater(
          c.generate(system: 's', user: 'u'), throwsA(isA<GeminiError>()));
      expect(settings.usageOf(sonnet).requests, 0);
      c.dispose();
    });

    test('a batch id is the request, whatever its key order', () {
      expect(claudeBatchId({'a': 1, 'b': 2}),
          isNot(claudeBatchId({'a': 1, 'b': 3})));
      expect(
          claudeBatchId({'a': 1}), matches(RegExp(r'^[a-zA-Z0-9_-]{1,64}$')));
    });
  });

  group('planning a book', () {
    test('untranslated paragraphs that follow on, each text once', () {
      final texts = ['a', null, 'b', 'c', 'done', 'd', 'a', 'e', 'f', 'g'];
      expect(planBatchChunks(texts, (t) => t == 'done', size: 3), [
        [0, 2, 3],
        [5],
        [7, 8, 9],
      ]);
    });

    test('six paragraphs before, as context', () {
      final texts = [for (var i = 0; i < 10; i++) i == 3 ? null : 't$i'];
      expect(
          batchContextBefore(texts, 9), ['t2', 't4', 't5', 't6', 't7', 't8']);
      expect(batchContextBefore(texts, 0), isEmpty);
    });
  });

  group('the queue', () {
    final service = BatchTranslationService.instance;
    const korean = {
      '花の魔女は笑った。': '꽃의 마녀는 웃었다.',
      '青の魔女が来た。': '푸른 마녀가 왔다.',
      '今日はいい天気だった。': '오늘은 날씨가 좋았다.',
      '魔女集会はまだ先だった。': '마녀 집회는 아직 멀었다.',
    };

    late _Batches api;
    var rounds = 0;

    setUp(() async {
      service.debugReset();
      rounds = 0;
      api = _Batches((p) => _translate(p, korean));
      service
        ..clientOverride = (() => client(api))
        ..folderOverride = (() async => '${dir.path}/batch')
        ..storageOverride = (() async => dir.path)
        ..cacheOverride = ((file, target) => TranslationCache.open(
            bookFileName: file,
            targetLanguage: target,
            modelId: TranslationCache.sharedModelId(lightNovel: true),
            directory: dir))
        ..glossaryOverride = ((_, __, ___) async => BookGlossary.empty)
        ..afterRound = () => rounds++;
      await MyLibraryDb.instance
          .savePreference('translationTargetLanguage', 'ko');
      File('${dir.path}/one.epub')
          .writeAsBytesSync(_epub(['花の魔女は笑った。', '青の魔女が来た。']));
      File('${dir.path}/two.epub')
          .writeAsBytesSync(_epub(['今日はいい天気だった。', '魔女集会はまだ先だった。']));
    });

    tearDown(() async {
      for (final f in ['one.epub', 'two.epub']) {
        (await TranslationCache.open(
                bookFileName: f,
                targetLanguage: 'ko',
                modelId: TranslationCache.sharedModelId(lightNovel: true),
                directory: dir))
            .forget();
      }
      service.debugReset();
    });

    test('two books in one batch, each into its own translations', () async {
      await service.start();
      expect(BookTranslationService.elsewhere('one.epub'), isFalse);
      final added = await service.enqueue([
        (fileName: 'one.epub', title: 'One'),
        (fileName: 'two.epub', title: 'Two'),
      ]);
      expect(added, 2);
      expect(service.holds('one.epub'), isTrue);
      expect(BookTranslationService.elsewhere('two.epub'), isTrue,
          reason: 'the usual translation leaves them');
      await _until(() => rounds == 1);
      expect(api.sent.values.first.length, 2,
          reason: "both books' requests in the first batch");
      for (final job in service.jobs) {
        expect(job.stage, BatchJobStage.done, reason: job.fileName);
        expect((job.done, job.total), (2, 2));
      }
      expect(service.holds('one.epub'), isFalse);
      final cache = await TranslationCache.open(
          bookFileName: 'two.epub',
          targetLanguage: 'ko',
          modelId: TranslationCache.sharedModelId(lightNovel: true),
          directory: dir);
      expect(cache.lookup('今日はいい天気だった。'), '오늘은 날씨가 좋았다.');
      // Kept with the queue.
      final saved =
          jsonDecode(File('${dir.path}/batch/jobs.json').readAsStringSync())
              as List;
      expect(saved.map((j) => (j as Map)['stage']), ['done', 'done']);
      // Queued again: nothing left to send.
      final before = api.sent.length;
      await service.enqueue([(fileName: 'one.epub', title: 'One')]);
      await _until(() => rounds == 2);
      expect(api.sent.length, before);
      await service.clearFinished();
      expect(service.jobs, isEmpty);
    });

    test('what a batch could not do is left, and counted', () async {
      api = _Batches((p) {
        final user =
            ((p['messages'] as List).single as Map)['content'] as String;
        return user.contains('今日') ? null : _translate(p, korean);
      });
      await service.enqueue([
        (fileName: 'one.epub', title: 'One'),
        (fileName: 'two.epub', title: 'Two'),
      ]);
      await _until(() => rounds == 1);
      final two = service.jobFor('two.epub')!;
      expect(two.stage, BatchJobStage.done);
      expect(two.left, 2);
      expect(service.jobFor('one.epub')!.left, 0);
    });

    test('canceled: taken off the queue', () async {
      await service.enqueue([(fileName: 'one.epub', title: 'One')]);
      await service.cancel('one.epub');
      expect(service.holds('one.epub'), isFalse);
      expect(service.jobFor('one.epub')!.stage, BatchJobStage.canceled);
      await _until(() => rounds == 1);
    });
  });
}
