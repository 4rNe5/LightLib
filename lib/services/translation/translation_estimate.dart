// What translating the rest of a book will take, said before it starts:
// paragraphs left, requests, and with Claude what it costs; with Gemini's
// free tier how many days of its daily requests. Rough by nature: from
// today's own use of the engine where there is enough of it, otherwise
// from what was measured on books (CLAUDE.md, "Claude's cost").

// Flutter imports:
import 'package:flutter/foundation.dart';

// Project imports:
import 'package:openlib/services/translation/claude/claude_settings.dart';
import 'package:openlib/services/translation/gemini/gemini_settings.dart';
import 'package:openlib/services/translation/translation_readiness.dart';

enum EstimateEngine { device, gemini, claude }

@immutable
class TranslationEstimate {
  const TranslationEstimate({
    required this.engine,
    required this.paragraphs,
    this.requests = 0,
    this.usd,
    this.days,
  });

  final EstimateEngine engine;

  /// Paragraphs not translated yet.
  final int paragraphs;

  /// Requests to the engine off the phone (0 on the phone).
  final int requests;

  /// Claude: about what it costs, in US dollars.
  final double? usd;

  /// Gemini's free tier: days of its daily requests it takes (1: today).
  final int? days;
}

/// Paragraphs one request translates (`CloudTranslator.batchSize`), and
/// the corrections sent after them: 480 paragraphs were 6 requests and 1.
const _perRequest = 80;
const _perCorrection = 480;

/// Tokens a paragraph costs Claude when today's use says too little:
/// what Sonnet cost on book 3 ($0.10 for 160 paragraphs) at its prices.
const _inputPerParagraph = 60;
const _outputPerParagraph = 30;

/// [readiness] of a book (counted), as an estimate for the engine chosen
/// now. Null when the book was never counted.
TranslationEstimate? estimateFor(Readiness? readiness,
    {ClaudeSettings? claude, GeminiSettings? gemini}) {
  if (readiness == null || readiness.total <= 0) return null;
  final left = (readiness.total - readiness.done).clamp(0, readiness.total);
  final requests = left == 0
      ? 0
      : (left / _perRequest).ceil() + (left / _perCorrection).ceil();
  final c = claude ?? ClaudeSettings.instance;
  if (c.active) {
    final model = c.model;
    final used = c.usage;
    // Today's own use, once it is enough to go by.
    final input = used.paragraphs >= 50
        ? used.promptTokens / used.paragraphs
        : _inputPerParagraph.toDouble();
    final output = used.paragraphs >= 50
        ? used.outputTokens / used.paragraphs
        : _outputPerParagraph.toDouble();
    return TranslationEstimate(
      engine: EstimateEngine.claude,
      paragraphs: left,
      requests: requests,
      usd: model.cost((input * left).round(), (output * left).round()),
    );
  }
  final g = gemini ?? GeminiSettings.instance;
  if (g.active) {
    final used = g.usage;
    final limit = used.dailyLimit;
    int? days;
    if (g.freeTier != false && limit != null && limit > 0) {
      final today = (limit - used.requests).clamp(0, limit);
      days = requests <= today ? 1 : 1 + ((requests - today) / limit).ceil();
    }
    return TranslationEstimate(
      engine: EstimateEngine.gemini,
      paragraphs: left,
      requests: requests,
      days: days,
    );
  }
  return TranslationEstimate(engine: EstimateEngine.device, paragraphs: left);
}
