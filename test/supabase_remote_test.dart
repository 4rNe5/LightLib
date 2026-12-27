// The requests SupabaseRemote makes itself (a part of a book's file, a
// book with its progress) say who asks: the client adds the key and the
// session's token to its own requests only, and the storage answers one
// without them 400 "Bucket not found" - the owner's library read no
// cover out of a file that way. The books' files are in R2 now, behind
// the Worker (cloudflare/files.js), which asks the project the same way.

// Dart imports:
import 'dart:convert';
import 'dart:io' show SocketException;
import 'dart:typed_data';

// Package imports:
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import 'package:openlib/services/sync/network_retry.dart';
import 'package:openlib/services/sync/supabase_remote.dart';
import 'package:openlib/services/sync/sync_engine.dart' show RemoteBook;

class _Storage implements HttpClientAdapter {
  final List<RequestOptions> asked = [];
  final List<List<int>> sent = [];

  /// Requests the connection loses before one gets through.
  var lost = 0;
  var status = 200;
  final file = Uint8List.fromList(List.generate(1000, (i) => i % 251));

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    asked.add(options);
    if (requestStream != null) {
      sent.add([await for (final chunk in requestStream) ...chunk]);
    }
    String? header(String name) => options.headers.entries
        .where((e) => e.key.toLowerCase() == name)
        .map((e) => '${e.value}')
        .firstOrNull;
    if (lost > 0) {
      lost--;
      throw const SocketException("Failed host lookup: 'files.test'");
    }
    if (status != 200) return ResponseBody.fromString('{}', status);
    final key = header('apikey');
    final bearer = header('authorization');
    // As the project does.
    if (key == null ||
        bearer == null ||
        !bearer.startsWith('Bearer ') ||
        bearer == 'Bearer $key') {
      return ResponseBody.fromString(
          '{"statusCode":"404","error":"Bucket not found"}', 400,
          headers: {
            'content-type': ['application/json']
          });
    }
    if (options.method != 'GET') return ResponseBody.fromString('{}', 200);
    final range = RegExp(r'^bytes=(\d+)-(\d+)$').firstMatch(header('range') ?? '');
    if (range != null) {
      final part = Uint8List.sublistView(
          file, int.parse(range.group(1)!), int.parse(range.group(2)!) + 1);
      return ResponseBody.fromBytes(part, 206);
    }
    return ResponseBody.fromBytes(file, 200, headers: {
      'content-length': ['${file.length}']
    });
  }

  @override
  void close({bool force = false}) {}
}

String _b64(Object o) => base64Url.encode(utf8.encode(jsonEncode(o)));

