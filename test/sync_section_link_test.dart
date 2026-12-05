// Settings: "Link an e-ink reader" makes a one-time code and shows it to
// be typed on the e-ink reader (eink/); a code that cannot be made is
// said, not swallowed.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

// Project imports:
import 'package:openlib/l10n/app_localizations.dart';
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

void main() {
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
