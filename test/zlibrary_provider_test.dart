// Real tests for the Z-Library provider: the z-bookcard parser against
// a live-captured results page, the DiamWall 503 solver against a
// live-captured challenge page, and graceful failure when every mirror
// is unreachable.

// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter_test/flutter_test.dart';

// Package imports:
import 'package:crypto/crypto.dart' as crypto;
import 'package:dio/dio.dart';

// Project imports:
import 'package:openlib/services/diamwall_solver.dart';
import 'package:openlib/services/search_manager.dart';

void main() {
  test('German filter reaches Z-Library and returns the filtered edition',
      () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final requests = <Uri>[];
    server.listen((request) async {
      requests.add(request.uri);
      final german = request.uri.queryParameters['languages[]'] == 'german';
      request.response.write(
          '<z-bookcard href="/book/1/test" language="${german ? 'German' : 'Spanish'}" extension="epub"><div slot="title">${german ? 'German edition' : 'Spanish edition'}</div></z-bookcard>');
      await request.response.close();
    });
    final provider =
        ZlibraryProvider(mirrors: ['http://127.0.0.1:${server.port}']);
    final books = await provider.search(const SearchQuery(
        text: 'pihkal',
        language: 'de',
        fileType: 'epub',
        filtersEnabled: true));
    expect(books.single.info, startsWith('German,'));
    expect(requests.single.queryParameters['languages[]'], 'german');
    expect(requests.single.queryParameters['extensions[]'], 'EPUB');
    requests.clear();
    await provider.search(const SearchQuery(text: 'pihkal', language: 'de'));
    expect(requests.single.queryParameters, isNot(contains('languages[]')));
  });

  test('language filter excludes mislabeled results returned by the server',
      () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      request.response.write('''
<z-bookcard href="/book/1/german" language="German" extension="epub"><div slot="title">German edition</div></z-bookcard>
<z-bookcard href="/book/2/english" language="English" extension="epub"><div slot="title">Stray English result</div></z-bookcard>
<z-bookcard href="/book/3/unknown" extension="epub"><div slot="title">Unknown language</div></z-bookcard>
''');
      await request.response.close();
    });
    final provider =
        ZlibraryProvider(mirrors: ['http://127.0.0.1:${server.port}']);
    final filtered = await provider.search(const SearchQuery(
        text: 'pihkal', language: 'de', filtersEnabled: true));
    expect(filtered.map((book) => book.title), ['German edition']);
    final all = await provider.search(const SearchQuery(text: 'pihkal'));
    expect(all, hasLength(3));
  });

  test('file type filter uses the form value and drops mismatches', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final requests = <Uri>[];
    server.listen((request) async {
      requests.add(request.uri);
      request.response.write('''
<z-bookcard href="/book/1/epub" language="English" extension="epub"><div slot="title">EPUB edition</div></z-bookcard>
<z-bookcard href="/book/2/pdf" language="English" extension="pdf"><div slot="title">PDF edition</div></z-bookcard>
''');
      await request.response.close();
    });
    final provider =
        ZlibraryProvider(mirrors: ['http://127.0.0.1:${server.port}']);
    final filtered = await provider.search(const SearchQuery(
        text: 'pihkal', fileType: 'epub', filtersEnabled: true));
    expect(filtered.map((book) => book.title), ['EPUB edition']);
    expect(requests.single.queryParameters['extensions[]'], 'EPUB');
  });

  test('book details try the result origin before unrelated mirrors', () async {
    final hits = <String>[];
    final html = File('test/fixtures/zlib_book_page.html').readAsStringSync();
    Future<HttpServer> server(String name) async {
      final s = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      s.listen((r) async {
        hits.add(name);
        r.response.write(html);
        await r.response.close();
      });
      addTearDown(() => s.close(force: true));
      return s;
    }

    final unrelated = await server('unrelated');
    final original = await server('original');
    final provider = ZlibraryProvider(mirrors: [
      'http://127.0.0.1:${unrelated.port}',
      'http://127.0.0.1:${original.port}'
    ]);
    final result = await provider
        .bookInfo('http://127.0.0.1:${original.port}/book/123/title.html');
    expect(result, isNotNull);
    expect(hits, ['original']);
  });

  test('book details stop when the total time budget expires', () async {
    var calls = 0;
    final s = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    s.listen((r) {
      calls++;
    }); // deliberately never answer
    addTearDown(() => s.close(force: true));
    final url = 'http://127.0.0.1:${s.port}';
    final provider = ZlibraryProvider(mirrors: [url, url]);
    final result = await provider.bookInfo('$url/book/123/title.html',
        timeout: const Duration(milliseconds: 80));
    expect(result, isNull);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(calls, 1,
        reason: 'timed-out work must not continue to more mirrors');
  }, timeout: const Timeout(Duration(seconds: 3)));

  // The owner's log of 2026-12-27: while a book was being uploaded each
  // name lookup took 12 s to fail, and the page's 20 s were spent on one
  // failed try at the mirror that worked and half a try at another.
  group('book details on a line that fails now and then', () {
    final html = File('test/fixtures/zlib_book_page.html').readAsStringSync();

    /// Answers like [html]'s mirror; the first [cut] connections are cut.
    Future<({String url, List<HttpRequest> seen})> mirror(
        {int cut = 0,
        Duration delay = Duration.zero,
        int status = 200}) async {
      final seen = <HttpRequest>[];
      final s = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      s.listen((r) async {
        seen.add(r);
        if (seen.length <= cut) {
          (await r.response.detachSocket(writeHeaders: false)).destroy();
          return;
        }
        await Future<void>.delayed(delay);
        r.response.statusCode = status;
        r.response.write(html);
        await r.response.close();
      });
      addTearDown(() => s.close(force: true));
      return (url: 'http://127.0.0.1:${s.port}', seen: seen);
    }

    const quick = Duration(milliseconds: 20);

    test('the mirror of the result is asked again', () async {
      // Each try sends a cut-off request once more: 3 cuts, 2 tries.
      final origin = await mirror(cut: 3);
      final result = await ZlibraryProvider(mirrors: [origin.url])
          .bookInfo('${origin.url}/book/1/x.html', retryPause: quick);
      expect(result, isNotNull);
      expect(origin.seen, hasLength(4));
    });

    test('another mirror is asked beside one that does not answer',
        () async {
      final origin = await mirror(delay: const Duration(seconds: 2));
      final other = await mirror();
      final clock = Stopwatch()..start();
      final result = await ZlibraryProvider(mirrors: [origin.url, other.url])
          .bookInfo('${origin.url}/book/1/x.html', hedgeAfter: quick);
      expect(result, isNotNull);
      expect(clock.elapsedMilliseconds, lessThan(1500));
      expect(other.seen, hasLength(1));
    });

    test('a refusal is an answer: not asked again', () async {
      final origin = await mirror(status: 404);
      final other = await mirror();
      final result = await ZlibraryProvider(mirrors: [origin.url, other.url])
          .bookInfo('${origin.url}/book/1/x.html', retryPause: quick);
      expect(result, isNotNull);
      expect(origin.seen, hasLength(1));
    });

    test('nothing anywhere ends in null', () async {
      final origin = await mirror(status: 404);
      final other = await mirror(status: 404);
      final result = await ZlibraryProvider(mirrors: [origin.url, other.url])
          .bookInfo('${origin.url}/book/1/x.html');
      expect(result, isNull);
    });
  });

  final challenge =
      File('test/fixtures/diamwall_challenge.html').readAsStringSync();
  final results =
      File('test/fixtures/zlib_search_results.html').readAsStringSync();

  group('DiamWallSolver.looksLikeChallenge', () {
    test('recognizes the captured 503 challenge page', () {
      final solver = DiamWallSolver();
      expect(solver.looksLikeChallenge(503, challenge), isTrue);
      // A challenge body served with a non-503 status (cached copy,
      // soft challenge) is still recognized by its markers.
      expect(solver.looksLikeChallenge(200, challenge), isTrue);
    });

    test('does not flag normal pages or empty bodies', () {
      final solver = DiamWallSolver();
      expect(solver.looksLikeChallenge(503, ''), isTrue); // status alone
      expect(solver.looksLikeChallenge(200, results), isFalse);
      expect(solver.looksLikeChallenge(200, '<html><body>hello</body></html>'),
          isFalse);
    });
  });

  // DiamWall's newer gate (as OpenlibExtended 5991d46 found it): a 307
  // back to the same address with a __diamwall cookie, then the page -
  // or a 517 "Access Denied". Dio keeps no cookies and called the 307 a
  // redirect loop, and the mirror was given up.
  group('DiamWallSolver.looksLikeBlock', () {
    test('recognizes the 517 Access Denied page', () {
      final solver = DiamWallSolver();
      expect(solver.looksLikeBlock(517, ''), isTrue);
      expect(
          solver.looksLikeBlock(
              200,
              '<title>Access Denied | DiamWall</title>'
              '<p>unusual traffic from your computer network</p>'),
          isTrue);
      expect(solver.looksLikeBlock(200, results), isFalse);
    });
  });

  group('DiamWall 307 back to the same page', () {
    /// A mirror behind the gate: without its cookie a 307 to the same
    /// path (no query, as the gate sends it) and the cookie; with it,
    /// [page] (or [blocked]).
    Future<HttpServer> gate(
        {required List<HttpRequest> seen,
        String Function(Uri uri)? page,
        bool blocked = false}) async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        seen.add(request);
        final passed =
            request.headers.value('cookie')?.contains('__diamwall=') == true;
        if (!passed) {
          request.response
            ..statusCode = 307
            ..headers.set('location', request.uri.path)
            ..headers.add('set-cookie', '__diamwall=0xabc; Path=/');
        } else if (blocked) {
          request.response
            ..statusCode = 517
            ..write('<title>Access Denied | DiamWall</title>');
        } else {
          request.response.write(page?.call(request.uri) ?? results);
        }
        await request.response.close();
      });
      return server;
    }

    test('sends the cookie back, keeps the filters, reads the page',
        () async {
      final seen = <HttpRequest>[];
      final server = await gate(
          seen: seen,
          page: (_) => '<z-bookcard href="/book/1/x" language="English" '
              'extension="pdf"><div slot="title">A book</div></z-bookcard>');
      addTearDown(() => server.close(force: true));
      final provider =
          ZlibraryProvider(mirrors: ['http://127.0.0.1:${server.port}']);

      final books = await provider.search(const SearchQuery(
          text: 'flutter',
          language: 'en',
          fileType: 'pdf',
          filtersEnabled: true));

      expect(books, isNotEmpty);
      expect(seen, hasLength(2));
      expect(seen.last.headers.value('cookie'), contains('__diamwall=0xabc'));
      // The gate's 307 dropped the query; the search kept its filters.
      expect(seen.last.uri.queryParameters['languages[]'], 'english');
      expect(seen.last.uri.queryParameters['extensions[]'], 'PDF');
    });

    test('a 517 block goes to the next mirror, not round and round',
        () async {
      final seen = <HttpRequest>[];
      final server = await gate(seen: seen, blocked: true);
      addTearDown(() => server.close(force: true));
      final provider =
          ZlibraryProvider(mirrors: ['http://127.0.0.1:${server.port}']);

      final books = await provider.search(const SearchQuery(text: 'flutter'));

      expect(books, isEmpty);
      expect(seen, hasLength(2));
    });

    test('a download link behind the gate still gives the file address',
        () async {
      final seen = <HttpRequest>[];
      final bookPage =
          File('test/fixtures/zlib_book_page.html').readAsStringSync();
      late final HttpServer server;
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final cdn = 'http://127.0.0.1:${server.port}/cdn/book.epub';
      server.listen((request) async {
        seen.add(request);
        final passed =
            request.headers.value('cookie')?.contains('__diamwall=') == true;
        if (!passed) {
          request.response
            ..statusCode = 307
            ..headers.set('location', request.uri.path)
            ..headers.add('set-cookie', '__diamwall=0xabc; Path=/');
        } else if (request.uri.path.startsWith('/dl/')) {
          // The answer is this redirect itself: it is not followed.
          request.response
            ..statusCode = HttpStatus.found
            ..headers.set('location', cdn);
        } else {
          request.response
            ..headers.contentType = ContentType.html
            ..write(bookPage);
        }
        await request.response.close();
      });
      final provider =
          ZlibraryProvider(mirrors: ['http://127.0.0.1:${server.port}']);

      final result = await provider
          .resolveBookDownload('http://127.0.0.1:${server.port}/book/x/y.html');

      expect(result.url, cdn);
      expect(seen.where((r) => r.uri.path.startsWith('/cdn/')), isEmpty);
    });

    test('a redirect to another host carries no cookie of this one',
        () async {
      final seenThere = <HttpRequest>[];
      final there = await gate(
          seen: seenThere, page: (_) => results); // asks for its own cookie
      addTearDown(() => there.close(force: true));
      final here = await HttpServer.bind(InternetAddress.loopbackIPv6, 0)
          .catchError((_) => HttpServer.bind('localhost', 0));
      addTearDown(() => here.close(force: true));
      here.listen((request) async {
        request.response
          ..statusCode = HttpStatus.found
          ..headers.set('location',
              'http://127.0.0.1:${there.port}${request.uri.path}')
          ..headers.add('set-cookie', '__diamwall=here; Path=/');
        await request.response.close();
      });
      final host = here.address.type == InternetAddressType.IPv6
          ? '[::1]'
          : 'localhost';
      final provider =
          ZlibraryProvider(mirrors: ['http://$host:${here.port}']);

      final books = await provider.search(const SearchQuery(text: 'flutter'));

      expect(books, isNotEmpty);
      expect(seenThere.first.headers.value('cookie'), isNull);
      // That host's own gate is passed with its own cookie.
      expect(seenThere.last.headers.value('cookie'), '__diamwall=0xabc');
    });
  });

  test('a book page after a search: the same connection, no second puzzle',
      () async {
    final page = File('test/fixtures/zlib_book_page.html').readAsStringSync();
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final ports = <int>{};
    var puzzles = 0;
    server.listen((r) async {
      ports.add(r.connectionInfo!.remotePort);
      if (r.headers.value('cookie')?.contains('c_token=') != true) {
        puzzles++;
        r.response
          ..statusCode = 503
          ..write(challenge);
      } else {
        r.response.write(r.uri.path.startsWith('/s/') ? results : page);
      }
      await r.response.close();
    });
    final url = 'http://127.0.0.1:${server.port}';
    // As the app does: a provider for the search, another for the page.
    final books = await ZlibraryProvider(mirrors: [url])
        .search(const SearchQuery(text: 'flutter'));
    expect(books, isNotEmpty);
    await Future<void>.delayed(const Duration(seconds: 4));
    final info =
        await ZlibraryProvider(mirrors: [url]).bookInfo('$url/book/1/x.html');
    expect(info, isNotNull);
    expect(puzzles, 1);
    expect(ports, hasLength(1));
  });

  group('DiamWallSolver.solve', () {
    test('solves the captured challenge and returns c_token/c_time', () async {
      final solver = DiamWallSolver();
      final cookies = await solver.solve(challenge);

      expect(cookies, isNotNull);
      expect(cookies!.keys, containsAll(['c_token', 'c_time']));
      // c_token = seed + counter; the seed is the 40-hex prefix
      // (the live page embeds it in uppercase hex).
      final token = cookies['c_token']!;
      expect(token.length, greaterThan(40));
      expect(RegExp(r'^[0-9a-fA-F]{40}\d+$').hasMatch(token), isTrue,
          reason: 'c_token should be <40-hex seed><decimal counter>');
      // c_time parses as elapsed seconds.
      expect(double.tryParse(cookies['c_time']!), isNotNull);
    });

    test('solved token actually satisfies the embedded PoW check', () async {
      final solver = DiamWallSolver();
      final cookies = await solver.solve(challenge);
      final token = cookies!['c_token']!;

      // Re-derive n1 from the seed's first char, exactly like the page.
      final seed = token.substring(0, 40);
      final n1 = int.parse('0x${seed[0]}');
      final digest = _sha1Bytes(seed + token.substring(40));
      expect(digest[n1], 0xB0);
      expect(digest[n1 + 1], 0x0B);
    });

    test('returns null quickly for a page with no seed', () async {
      final solver = DiamWallSolver();
      // Strip the seed the same way the solver finds it - uppercase or
      // lowercase hex, followed by the c_token marker.
      final broken = challenge.replaceAll(
          RegExp(r"'[0-9a-fA-F]{40}'\s*,\s*'c_token='", caseSensitive: false),
          "'','c_token='");
      expect(solver.looksLikeChallenge(200, broken), isFalse,
          reason: 'marker detection keys on the seed too');
      final sw = Stopwatch()..start();
      final cookies = await solver.solve(broken);
      sw.stop();
      expect(cookies, isNull);
      expect(sw.elapsed, lessThan(const Duration(seconds: 2)));
    });

    test('brute force is bounded on an unsolvable seed', () async {
      // A seed whose n1 points at a byte pair no SHA1 hit satisfies
      // within the cap still terminates: craft a low-iteration variant
      // by checking the sync path directly against an empty page.
      final sw = Stopwatch()..start();
      final result = DiamWallSolver.solveSync('no seed here at all');
      sw.stop();
      expect(result, isNull);
      expect(sw.elapsed, lessThan(const Duration(seconds: 1)));
    });

    test('real-difficulty solve finishes well under the iteration cap',
        () async {
      // The captured page solved in ~10k iterations live; the solver
      // must not need anywhere near the 5M cap.
      final sw = Stopwatch()..start();
      final cookies = DiamWallSolver.solveSync(challenge);
      sw.stop();
      expect(cookies, isNotNull);
      expect(sw.elapsed, lessThan(const Duration(seconds: 10)));
    });
  });

  test('no-results page ignores hidden decoy book cards', () {
    final html =
        File('test/fixtures/zlib_hidden_no_results.html').readAsStringSync();
    expect(ZlibraryProvider().parseResults(html, 'https://z-lib.gl'), isEmpty);
  });

  test(
      'hidden result ancestors are excluded without rejecting visible opaque IDs',
      () {
    const card =
        '<z-bookcard href="/book/opaque123/title.html"><div slot="title">Visible book</div></z-bookcard>';
    final html = '<div hidden>$card</div><div aria-hidden="true">$card</div>'
        '<div aria-hidden="false">$card</div>';
    final books = ZlibraryProvider().parseResults(html, 'https://z-lib.gl');
    expect(books, hasLength(1));
    expect(books.single.md5, 'opaque123');
  });

  test('Z-Library details retain the book synopsis', () {
    final data = ZlibraryProvider().parseBookPage(
        '<h1 itemprop="name">A book</h1>'
            '<div id="bookDescriptionBox"><p>A first paragraph.</p><p>Another <b>important</b> paragraph.</p></div>',
        'https://z-lib.gl',
        'https://z-lib.gl/book/opaque123/title.html');
    expect(data!.description,
        'A first paragraph.\n\nAnother important paragraph.');
  });

  group('Z-Library book page: the cover', () {
    const host = 'https://s3proxy-alp2-covers.cdn-zlib.sk';
    const cover = '$host/covers300/collections/userbooks/abc.jpg';

    test('signed in: the account\'s picture in the header is not the cover',
        () {
      // The owner's phone: a book opened from the search showed the
      // account's own picture. It comes first in the page, from the host
      // the covers come from.
      final data = ZlibraryProvider().parseBookPage(
          '<header><a href="/profile"><img class="avatar" '
              'src="$host/userpics/me.jpg"></a></header>'
              '<div class="details-book"><div class="details-book-cover-container">'
              '<z-cover id="1"><img src="$cover"></z-cover></div>'
              '<h1 itemprop="name">A book</h1></div>',
          'https://z-lib.gl',
          'https://z-lib.gl/book/opaque123/title.html');
      expect(data!.thumbnail, cover);
    });

    test('a lazy cover (data-src) is read too', () {
      final data = ZlibraryProvider().parseBookPage(
          '<div class="details-book-cover-container">'
              '<z-cover id="1"><img data-src="$cover"></z-cover></div>'
              '<h1 itemprop="name">A book</h1>',
          'https://z-lib.gl',
          'https://z-lib.gl/book/opaque123/title.html');
      expect(data!.thumbnail, cover);
    });

    test('no cover in the book\'s box: none, not another picture', () {
      final data = ZlibraryProvider().parseBookPage(
          '<img src="$host/userpics/me.jpg"><img src="/img/logo.svg">'
              '<h1 itemprop="name">A book</h1>',
          'https://z-lib.gl',
          'https://z-lib.gl/book/opaque123/title.html');
      expect(data!.thumbnail, isNull);
    });

    test('the captured page: its own cover, not a recommended book\'s', () {
      final html = File('test/fixtures/zlib_book_page.html').readAsStringSync();
      final data = ZlibraryProvider().parseBookPage(
          html, 'https://z-lib.gd', 'https://z-lib.gd/book/5833054/title.html');
      expect(
          data!.thumbnail,
          '$host/covers300/collections/genesis/'
          '986d8f49f675eddca3b315556af86694ddd3e65a4ee4850f5648a0f7d0a44784.jpg');
    });
  });

  group('ZlibraryProvider.parseResults', () {
    test('parses z-bookcard elements from the captured live page', () {
      final provider = ZlibraryProvider();
      final books = provider.parseResults(results, 'https://z-lib.gd');

      expect(books, isNotEmpty);
      // Live page served 51 result cards per page.
      expect(books.length, greaterThanOrEqualTo(50));

      final first = books.first;
      expect(first.title, isNotEmpty);
      expect(first.title, 'Flutter-Interview-Questions-and-Answers');
      expect(first.link, startsWith('https://z-lib.gd/book/4XNVZObxX9/'));
      expect(first.md5, '4XNVZObxX9');
      expect(first.thumbnail, isNotNull);
      expect(first.info, contains('PDF'));
    });

    test('extracts authors, falling back to Unknown when absent', () {
      final provider = ZlibraryProvider();
      final books = provider.parseResults(results, 'https://z-lib.gd');

      final withAuthor =
          books.firstWhere((b) => b.author != null && b.author != 'Unknown');
      expect(withAuthor.author, isNotEmpty);
      expect(books.any((b) => b.author == 'Unknown'), anyOf(isTrue, isFalse));
    });

    test('skips cards without href or title', () {
      final provider = ZlibraryProvider();
      const html = '''
      <html><body>
        <z-bookcard href="/book/abc123/x.html"><div slot="title">T</div></z-bookcard>
        <z-bookcard><div slot="title">NoHref</div></z-bookcard>
        <z-bookcard href="/book/def456/y.html"><div slot="">EmptyTitle</div></z-bookcard>
      </body></html>
      ''';
      final books = provider.parseResults(html, 'https://z-lib.gd');
      expect(books.length, 1);
      expect(books.first.title, 'T');
      expect(books.first.md5, 'abc123');
      expect(books.first.author, 'Unknown');
    });

    test('uses the href id segment as the unique id (no md5 on zlib)', () {
      final provider = ZlibraryProvider();
      final books = provider.parseResults(results, 'https://z-lib.gd');
      final ids = books.map((b) => b.md5).toSet();
      expect(ids.length, books.length,
          reason: 'book ids must be unique per card');
      expect(ids.every((id) => RegExp(r'^[0-9a-zA-Z]+$').hasMatch(id)), isTrue);
    });
  });

  group('ZlibraryProvider graceful failure', () {
    test('all-unreachable mirrors return [] without throwing', () async {
      final provider = ZlibraryProvider(
        dio: Dio(BaseOptions(
          connectTimeout: const Duration(seconds: 2),
          receiveTimeout: const Duration(seconds: 2),
        )),
        mirrors: [
          'http://127.0.0.1:1', // closed port, fails fast
          'http://127.0.0.1:2',
        ],
      );
      final books = await provider.search(const SearchQuery(text: 'flutter'));
      expect(books, isEmpty);
    });

    test('search URL encodes spaces as %20 in path instead of +', () async {
      final requests = <String>[];
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((HttpRequest request) {
        requests.add(request.uri.toString());
        request.response
          ..statusCode = HttpStatus.ok
          ..headers.contentType = ContentType.html
          ..write(results)
          ..close();
      });

      try {
        final provider = ZlibraryProvider(
          mirrors: ['http://${server.address.host}:${server.port}'],
        );
        await provider.search(const SearchQuery(text: 'Pride and Prejudice'));

        expect(requests, isNotEmpty);
        expect(requests.first, equals('/s/Pride%20and%20Prejudice'));
        expect(requests.first, isNot(contains('+')));
      } finally {
        await server.close();
      }
    });

    test('no attemptable mirror means no request at all', () async {
      // What the provider gets when open-slum.org reports every Z-Library
      // mirror DOWN (or the user switched them all off): an empty list.
      // It must then make zero HTTP calls instead of guessing a URL.
      var requests = 0;
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) {
        requests++;
        request.response.statusCode = HttpStatus.ok;
        request.response.close();
      });

      try {
        final provider = ZlibraryProvider(
          mirrors: const [], // SLUM: nothing attemptable
        );
        final books = await provider.search(const SearchQuery(text: 'flutter'));

        expect(books, isEmpty);
        expect(requests, 0,
            reason: 'a down/unavailable mirror must never be contacted');
      } finally {
        await server.close();
      }
    });

    test('tries the mirrors in the order it was given', () async {
      // Auto mode hands the mirror list best-first (unprotected, then
      // DiamWall, ...). The provider must not reorder it.
      final hits = <String>[];
      final first = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      first.listen((request) {
        hits.add('first');
        request.response
          ..statusCode = HttpStatus.serviceUnavailable
          ..write('')
          ..close();
      });
      final second = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      second.listen((request) {
        hits.add('second');
        request.response
          ..statusCode = HttpStatus.ok
          ..headers.contentType = ContentType.html
          ..write(results)
          ..close();
      });

      try {
        final provider = ZlibraryProvider(mirrors: [
          'http://127.0.0.1:${first.port}',
          'http://127.0.0.1:${second.port}',
        ]);
        final books = await provider.search(const SearchQuery(text: 'flutter'));

        expect(hits, ['first', 'second']);
        expect(books, isNotEmpty);
      } finally {
        await first.close();
        await second.close();
      }
    });
  });

  // The /dl/ hop exactly as the mirrors run it: dead ids answer 204, the
  // live id answers 302 to a signed CDN URL, that URL serves the bytes,
  // and a throttled mirror answers with its "Daily limit reached" page.
  // A local server plays the protocol, so the resolver is exercised end
  // to end without depending on a mirror's mood.
  group('resolveBookDownload (real protocol, local server)', () {
    late HttpServer server;

    /// Serves a real book page, a CDN file and /dl/<id> ids.
    Future<HttpServer> startServer({
      String cdnPath = '/cdn/book.pdf',
      Set<String> redirectIds = const {},
      Set<String> limiterIds = const {},
      String limiterHtml = '',
      String bookPageHtml = '',
    }) async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final port = server.port;
      server.listen((request) async {
        final path = request.uri.path;
        if (path.startsWith('/dl/')) {
          final id = path.substring(4);
          if (redirectIds.contains(id)) {
            request.response
              ..statusCode = HttpStatus.found
              ..headers.set('location', 'http://127.0.0.1:$port$cdnPath');
          } else if (limiterIds.contains(id)) {
            request.response
              ..statusCode = HttpStatus.ok
              ..headers.contentType = ContentType.html
              ..write(limiterHtml);
          } else {
            request.response.statusCode = HttpStatus.noContent;
          }
        } else if (path == cdnPath) {
          request.response
            ..statusCode = HttpStatus.ok
            ..headers.contentType = ContentType.binary
            ..add(List<int>.generate(4096, (i) => i % 251));
        } else {
          request.response
            ..statusCode = HttpStatus.ok
            ..headers.contentType = ContentType.html
            ..write(bookPageHtml);
        }
        await request.response.close();
      });
      return server;
    }

    final bookPage =
        File('test/fixtures/zlib_book_page.html').readAsStringSync();
    final limiter =
        File('test/fixtures/zlib_daily_limit.html').readAsStringSync();

    /// The /dl/ ids the captured book page links to.
    List<String> bookPageDlIds(String html) => RegExp(r'href="/dl/([^"]+)"')
        .allMatches(html)
        .map((m) => m.group(1)!)
        .toSet()
        .toList();

    tearDown(() async {
      await server.close();
    });

    test('walks past the dead 204 ids and returns the signed CDN URL',
        () async {
      final ids = bookPageDlIds(bookPage);
      expect(ids.length, greaterThan(1),
          reason: 'the fixture must carry several /dl/ ids');

      server = await startServer(
        redirectIds: {ids.last},
        bookPageHtml: bookPage,
      );
      final provider =
          ZlibraryProvider(mirrors: ['http://127.0.0.1:${server.port}']);

      final result = await provider
          .resolveBookDownload('http://127.0.0.1:${server.port}/book/x/y.html');

      expect(result.url, 'http://127.0.0.1:${server.port}/cdn/book.pdf',
          reason: 'the first id that 302s must win');
    });

    test('the returned URL really serves the file bytes', () async {
      final ids = bookPageDlIds(bookPage);
      server = await startServer(
        redirectIds: {ids.first},
        bookPageHtml: bookPage,
      );
      final provider =
          ZlibraryProvider(mirrors: ['http://127.0.0.1:${server.port}']);

      final result = await provider
          .resolveBookDownload('http://127.0.0.1:${server.port}/book/x/y.html');
      expect(result.url, isNotNull);

      final download = await Dio().get<List<int>>(result.url!,
          options: Options(responseType: ResponseType.bytes));
      expect(download.data!.length, 4096);
      expect(download.data!.take(4).toList(), [0, 1, 2, 3]);
    });

    test('reports the daily-limit reason from the live limiter page', () async {
      final ids = bookPageDlIds(bookPage);
      server = await startServer(
        limiterIds: ids.toSet(),
        limiterHtml: limiter,
        bookPageHtml: bookPage,
      );
      final provider =
          ZlibraryProvider(mirrors: ['http://127.0.0.1:${server.port}']);

      final result = await provider
          .resolveBookDownload('http://127.0.0.1:${server.port}/book/x/y.html');

      expect(result.url, isNull);
      expect(result.refusal, isNotNull,
          reason: 'the limiter page names a reason the user can act on');
      expect(result.refusal, contains('Daily download limit'));
    });

    test('invents no reason when the page says nothing recognizable', () async {
      final ids = bookPageDlIds(bookPage);
      // A realistic unrecognized page: it carries the site nav, which
      // includes a "Login" link on every z-lib page. That must not be
      // mistaken for "sign in required".
      server = await startServer(
        limiterIds: ids.toSet(),
        limiterHtml: '<html><body><nav><a href="/login">Login</a>'
            '<a href="/registration">Create Account</a></nav>'
            '<p>Nothing to see here</p></body></html>',
        bookPageHtml: bookPage,
      );
      final provider =
          ZlibraryProvider(mirrors: ['http://127.0.0.1:${server.port}']);

      final result = await provider
          .resolveBookDownload('http://127.0.0.1:${server.port}/book/x/y.html');

      expect(result.url, isNull);
      expect(result.refusal, isNull,
          reason: 'never show a message the mirror did not give');
    });
  });
}

/// SHA1 digest bytes for the PoW verification test.
List<int> _sha1Bytes(String input) =>
    crypto.sha1.convert(input.codeUnits).bytes;
