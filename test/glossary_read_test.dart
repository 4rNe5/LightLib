// Reading a book for its glossary with Claude: the parts asked a few at
// a time, the answers kept in the book's order up to the first part that
// got none; and Haiku asked without thinking whatever the reader chose
// for translation (thinking, a book's glossary took five minutes).

// Dart imports:
import 'dart:async';
import 'dart:convert';

// Package imports:
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:openlib/services/translation/claude/claude_api.dart';
import 'package:openlib/services/translation/claude/claude_client.dart';
import 'package:openlib/services/translation/claude/claude_settings.dart';
import 'package:openlib/services/translation/gemini/gemini_api.dart';
import 'package:openlib/services/translation/glossary_service.dart';

class _Api implements HttpClientAdapter {
  final bodies = <Map>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<List<int>>? requestStream, Future<void>? cancelFuture) async {
    bodies.add(options.data as Map);
    return ResponseBody.fromString(
        jsonEncode({
          'content': [
            {'type': 'text', 'text': '{}'},
          ],
          'stop_reason': 'end_turn',
          'usage': {'input_tokens': 10, 'output_tokens': 2},
        }),
        200,
        headers: {
          'content-type': ['application/json'],
        });
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('the parts of a book', () {
    test('a few at a time, answers in order', () async {
      var at = 0, most = 0;
      final answers = await readChunks(
        [for (var i = 0; i < 10; i++) 'p$i'],
        (chunk) async {
          most = ++at > most ? at : most;
          // Later parts answer sooner: the order is still the book's.
          await Future<void>.delayed(
              Duration(milliseconds: 20 - int.parse(chunk.substring(1))));
          at--;
          return 'a${chunk.substring(1)}';
        },
        parallel: 3,
      );
      expect(answers, [for (var i = 0; i < 10; i++) 'a$i']);
      expect(most, 3);
    });

    test('up to the first part that got no answer; the rest not asked',
        () async {
      final asked = <String>[];
      final answers = await readChunks(
        [for (var i = 0; i < 8; i++) 'p$i'],
        (chunk) async {
          asked.add(chunk);
          return chunk == 'p2' ? null : chunk;
        },
      );
      expect(answers, ['p0', 'p1']);
      expect(asked, ['p0', 'p1', 'p2']);
    });

    test('one at a time by default, and none for no parts', () async {
      expect(await readChunks(const [], (_) async => 'x'), isEmpty);
    });
  });

  test('Haiku reads the book without thinking, the reader thinking or not',
      () async {
    final settings = ClaudeSettings.instance;
    settings.debugSet(
        useClaude: true,
        key: 'sk-ant-test',
        workspace: '',
        model: claudeModelFor('claude-sonnet-5-5'),
        thinking: GeminiThinking.balanced,
        usageBy: {});
    final api = _Api();
    final client = ClaudeClient(dio: Dio()..httpClientAdapter = api);
    await client
        .withModel(claudeGlossaryModel, thinking: claudeGlossaryThinking)
        .generate(system: 's', user: 'u');
    await client
        .withModel(claudeGlossaryModel)
        .generate(system: 's', user: 'u');
    expect(api.bodies[0]['model'], 'claude-haiku-5-5');
    expect(api.bodies[0]['thinking'], {'type': 'disabled'});
    expect(api.bodies[1].containsKey('thinking'), isFalse,
        reason: "without the override, the reader's choice");
  });
}