void main() {
  const key = 'sb_publishable_test';
  const files = 'https://files.test/files/v1';
  const uid = '00000000-0000-4000-8000-000000000001';
  late SupabaseClient client;
  late _Storage storage;
  late SupabaseRemote remote;
  late String token;

  setUp(() async {
    client = SupabaseClient('https://project.supabase.co', key,
        authOptions: const AuthClientOptions(autoRefreshToken: false));
    final exp = DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600;
    token = '${_b64({'alg': 'HS256', 'typ': 'JWT'})}.'
        '${_b64({'sub': uid, 'role': 'authenticated', 'exp': exp})}.sig';
    storage = _Storage();
    remote = SupabaseRemote(client,
        apiKey: key,
        filesUrl: files,
        dio: Dio()..httpClientAdapter = storage);
  });

  tearDown(() => client.dispose());

  Future<void> signIn() => client.auth.setInitialSession(jsonEncode({
        'access_token': token,
        'token_type': 'bearer',
        'expires_in': 3600,
        'refresh_token': 'refresh',
        'user': {
          'id': uid,
          'aud': 'authenticated',
          'role': 'authenticated',
          'email': 'owner@example.test',
          'app_metadata': <String, dynamic>{},
          'user_metadata': <String, dynamic>{},
          'created_at': '2026-11-01T00:00:00Z',
        },
      }));

  test('a part of a file is asked for with the key and the session', () async {
    await signIn();
    final part = await remote.readBookRange('abc', 'epub', 100, 140);
    expect(part, storage.file.sublist(100, 140));
    final asked = storage.asked.single;
    expect(asked.uri.toString(), '$files/$uid/abc.epub');
    expect(asked.headers['apikey'], key);
    expect(asked.headers['Authorization'], 'Bearer $token');
    expect(asked.headers['Range'], 'bytes=100-139');
  });

  test('a book fetched with its progress is asked for the same way',
      () async {
    await signIn();
    final heard = <int>[];
    final bytes = await remote.downloadBook('abc', 'epub',
        onProgress: (received, total) => heard.add(received));
    expect(bytes, storage.file);
    expect(heard.last, storage.file.length);
    final asked = storage.asked.single;
    expect(asked.headers['apikey'], key);
    expect(asked.headers['Authorization'], 'Bearer $token');
  });

  test('nobody signed in: no request is made for a part', () async {
    await expectLater(
        remote.readBookRange('abc', 'epub', 0, 10), throwsStateError);
    expect(storage.asked, isEmpty);
  });

  test('a server that sends the whole file is not taken for the part',
      () async {
    await signIn();
    final whole = _Storage();
    final plain = SupabaseRemote(client,
        apiKey: key,
        filesUrl: files,
        dio: Dio()
          ..httpClientAdapter = whole
          ..interceptors.add(InterceptorsWrapper(onRequest: (o, h) {
            o.headers.remove('Range');
            h.next(o);
          })));
    await expectLater(
        plain.readBookRange('abc', 'epub', 0, 10), throwsStateError);
  });

  test('a book goes up to R2 whole, with its length and who sends it',
      () async {
    await signIn();
    final book = Uint8List.fromList(List.generate(300, (i) => i % 7));
    await remote.uploadBook('abc', 'epub', book);
    final asked = storage.asked.single;
    expect(asked.method, 'PUT');
    expect(asked.uri.toString(), '$files/$uid/abc.epub');
    expect(asked.headers['apikey'], key);
    expect(asked.headers['Authorization'], 'Bearer $token');
    expect('${asked.headers['content-length']}', '${book.length}');
    expect(storage.sent.single, book);
  });

  test('a file left in the project is moved by the servers, not here',
      () async {
    await signIn();
    await remote.moveFile('abc.epub');
    final asked = storage.asked.single;
    expect(asked.method, 'POST');
    expect(asked.uri.toString(), '$files/$uid/abc.epub?move');
    expect(asked.headers['Authorization'], 'Bearer $token');
    expect(storage.sent, isEmpty);
  });

  test('nobody signed in: no book goes up', () async {
    await expectLater(remote.uploadBook('abc', 'epub', Uint8List(3)),
        throwsStateError);
    expect(storage.asked, isEmpty);
  });

  group('with the project\'s storage answered too', () {
    late List<http.Request> project;
    late List<Map<String, Object?>> listed;
    late SupabaseClient withStorage;
    late int projectLost;

    setUp(() {
      project = [];
      projectLost = 0;
      listed = [];
      withStorage = SupabaseClient('https://project.supabase.co', key,
          httpClient: MockClient((request) async {
            project.add(request);
            if (projectLost > 0) {
              projectLost--;
              // As the client's own HTTP client says it (the owner's log).
              throw http.ClientException(
                  "SocketException: Failed host lookup: 'project.supabase.co' "
                  '(OS Error: No address associated with hostname, errno = 7)',
                  request.url);
            }
            if (request.url.path.endsWith('/object/list/books')) {
              return http.Response(jsonEncode(listed), 200,
                  headers: {'content-type': 'application/json'});
            }
            return http.Response('[]', 200,
                request: request,
                headers: {'content-type': 'application/json'});
          }),
          authOptions: const AuthClientOptions(autoRefreshToken: false));
      remote = SupabaseRemote(withStorage,
          apiKey: key,
          filesUrl: files,
          retry: NetworkRetry(waits: const [Duration.zero, Duration.zero]),
          dio: Dio()..httpClientAdapter = storage);
      client.dispose();
      client = withStorage;
    });

    const book = RemoteBook(
        md5: 'abc', bookId: 'abc', fileName: '6.5.EPUB', title: '6.5');

    test('a book\'s row the connection lost is put again', () async {
      await signIn();
      projectLost = 2;
      await remote.putBook(book);
      expect(project, hasLength(3));
      expect({for (final r in project) r.method}, {'POST'});
      expect({for (final r in project) r.body}, hasLength(1));
    });

    test('no connection at all: given up, and the next asked once', () async {
      await signIn();
      projectLost = 100;
      await expectLater(
          remote.putBook(book), throwsA(predicate(isNetworkFailure)));
      expect(project, hasLength(3));
      await expectLater(remote.putBook(book), throwsA(anything));
      expect(project, hasLength(4));
      // Back: patient again.
      projectLost = 0;
      await remote.putBook(book);
      projectLost = 2;
      await remote.putBook(book);
      expect(project, hasLength(8));
    });

    test('a file the connection lost is sent again, whole', () async {
      await signIn();
      storage.lost = 1;
      await remote.uploadBook('abc', 'epub', Uint8List.fromList([1, 2, 3]));
      expect(storage.asked, hasLength(2));
      expect(storage.sent.last, [1, 2, 3]);
    });

    test('a refusal is not asked again', () async {
      await signIn();
      storage.status = 400;
      await expectLater(remote.uploadBook('abc', 'epub', Uint8List(3)),
          throwsA(isA<DioException>()));
      expect(storage.asked, hasLength(1));
    });

    test('whether a file is there: a 404 says no, a lost line is no answer',
        () async {
      await signIn();
      expect(await remote.hasBookFile('abc', 'epub'), isTrue);
      expect(storage.asked.single.method, 'HEAD');
      storage.status = 404;
      expect(await remote.hasBookFile('abc', 'epub'), isFalse);
      storage.lost = 100;
      await expectLater(remote.hasBookFile('abc', 'epub'),
          throwsA(predicate(isNetworkFailure)));
    });

    test('a book removed: its file in R2, and what the project kept of it',
        () async {
      await signIn();
      await remote.removeBookFile('abc', 'epub');
      final asked = storage.asked.single;
      expect(asked.method, 'DELETE');
      expect(asked.uri.toString(), '$files/$uid/abc.epub');
      expect(asked.headers['Authorization'], 'Bearer $token');
      final removal = project.single;
      expect(removal.method, 'DELETE');
      expect(jsonDecode(removal.body)['prefixes'],
          ['$uid/abc.epub', '$uid/abc.cover.jpg']);
    });

    test('the files left in the project: books only, not their covers',
        () async {
      await signIn();
      listed = [
        for (final n in [
          'abc.epub',
          'abc.cover.jpg',
          'def.epub',
          'ghi.cover.jpg'
        ])
          {'name': n, 'id': n, 'metadata': <String, Object?>{}},
        // A folder, listed by its name alone.
        {'name': 'sub', 'id': null, 'metadata': null},
      ];
      expect(await remote.filesLeftInProject(), ['abc.epub', 'def.epub']);
      final asked = project.single;
      expect(jsonDecode(asked.body)['prefix'], uid);
    });
  });
}
