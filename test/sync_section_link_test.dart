// Settings: "Link an e-ink reader" makes a one-time code and shows it to
// be typed on the e-ink reader (eink/); a code that cannot be made is
// said, not swallowed.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart' show User;

// Project imports:
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/services/sync/sync_engine.dart';
import 'package:openlib/services/sync/sync_service.dart';
import 'package:openlib/ui/components/sync_section.dart';

class _Signed extends SyncService {
  _Signed({this.fails = false}) : super.forTest();

  final bool fails;
  int asked = 0;

  @override
  bool get ready => true;

  @override
  User? get user => const User(
        id: 'u1',
        appMetadata: {},
        userMetadata: {},
        aud: 'authenticated',
        createdAt: '2026-12-05T00:00:00Z',
        email: 'reader@example.com',
      );

  @override
  Future<({String code, DateTime expires})> deviceLinkCode() async {
    asked++;
    if (fails) throw StateError('not_owner');
    return (code: 'K7QM-2XPA', expires: DateTime(2026, 12, 5, 16, 30));
  }
}

Future<void> _pump(WidgetTester tester, SyncService service) async {
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SingleChildScrollView(child: SyncSection(service: service)),
    ),
  ));
}

/// A service whose every run the connection stops.
class _Trying extends SyncService {
  _Trying() : super.forTest();
  final runs = <bool>[];

  @override
  Future<SyncReport?> syncNow(
      {bool quick = false,
      bool manual = false,
      HeldDeletes held = HeldDeletes.hold}) async {
    runs.add(quick);
    tryAgainLater(true, quick: quick);
    return null;
  }
}

/// A service whose last run the connection stopped.
class _CutOff extends _Signed {
  bool busy = false;

  @override
  bool get running => busy;
}

void main() {
  testWidgets('a run the connection stopped is made again, three times',
      (tester) async {
    final service = _Trying()..tryAgainLater(true, quick: false);
    await tester.pump(const Duration(seconds: 59));
    expect(service.runs, isEmpty);
    await tester.pump(const Duration(seconds: 1));
    expect(service.runs, [false]);
    await tester.pump(const Duration(minutes: 3));
    expect(service.runs, hasLength(2));
    await tester.pump(const Duration(minutes: 10));
    expect(service.runs, hasLength(3));
    await tester.pump(const Duration(hours: 5));
    expect(service.runs, hasLength(3));

    // One that went well: the next failure starts from a minute again.
    service
      ..tryAgainLater(false, quick: false)
      ..tryAgainLater(true, quick: true);
    await tester.pump(const Duration(minutes: 1));
    expect(service.runs.last, isTrue);
    service.dispose();
  });

  testWidgets('a run the connection stopped: said in words, not over a new one',
      (tester) async {
    final service = _CutOff()
      ..lastRun = DateTime(2026, 12, 27, 18, 4)
      ..lastReport = (SyncReport()
        ..failed('book 6.5.EPUB',
            http.ClientException('Failed host lookup: project')))
      ..lastError = 'book 6.5.EPUB: ClientException: Failed host lookup'
      ..lastFailedByNetwork = true;
    await _pump(tester, service);
    expect(find.text('Last sync 12/27 18:04: 1 not finished'), findsOneWidget);
    expect(find.textContaining('The connection dropped'), findsOneWidget);
    expect(find.textContaining('ClientException'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    service.busy = true;
    await _pump(tester, service);
    expect(find.byKey(const ValueKey('syncFailure')), findsNothing);
  });

  testWidgets('the code is shown, large, with what to do with it',
      (tester) async {
    final service = _Signed();
    await _pump(tester, service);
    await tester.tap(find.byKey(const ValueKey('syncLinkDevice')));
    await tester.pumpAndSettle();

    expect(service.asked, 1);
    expect(find.byKey(const ValueKey('syncLinkCode')), findsOneWidget);
    expect(find.text('K7QM-2XPA'), findsOneWidget);
    expect(find.textContaining('within 10 minutes'), findsOneWidget);
    expect(find.text('~ 12/5 16:30'), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('K7QM-2XPA'), findsNothing);
  });

  testWidgets('a code that cannot be made is said', (tester) async {
    await _pump(tester, _Signed(fails: true));
    await tester.tap(find.byKey(const ValueKey('syncLinkDevice')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.textContaining('Could not make a code'), findsOneWidget);
    expect(find.textContaining('not_owner'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });
}
