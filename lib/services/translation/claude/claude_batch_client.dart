// Claude's requests sent as a batch (Message Batches API: half the
// price, answered within 24 hours) instead of one by one. A request is
// held until no new one has come for a moment, and all that are held go
// in one batch; each is answered when its batch ends. What a batch
// answered is kept on the device by the request's id
// ([claudeBatchId]), so the same request asked again after the app was
// closed gets that answer without being paid for twice, and one in a
// batch still running waits for it.

// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;

// Project imports:
import 'package:openlib/services/heavy_work.dart';
import 'package:openlib/services/logger.dart';
import 'package:openlib/services/storage/app_files.dart';
import 'package:openlib/services/translation/claude/claude_api.dart';
import 'package:openlib/services/translation/claude/claude_batch_api.dart';
import 'package:openlib/services/translation/claude/claude_settings.dart';
import 'package:openlib/services/translation/cloud_engine.dart';
import 'package:openlib/services/translation/gemini/gemini_api.dart';

/// A batch sent and not yet read back.
class ClaudeBatch {
  ClaudeBatch({
    required this.id,
    required this.requestIds,
    required this.created,
    this.counts = const ClaudeBatchCounts(),
  });

  final String id;
  final Set<String> requestIds;
  final DateTime created;
  ClaudeBatchCounts counts;

  Map<String, Object?> toJson() => {
        'id': id,
        'ids': requestIds.toList(),
        'created': created.millisecondsSinceEpoch,
        'counts': counts.toJson(),
      };

  static ClaudeBatch? fromJson(Object? raw) {
    if (raw is! Map || raw['id'] is! String || raw['ids'] is! List) {
      return null;
    }
    return ClaudeBatch(
      id: raw['id'] as String,
      requestIds: {for (final i in raw['ids'] as List) '$i'},
      created: DateTime.fromMillisecondsSinceEpoch(
          raw['created'] is int ? raw['created'] as int : 0),
      counts: ClaudeBatchCounts.fromJson(raw['counts']),
    );
  }
}

class _Waiting {
  _Waiting(this.body, this.paragraphs);
  final Map<String, Object?> body;
  final int paragraphs;
  final List<Completer<GeminiResult>> answers = [];
}

class ClaudeBatchClient extends ChangeNotifier implements CloudClient {
  ClaudeBatchClient({
    Dio? dio,
    ClaudeSettings? settings,
    this.settle = const Duration(seconds: 4),
    this.pollEvery = const Duration(seconds: 30),
    Future<String> Function()? folder,
  })  : _dio = dio ?? Dio(),
        _settings = settings ?? ClaudeSettings.instance,
        _folder = folder ??
            (() async =>
                p.join(await AppFiles.instance.supportPath(), 'claude_batch'));

  static const _url = 'https://api.anthropic.com/v1/messages/batches';
  static const _version = '2023-06-01';

  final Dio _dio;
  final ClaudeSettings _settings;
  final Future<String> Function() _folder;
  final AppLogger _logger = AppLogger();

  /// How long no new request has to come before what is held is sent.
  final Duration settle;

  /// How often a batch still running is asked about.
  Duration pollEvery;

  /// Requests not sent yet, and requests in a batch, by id.
  final Map<String, _Waiting> _held = {};
  final Map<String, _Waiting> _sent = {};
  final List<ClaudeBatch> _batches = [];
  Map<String, Map<String, Object?>> _answers = {};
  Future<void>? _loading;
  Timer? _settleTimer;
  Timer? _pollTimer;
  bool _polling = false;
  Object? _lastError;

  /// Batches sent and not yet read back, oldest first.
  List<ClaudeBatch> get batches => List.unmodifiable(_batches);

  /// Requests waiting for the moment they go in a batch.
  int get held => _held.length;

  /// What went wrong the last time the API was asked (no connection,
  /// the key), or null.
  Object? get lastError => _lastError;

