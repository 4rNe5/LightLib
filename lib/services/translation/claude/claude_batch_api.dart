// The Message Batches API as the app uses it: what a batch is made of,
// what its status says, and what its results file holds. Half the price
// of the same requests sent one by one; answered within 24 hours, most
// within one. No Flutter and no I/O here.
// platform.claude.com/docs/en/build-with-claude/batch-processing

// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:crypto/crypto.dart';

/// The id a request goes by in a batch: the same request (model,
/// instructions, paragraphs) always has the same id, so that one asked
/// again after the app was closed finds the answer a batch already gave.
/// 64 letters at most, of `[a-zA-Z0-9_-]`.
String claudeBatchId(Map<String, Object?> body) =>
    'r${sha256.convert(utf8.encode(jsonEncode(body))).toString().substring(0, 40)}';

/// A batch's body: each request's params as a Messages request has them.
Map<String, Object?> claudeBatchBody(
        Map<String, Map<String, Object?>> requests) =>
    {
      'requests': [
        for (final e in requests.entries)
          {'custom_id': e.key, 'params': e.value},
      ],
    };

/// How far a batch is: its requests by outcome, so far.
class ClaudeBatchCounts {
  const ClaudeBatchCounts({
    this.processing = 0,
    this.succeeded = 0,
    this.errored = 0,
    this.canceled = 0,
    this.expired = 0,
  });

  final int processing;
  final int succeeded;
  final int errored;
  final int canceled;
  final int expired;

  int get total => processing + succeeded + errored + canceled + expired;
  int get finished => total - processing;
  double get fraction => total == 0 ? 0 : finished / total;

  static ClaudeBatchCounts fromJson(Object? raw) {
    int n(String k) =>
        raw is Map && raw[k] is num ? (raw[k] as num).toInt() : 0;
    return ClaudeBatchCounts(
      processing: n('processing'),
      succeeded: n('succeeded'),
      errored: n('errored'),
      canceled: n('canceled'),
      expired: n('expired'),
    );
  }

  Map<String, Object?> toJson() => {
        'processing': processing,
        'succeeded': succeeded,
        'errored': errored,
        'canceled': canceled,
        'expired': expired,
      };
}

/// What `GET /v1/messages/batches/{id}` says.
class ClaudeBatchStatus {
  const ClaudeBatchStatus({
    required this.id,
    required this.ended,
    required this.canceling,
    required this.counts,
    this.resultsUrl,
  });

  final String id;

  /// Every request is answered, failed, expired or canceled: the results
  /// can be read.
  final bool ended;
  final bool canceling;
  final ClaudeBatchCounts counts;
  final String? resultsUrl;

  static ClaudeBatchStatus fromJson(Map<String, Object?> json) {
    final status = json['processing_status']?.toString();
    return ClaudeBatchStatus(
      id: '${json['id']}',
      ended: status == 'ended',
      canceling: status == 'canceling',
      counts: ClaudeBatchCounts.fromJson(json['request_counts']),
      resultsUrl:
          json['results_url'] is String ? json['results_url'] as String : null,
    );
  }
}

/// One request's outcome in a batch's results: the message it was
/// answered with, or why not (`errored`, `canceled`, `expired`).
class ClaudeBatchOutcome {
  const ClaudeBatchOutcome.answered(Map<String, Object?> this.message)
      : failure = null,
        detail = null;
  const ClaudeBatchOutcome.failed(String this.failure, {this.detail})
      : message = null;

  final Map<String, Object?>? message;
  final String? failure;

  /// The error's type, for an errored request (`invalid_request_error`:
  /// asking again will not help).
  final String? detail;

  Map<String, Object?> toJson() => message != null
      ? {'message': message}
      : {'failure': failure, if (detail != null) 'detail': detail};

  static ClaudeBatchOutcome? fromJson(Object? raw) {
    if (raw is! Map) return null;
    if (raw['message'] is Map) {
      return ClaudeBatchOutcome.answered(
          Map<String, Object?>.from(raw['message'] as Map));
    }
    if (raw['failure'] is String) {
      return ClaudeBatchOutcome.failed(raw['failure'] as String,
          detail: raw['detail'] as String?);
    }
    return null;
  }
}

/// A results file (JSON Lines, one request each, in any order) by
/// custom id. Lines that cannot be read are passed over.
Map<String, ClaudeBatchOutcome> parseClaudeBatchResults(String jsonl) {
  final out = <String, ClaudeBatchOutcome>{};
  for (final line in const LineSplitter().convert(jsonl)) {
    if (line.trim().isEmpty) continue;
    try {
      final json = jsonDecode(line) as Map;
      final id = json['custom_id'];
      final result = json['result'];
      if (id is! String || result is! Map) continue;
      final type = result['type']?.toString() ?? '';
      if (type == 'succeeded' && result['message'] is Map) {
        out[id] = ClaudeBatchOutcome.answered(
            Map<String, Object?>.from(result['message'] as Map));
      } else {
        final error = result['error'];
        final inner = error is Map ? error['error'] : null;
        out[id] = ClaudeBatchOutcome.failed(type.isEmpty ? 'errored' : type,
            detail: inner is Map
                ? inner['type']?.toString()
                : error is Map
                    ? error['type']?.toString()
                    : null);
      }
    } catch (_) {}
  }
  return out;
}
