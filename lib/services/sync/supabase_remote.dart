// SyncRemote on the owner's Supabase project (supabase/migrations/): the
// books, progress, translations, glossaries and settings tables, the
// merge RPCs and the private "books" bucket (each book's small cover,
// <user id>/<md5>.cover.jpg). The books' files are in Cloudflare R2,
// reached through the Worker (cloudflare/files.js) at [filesUrl]:
// <filesUrl>/<user id>/<md5>.epub, with the same key and token - the
// project's storage is 1 GB for the whole organisation. Files put in the
// project's bucket before that are moved over (`moveFile`).

// Dart imports:
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/foundation.dart' show kIsWeb;

// Package imports:
import 'package:dio/dio.dart' hide Headers;
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import 'package:openlib/services/sync/network_retry.dart';
import 'package:openlib/services/sync/sync_engine.dart';

class SupabaseRemote implements SyncRemote {
  SupabaseRemote(this._client,
      {required this.apiKey,
      required this.filesUrl,
      Dio? dio,
      NetworkRetry? retry})
      : _dio = dio ?? Dio(),
        _retry = retry ?? NetworkRetry();

  final SupabaseClient _client;

  /// The project's publishable key.
  final String apiKey;

  /// Where the books' files are (`SyncConfig.filesUrl`), without a slash
  /// at the end.
  final String filesUrl;
  final Dio _dio;

  /// For what the client does not try again itself: everything written
  /// (each of these may arrive twice - rows by their key, the newer or
  /// the union kept) and the books' files.
  final NetworkRetry _retry;
  static const bucket = 'books';

  /// What says who asks, for the requests made here and not by the
  /// client (which adds these itself, and not to the headers it shows:
  /// without them the storage answers 400 "Bucket not found").
  Future<Map<String, String>> _signed(Map<String, String> headers) async {
    final token = (await _client.auth.getSession())?.accessToken;
    if (token == null) throw StateError('Not signed in');
    return {...headers, 'apikey': apiKey, 'Authorization': 'Bearer $token'};
  }

  String get _uid {
    final id = _client.auth.currentUser?.id;
    if (id == null) throw StateError('Not signed in');
    return id;
  }

  String _object(String md5, String format) => '$_uid/$md5.$format';
  String _cover(String md5) => '$_uid/$md5.cover.jpg';
  String _file(String md5, String format) =>
      '$filesUrl/${_object(md5, format)}';

  static Uint8List _bytes(List<int>? data) => data == null
      ? Uint8List(0)
      : data is Uint8List
          ? data
          : Uint8List.fromList(data);

  static DateTime _time(Object? v) => DateTime.parse('$v').toUtc();

  @override
  Future<List<RemoteBook>> books() async {
    final rows = await _client.from('books').select(
        'md5, book_id, file_name, title, author, format, size_bytes, has_file, '
        'deleted_at, publisher, description, cover_at, added_at');
    return [
      for (final r in rows)
        RemoteBook(
          md5: r['md5'] as String,
          bookId: r['book_id'] as String,
          fileName: r['file_name'] as String,
          title: (r['title'] as String?) ?? '',
          author: r['author'] as String?,
          format: (r['format'] as String?) ?? 'epub',
          sizeBytes: (r['size_bytes'] as num?)?.toInt(),
          hasFile: r['has_file'] == true,
          deleted: r['deleted_at'] != null,
          publisher: r['publisher'] as String?,
          description: r['description'] as String?,
          hasCover: r['cover_at'] != null,
          addedAt: DateTime.tryParse('${r['added_at'] ?? ''}')?.toUtc(),
        ),
    ];
  }