  Map<String, String> get _headers => {
        'x-api-key': _settings.apiKey,
        'anthropic-version': _version,
        if (_settings.workspace.isNotEmpty)
          'anthropic-workspace-id': _settings.workspace,
        if (kIsWeb) 'anthropic-dangerous-direct-browser-access': 'true',
      };

  Future<String> _dir() async {
    final dir = await _folder();
    // (The web's store has no folders to make.)
    if (!kIsWeb) await Directory(dir).create(recursive: true);
    return dir;
  }

  Future<String> _statePath() async => p.join(await _dir(), 'state.json');
  Future<String> _answersPath() async => p.join(await _dir(), 'answers.json');

  /// What was sent and answered before the app was last closed.
  Future<void> load() => _loading ??= () async {
        try {
          final state = await AppFiles.instance.readString(await _statePath());
          if (state != null) {
            final raw = jsonDecode(state);
            if (raw is Map && raw['batches'] is List) {
              _batches
                ..clear()
                ..addAll((raw['batches'] as List)
                    .map(ClaudeBatch.fromJson)
                    .whereType<ClaudeBatch>());
            }
          }
          final answers =
              await AppFiles.instance.readString(await _answersPath());
          if (answers != null) {
            // (Megabytes for a few books: read off the UI thread.)
            _answers = await runHeavy(_answersReader(answers));
          }
        } catch (e) {
          _logger.warning('Batch state not read', tag: 'ClaudeBatch', error: e);
        }
        if (_batches.isNotEmpty) _schedulePoll(Duration.zero);
      }();

  Future<void> _saveState() async {
    try {
      await AppFiles.instance.writeString(
          await _statePath(),
          jsonEncode({
            'batches': [for (final b in _batches) b.toJson()]
          }));
    } catch (e) {
      _logger.warning('Batch state not saved', tag: 'ClaudeBatch', error: e);
    }
  }

  Future<void> _saveAnswers() async {
    try {
      await AppFiles.instance.writeString(await _answersPath(),
          await runHeavy(_answersWriter(Map.of(_answers))));
    } catch (e) {
      _logger.warning('Batch answers not saved', tag: 'ClaudeBatch', error: e);
    }
  }

  /// Forgets the answers kept (every book they were for is done).
  Future<void> forgetAnswers() async {
    await load();
    _answers = {};
    await _saveAnswers();
  }

  @override
  Future<GeminiResult> generate({
    required String system,
    required String user,
    Map<String, Object?>? schema,
    int? maxOutputTokens,
    int paragraphs = 0,
  }) async {
    await load();
    if (_settings.apiKey.isEmpty) {
      throw const GeminiError(GeminiErrorKind.badKey, 'No API key');
    }
    final body = claudeRequest(
      system: system,
      user: user,
      model: _settings.model,
      schema: schema,
      thinking: _settings.thinking,
      maxOutputTokens: maxOutputTokens,
    );
    final id = claudeBatchId(body);
    final kept = _answers[id];
    if (kept != null) {
      // (After a turn of the event loop: a book's every request answered
      // at once from what was kept would run all their checks back to
      // back, with no frame drawn in between.)
      await Future<void>.delayed(Duration.zero);
      return claudeResult(kept);
    }
    final answer = Completer<GeminiResult>();
    final inBatch = _sent[id] ??
        (_batches.any((b) => b.requestIds.contains(id))
            ? _sent[id] = _Waiting(body, paragraphs)
            : null);
    if (inBatch != null) {
      inBatch.answers.add(answer);
    } else {
      (_held[id] ??= _Waiting(body, paragraphs)).answers.add(answer);
      _settleTimer?.cancel();
      _settleTimer = Timer(settle, () => unawaited(_send()));
      notifyListeners();
    }
    return answer.future;
  }

