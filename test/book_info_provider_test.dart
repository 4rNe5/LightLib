// What a book's page keeps of an earlier visit: the page when it was
// read, nothing when it was not.

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:openlib/services/annas_archieve.dart';
import 'package:openlib/state/state.dart';

void main() {
  test('a page that could not be read is asked for at the next visit',
      () async {
    const url = 'https://mirror.example/book/1/x.html';
    var reads = 0;
    final container = ProviderContainer(overrides: [
      bookInfoReader.overrideWithValue((ref, url) async {
        if (++reads == 1) throw Exception('no address');
        return BookInfoData(
            title: 'A book',
            link: url,
            author: null,
            thumbnail: null,
            publisher: null,
            info: null,
            md5: '1',
            format: 'epub',
            mirror: null,
            description: null);
      }),
    ]);
    addTearDown(container.dispose);

    /// Opens the book's screen, waits for what it shows, closes it.
    Future<AsyncValue<BookInfoData>> visit() async {
      final screen = container.listen(bookInfoProvider(url), (_, __) {});
      try {
        await container.read(bookInfoProvider(url).future);
      } catch (_) {}
      final shown = screen.read();
      screen.close();
      await container.pump();
      return shown;
    }

    expect((await visit()).hasError, isTrue);
    expect((await visit()).value?.title, 'A book');
    expect(reads, 2);

    // Read once, the page is there without another request.
    expect((await visit()).value?.title, 'A book');
    expect(reads, 2);
  });
}
