// A request to the owner's project that a bad connection cut short is
// made again after a while. The client's own library does this for what
// it reads (GET), never for what it writes: over LTE with a VPN every
// read of a run went through and the one write after a book's file
// failed on "Failed host lookup", so the book never appeared on the
// account and its whole file was sent again at the next run.

// Dart imports:
import 'dart:async';
import 'dart:io' show HttpException, IOException, SocketException, TlsException;

// Package imports:
import 'package:dio/dio.dart' show DioException, DioExceptionType;
import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthRetryableFetchException, StorageException;

/// Whether [e] says that the connection failed (no address, cut off, too
/// slow), and not that the other side answered something else or that a
/// file here cannot be read.
bool isNetworkFailure(Object? e) => switch (e) {
      SocketException() || TlsException() || HttpException() => true,
      IOException() => false,
      ClientException() || TimeoutException() => true,
      AuthRetryableFetchException() => true,
      DioException(:final type, :final error) => switch (type) {
          DioExceptionType.connectionError ||
          DioExceptionType.connectionTimeout ||
          DioExceptionType.sendTimeout ||
          DioExceptionType.receiveTimeout =>
            true,
          DioExceptionType.unknown => isNetworkFailure(error),
          _ => false,
        },
      // The storage client keeps only the text of what failed.
      StorageException(:final message) => message.contains('ClientException') ||
          message.contains('SocketException'),
      _ => false,
    };

/// Makes requests again when the connection failed. Only for requests
/// that may arrive twice: a lost answer looks the same as a lost request.
class NetworkRetry {
  NetworkRetry({
    this.waits = const [
      Duration(seconds: 2),
      Duration(seconds: 5),
      Duration(seconds: 10),
    ],
  });

  /// How long before each further try.
  final List<Duration> waits;

  /// Every try of a request failed: the ones after it are tried once
  /// each, until one gets through (a run must not wait for each of them
  /// in turn while there is no connection at all).
  bool _down = false;

  Future<T> call<T>(Future<T> Function() ask) async {
    for (var i = 0;; i++) {
      try {
        final answer = await ask();
        _down = false;
        return answer;
      } catch (e) {
        if (!isNetworkFailure(e)) rethrow;
        if (_down || i >= waits.length) {
          _down = true;
          rethrow;
        }
      }
      await Future<void>.delayed(waits[i]);
    }
  }
}