  /// Sends what is held as one batch.
  Future<void> _send() async {
    if (_held.isEmpty) return;
    final requests = Map.of(_held);
    _held.clear();
    try {
      final response = await _dio.post<Object?>(
        _url,
        data: claudeBatchBody(
            {for (final e in requests.entries) e.key: e.value.body}),
        options: Options(
          headers: _headers,
          contentType: 'application/json',
          responseType: ResponseType.json,
          sendTimeout: const Duration(minutes: 2),
          receiveTimeout: const Duration(minutes: 2),
          validateStatus: (_) => true,
        ),
      );
      final status = response.statusCode ?? 0;
      if (status != 200 || response.data is! Map) {
        throw claudeError(status, response.data,
            retryAfter: response.headers.value('retry-after'));
      }
      final json = Map<String, Object?>.from(response.data as Map);
      final batch = ClaudeBatch(
        id: '${json['id']}',
        requestIds: requests.keys.toSet(),
        created: DateTime.now(),
        counts: ClaudeBatchCounts.fromJson(json['request_counts']),
      );
      _batches.add(batch);
      _sent.addAll(requests);
      _lastError = null;
      _logger.info('Claude batch sent', tag: 'ClaudeBatch', metadata: {
        'batch': batch.id,
        'requests': requests.length,
        'model': _settings.model.id,
      });
      await _saveState();
      notifyListeners();
      _schedulePoll(pollEvery);
    } catch (e) {
      _lastError = e;
      final error =
          e is GeminiError ? e : GeminiError(GeminiErrorKind.network, '$e');
      if (error.kind == GeminiErrorKind.quotaExhausted) {
        _settings.recordLimit(error);
      }
      _logger.warning('Claude batch not sent',
          tag: 'ClaudeBatch', metadata: {'kind': error.kind.name});
      for (final w in requests.values) {
        for (final a in w.answers) {
          if (!a.isCompleted) a.completeError(error);
        }
      }
      notifyListeners();
    }
  }

  void _schedulePoll(Duration after) {
    if (_disposed) return;
    _pollTimer?.cancel();
    _pollTimer = Timer(after, () => unawaited(poll()));
  }

  /// Asks how every batch still running is doing, and reads back the
  /// ones that ended.
  Future<void> poll() async {
    await load();
    if (_polling) return;
    _polling = true;
    try {
      for (final batch in List.of(_batches)) {
        final status = await _status(batch.id);
        if (status == null) continue;
        batch.counts = status.counts;
        notifyListeners();
        if (status.ended) await _readBack(batch, status);
      }
      await _saveState();
    } finally {
      _polling = false;
      if (_batches.isNotEmpty) _schedulePoll(pollEvery);
    }
  }

  Future<ClaudeBatchStatus?> _status(String id) async {
    try {
      final response = await _dio.get<Object?>('$_url/$id',
          options: Options(
              headers: _headers,
              responseType: ResponseType.json,
              validateStatus: (_) => true));
      final status = response.statusCode ?? 0;
      if (status == 404) {
        // Gone (more than 29 days old, another workspace): what waits
        // for it is asked again.
        _drop(id, const GeminiError(GeminiErrorKind.server, 'batch gone'));
        return null;
      }
      if (status != 200 || response.data is! Map) {
        throw claudeError(status, response.data);
      }
      _lastError = null;
      return ClaudeBatchStatus.fromJson(
          Map<String, Object?>.from(response.data as Map));
    } catch (e) {
      _lastError = e;
      notifyListeners();
      return null;
    }
  }