  @override
  Future<void> putBook(RemoteBook book) async {
    final row = {
      'md5': book.md5,
      'book_id': book.bookId,
      'file_name': book.fileName,
      'title': book.title,
      'author': book.author,
      'format': book.format,
      'size_bytes': book.sizeBytes,
      'has_file': book.hasFile,
      // Left as they are when this side does not know them.
      if (book.publisher != null) 'publisher': book.publisher,
      if (book.description != null) 'description': book.description,
      'deleted_at': null,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
    await _retry(
        () => _client.from('books').upsert(row, onConflict: 'user_id,md5'));
  }

  @override
  Future<void> markDeleted(String md5) async {
    final now = DateTime.now().toUtc().toIso8601String();
    await _retry(() => _client.from('books').update({
          'deleted_at': now,
          'has_file': false,
          'updated_at': now
        }).eq('md5', md5));
  }

  @override
  Future<void> uploadBook(String md5, String format, Uint8List bytes) async {
    await _retry(() async => _dio.put<void>(
          _file(md5, format),
          data: bytes,
          options: Options(headers: {
            ...await _signed(const {}),
            'Content-Type': 'application/epub+zip',
            // A browser sets the length itself and refuses to be told it.
            if (!kIsWeb) 'content-length': bytes.length,
          }),
        ));
  }

  @override
  Future<bool> hasBookFile(String md5, String format) => _retry(() async {
        try {
          await _dio.head<void>(_file(md5, format),
              options: Options(headers: await _signed(const {})));
          return true;
        } on DioException catch (e) {
          // Not there, or not to be told: the file is sent.
          if (e.type == DioExceptionType.badResponse) return false;
          rethrow;
        }
      });

  @override
  Future<Uint8List> downloadBook(String md5, String format,
      {void Function(int received, int? total)? onProgress}) async {
    final response = await _retry(() async => _dio.get<List<int>>(
          _file(md5, format),
          options: Options(
              responseType: ResponseType.bytes,
              headers: await _signed(const {})),
          onReceiveProgress: onProgress == null
              ? null
              : (received, total) =>
                  onProgress(received, total > 0 ? total : null),
        ));
    final data = _bytes(response.data);
    if (data.isEmpty) throw StateError('empty file: $md5');
    return data;
  }

  /// The bytes of a book's file from [start] up to, not including, [end]
  /// (its cover is read this way, without the rest of the book).
  Future<Uint8List> readBookRange(
      String md5, String format, int start, int end) async {
    final response = await _dio.get<List<int>>(
      _file(md5, format),
      options: Options(
        responseType: ResponseType.bytes,
        headers: {
          ...await _signed(const {}),
          'Range': 'bytes=$start-${end - 1}',
        },
      ),
    );
    // A server that sends the whole file anyway is not what was asked.
    if (response.statusCode != 206) {
      throw StateError('no range: ${response.statusCode}');
    }
    return _bytes(response.data);
  }

  /// Names of the books' files the project's own storage still holds
  /// (put there before the files moved to R2, or by an older app).
  Future<List<String>> filesLeftInProject() async {
    final listed = await _client.storage
        .from(bucket)
        .list(path: _uid, searchOptions: const SearchOptions(limit: 1000));
    return [
      for (final f in listed)
        if (!f.name.endsWith('.cover.jpg') && f.name.contains('.')) f.name
    ];
  }

  /// The project's copy of the file [name] brought to R2 and, once R2
  /// holds the same bytes (checked against the MD5 in the name), deleted
  /// from the project. The copying is done between the two servers.
  Future<void> moveFile(String name) async {
    await _dio.post<void>('$filesUrl/$_uid/$name?move',
        options: Options(headers: await _signed(const {})));
  }

  /// What the package says of a book, where the row has nothing yet.
  Future<void> putDetails(String md5,
      {String? publisher, required String description}) async {
    await _client
        .from('books')
        .update({'publisher': publisher, 'description': description})
        .eq('md5', md5)
        .isFilter('description', null);
  }

  @override
  Future<void> removeBookFile(String md5, String format) async {
    try {
      // (The Worker deletes the project's copy too, if one is left.)
      await _retry(() async => _dio.delete<void>(_file(md5, format),
          options: Options(headers: await _signed(const {}))));
    } on DioException catch (e) {
      if (e.response?.statusCode != 404) rethrow;
    }
    await _retry(() => _client.storage
        .from(bucket)
        .remove([_object(md5, format), _cover(md5)]));
  }

  @override
  Future<void> uploadCover(String md5, Uint8List jpeg) async {
    await _retry(() => _client.storage.from(bucket).uploadBinary(
          _cover(md5),
          jpeg,
          fileOptions:
              const FileOptions(upsert: true, contentType: 'image/jpeg'),
        ));
    final now = DateTime.now().toUtc().toIso8601String();
    await _retry(() =>
        _client.from('books').update({'cover_at': now}).eq('md5', md5));
  }

  @override
  Future<Uint8List?> downloadCover(String md5) async {
    try {
      return await _client.storage.from(bucket).download(_cover(md5));
    } on StorageException catch (_) {
      return null;
    }
  }

  @override
  Future<List<RemoteProgress>> progress() async {
    final rows = await _client
        .from('progress')
        .select('md5, position, completed, updated_at, fraction');
    return [
      for (final r in rows)
        RemoteProgress(
          md5: r['md5'] as String,
          position: (r['position'] as String?) ?? '',
          completed: r['completed'] == true,
          updatedAt: _time(r['updated_at']),
          fraction: (r['fraction'] as num?)?.toDouble(),
        ),
    ];
  }

  @override
  Future<void> putProgress(RemoteProgress progress,
      {required String device}) async {
    final fraction = progress.fraction;
    await _retry(() => _client
            .rpc(fraction == null ? 'put_progress' : 'put_reading', params: {
          'p_md5': progress.md5,
          'p_position': progress.position,
          'p_completed': progress.completed,
          if (fraction != null) 'p_fraction': fraction,
          'p_device': device,
          'p_updated_at': progress.updatedAt.toUtc().toIso8601String(),
        }));
  }

  @override
  Future<List<RemoteTranslations>> translationIndex() async {
    final rows = await _client
        .from('translations')
        .select('md5, lang, style, entry_count, updated_at');
    return [
      for (final r in rows)
        RemoteTranslations(
          md5: r['md5'] as String,
          lang: r['lang'] as String,
          style: r['style'] as String,
          count: (r['entry_count'] as num?)?.toInt() ?? 0,
          updatedAt: _time(r['updated_at']),
        ),
    ];
  }

  @override
  Future<Map<String, String>> translationEntries(
      String md5, String lang, String style) async {
    final row = await _client
        .from('translations')
        .select('entries')
        .eq('md5', md5)
        .eq('lang', lang)
        .eq('style', style)
        .maybeSingle();
    final entries = row?['entries'];
    if (entries is! Map) return const {};
    return {
      for (final MapEntry(:key, :value) in entries.entries) '$key': '$value',
    };
  }

  @override
  Future<RemoteTranslations> mergeTranslations(
      String md5, String lang, String style, Map<String, String> delta) async {
    final rows = await _retry(() => _client.rpc('merge_translations', params: {
          'p_md5': md5,
          'p_lang': lang,
          'p_style': style,
          'p_delta': delta,
        }));
    final row = (rows as List).first as Map;
    return RemoteTranslations(
      md5: md5,
      lang: lang,
      style: style,
      count: (row['entry_count'] as num).toInt(),
      updatedAt: _time(row['updated_at']),
    );
  }

  @override
  Future<Map<String, DateTime>> glossaryIndex() async {
    final rows = await _client.from('glossaries').select('md5, updated_at');
    return {
      for (final r in rows) r['md5'] as String: _time(r['updated_at']),
    };
  }

  @override
  Future<String?> glossary(String md5) async {
    final row = await _client
        .from('glossaries')
        .select('data')
        .eq('md5', md5)
        .maybeSingle();
    return row?['data'] as String?;
  }

  @override
  Future<void> putGlossary(String md5, String data, DateTime at,
      {required String device}) async {
    await _retry(() => _client.rpc('put_glossary', params: {
          'p_md5': md5,
          'p_data': data,
          'p_device': device,
          'p_updated_at': at.toUtc().toIso8601String(),
        }));
  }

  @override
  Future<Map<String, RemoteSetting>> settings() async {
    final rows =
        await _client.from('settings').select('name, value, updated_at');
    return {
      for (final r in rows)
        r['name'] as String: RemoteSetting(
            (r['value'] as String?) ?? '', _time(r['updated_at'])),
    };
  }

  @override
  Future<void> putSetting(String name, String value, DateTime at,
      {required String device}) async {
    await _retry(() => _client.rpc('put_setting', params: {
          'p_name': name,
          'p_value': value,
          'p_device': device,
          'p_updated_at': at.toUtc().toIso8601String(),
        }));
  }

  @override
  Future<void> removeSetting(String name) async {
    await _client.from('settings').delete().eq('name', name);
  }
}
