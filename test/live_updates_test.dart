// What the Live Updates say: the downloads in one line (a series by its
// name), and Claude's batches by books done and paragraphs translated.

// Flutter imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:openlib/l10n/app_localizations_ko.dart';
import 'package:openlib/services/download_manager.dart';
import 'package:openlib/services/live_updates.dart';
import 'package:openlib/services/translation/batch_translation_service.dart';

DownloadTask _task(String id, String title, double progress) => DownloadTask(
      id: id,
      md5: id,
      title: title,
      mirrors: const [],
      format: 'epub',
      link: '',
      status: DownloadStatus.downloading,
      progress: progress,
    );

void main() {
  final l10n = AppLocalizationsKo();

  test('downloads of one series: its name, books done of all, how far', () {
    final c = downloadsContent(
        l10n,
        [
          _task('a', '転生したらスライムだった件 4', 0.5),
          _task('b', '転生したらスライムだった件 5', 0.0),
        ],
        2)!;
    expect(c.title, '転生したらスライムだった件');
    // (2 done + 0.5 + 0) of 4.
    expect(c.text, '2/4권 · 62%');
    expect(c.shortText, '62%');
    expect(downloadsContent(l10n, const [], 3), isNull);
  });

  test('one book: its title', () {
    final c = downloadsContent(l10n, [_task('a', 'Alone', 0.2)], 0)!;
    expect(c.title, 'Alone');
    expect(c.text, '0/1권 · 20%');
  });

  test('batches: books done, paragraphs translated; none left, none shown',
      () {
    BatchJob job(String title, BatchJobStage stage, int done, int total) =>
        BatchJob(
            fileName: '$title.epub',
            title: title,
            target: 'ko',
            added: DateTime(2026, 12, 14),
            stage: stage,
            done: done,
            total: total);
    final c = batchContent(l10n, [
      job('A', BatchJobStage.done, 100, 100),
      job('B', BatchJobStage.translating, 50, 100),
    ])!;
    expect(c.title, 'B');
    expect(c.text, '1/2권 완료 · 75%');
    expect(c.progress, 150);
    expect(c.max, 200);
    expect(batchContent(l10n, [job('A', BatchJobStage.done, 1, 1)]), isNull);
  });
}