  Future<void> _readBack(ClaudeBatch batch, ClaudeBatchStatus status) async {
    final url = status.resultsUrl;
    if (url == null) return;
    final Map<String, ClaudeBatchOutcome> outcomes;
    try {
      final response = await _dio.get<String>(url,
          options: Options(
              headers: _headers,
              responseType: ResponseType.plain,
              receiveTimeout: const Duration(minutes: 5),
              validateStatus: (_) => true));
      if (response.statusCode != 200 || response.data == null) {
        throw claudeError(response.statusCode ?? 0, response.data);
      }
      outcomes = parseClaudeBatchResults(response.data!);
    } catch (e) {
      _lastError = e;
      notifyListeners();
      return;
    }
    var answered = 0, failed = 0;
    // The answers are kept before anyone waiting hears of them.
    final deliver = <void Function()>[];
    for (final id in batch.requestIds) {
      final outcome = outcomes[id];
      final waiting = _sent.remove(id);
      final message = outcome?.message;
      if (message != null) {
        answered++;
        _answers[id] = message;
        final result = claudeResult(message);
        _settings.recordRequest(result,
            paragraphs: waiting?.paragraphs ?? 0,
            cached: claudeCachedTokens(message),
            batch: true);
        deliver.add(() {
          for (final a
              in waiting?.answers ?? const <Completer<GeminiResult>>[]) {
            if (!a.isCompleted) a.complete(result);
          }
        });
      } else {
        failed++;
        // (Not kept: asked again, it goes in another batch.)
        final error = GeminiError(
            GeminiErrorKind.server,
            'batch request ${outcome?.failure ?? 'missing'}'
            '${outcome?.detail == null ? '' : ' (${outcome!.detail})'}');
        deliver.add(() {
          for (final a
              in waiting?.answers ?? const <Completer<GeminiResult>>[]) {
            if (!a.isCompleted) a.completeError(error);
          }
        });
      }
    }
    _batches.remove(batch);
    _logger.info('Claude batch read back', tag: 'ClaudeBatch', metadata: {
      'batch': batch.id,
      'answered': answered,
      'failed': failed,
      'minutes': DateTime.now().difference(batch.created).inMinutes,
    });
    await _saveAnswers();
    await _saveState();
    // One request's answer at a time, each after a turn of the event loop
    // (its checks run as it is handed over), so the screen keeps being
    // drawn while a whole batch is read back.
    for (final d in deliver) {
      d();
      await Future<void>.delayed(Duration.zero);
    }
    notifyListeners();
  }

  void _drop(String batchId, GeminiError error) {
    final batch = _batches.where((b) => b.id == batchId).firstOrNull;
    if (batch == null) return;
    _batches.remove(batch);
    for (final id in batch.requestIds) {
      for (final a
          in _sent.remove(id)?.answers ?? const <Completer<GeminiResult>>[]) {
        if (!a.isCompleted) a.completeError(error);
      }
    }
    notifyListeners();
  }

  /// Stops every batch still running (what it answered so far is still
  /// read back and kept) and what is held: what waits for them gets
  /// [GeminiErrorKind.server].
  Future<void> cancelAll() async {
    await load();
    _settleTimer?.cancel();
    const error = GeminiError(GeminiErrorKind.server, 'batch canceled');
    for (final w in _held.values) {
      for (final a in w.answers) {
        if (!a.isCompleted) a.completeError(error);
      }
    }
    _held.clear();
    for (final batch in List.of(_batches)) {
      try {
        await _dio.post<Object?>('$_url/${batch.id}/cancel',
            options: Options(headers: _headers, validateStatus: (_) => true));
      } catch (_) {}
    }
    // The batches end as canceled; reading them back gives what they
    // answered before that, and fails the rest.
    _schedulePoll(const Duration(seconds: 5));
    notifyListeners();
  }

  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _settleTimer?.cancel();
    _pollTimer?.cancel();
    super.dispose();
  }
}

// The work sent to another isolate is made here, outside any method: a
// closure made in an async method holds that method's state, which
// cannot be sent.
Map<String, Map<String, Object?>> Function() _answersReader(String text) => () {
      final raw = jsonDecode(text);
      return <String, Map<String, Object?>>{
        if (raw is Map)
          for (final e in raw.entries)
            if (e.value is Map)
              '${e.key}': Map<String, Object?>.from(e.value as Map),
      };
    };

String Function() _answersWriter(Map<String, Map<String, Object?>> answers) =>
    () => jsonEncode(answers);
