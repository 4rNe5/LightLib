// The batch queue at the top of the library: hidden while empty; each
// book's stage and paragraphs, what a batch left and the way to finish
// it; stop while books are in batches, tidy once they are over.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/services/translation/batch_translation_service.dart';
import 'package:openlib/ui/components/batch_translation_card.dart';

void main() {
  final service = BatchTranslationService.instance;
  tearDown(service.debugReset);

  Widget app() => MaterialApp(
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
            body: SizedBox(width: 360, child: BatchTranslationCard())),
      );

  BatchJob job(String file, BatchJobStage stage, int done, int total) =>
      BatchJob(
          fileName: file,
          title: '$file 제목이 아주 긴 라이트노벨 제목이라서 한 줄에 다 안 들어감',
          target: 'ko',
          added: DateTime(2026),
          stage: stage,
          done: done,
          total: total);

  testWidgets('nothing while the queue is empty', (tester) async {
    service.debugSetJobs([]);
    await tester.pumpWidget(app());
    expect(find.byKey(const ValueKey('batchTranslationCard')), findsNothing);
  });

  testWidgets('books in batches: progress, and stop', (tester) async {
    service.debugSetJobs([
      job('a.epub', BatchJobStage.translating, 120, 3000),
      job('b.epub', BatchJobStage.queued, 0, 0),
    ]);
    await tester.pumpWidget(app());
    expect(find.byKey(const ValueKey('batchTranslationCard')), findsOneWidget);
    expect(find.byKey(const ValueKey('batchCancelAll')), findsOneWidget);
    expect(find.textContaining('120/3000'), findsOneWidget);
    expect(find.textContaining('배치 처리 중'), findsOneWidget);
    expect(find.byKey(const ValueKey('batchCancel-b.epub')), findsOneWidget);
    expect(find.text('용어집·요청 준비 중'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('over: what was left, and the way to finish it', (tester) async {
    service.debugSetJobs([
      job('a.epub', BatchJobStage.done, 2990, 3000),
      job('b.epub', BatchJobStage.done, 100, 100),
    ]);
    await tester.pumpWidget(app());
    expect(find.byKey(const ValueKey('batchClearFinished')), findsOneWidget);
    expect(find.textContaining('번역 안 된 문단 10개 남음'), findsOneWidget);
    expect(
        find.byKey(const ValueKey('batchFinishRest-a.epub')), findsOneWidget);
    expect(find.byKey(const ValueKey('batchFinishRest-b.epub')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
