// The first run's pages, in their order: welcome, storage, account,
// translation engine, notifications and updates, theme - and no
// donation or sponsor page.

// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Project imports:
import 'package:openlib/l10n/app_localizations.dart';
import 'package:openlib/ui/onboarding/onboarding_page.dart';

class _FakePathProvider extends PathProviderPlatform {
  static const base = '/tmp/openlib_onboarding_test';

  @override
  Future<String?> getApplicationSupportPath() async => base;

  @override
  Future<String?> getApplicationDocumentsPath() async => base;

  @override
  Future<String?> getTemporaryPath() async => base;
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    PathProviderPlatform.instance = _FakePathProvider();
    Directory(_FakePathProvider.base).createSync(recursive: true);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> pumpPage(WidgetTester tester, {double scale = 1}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(411, 860);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ko'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: const OnboardingPage(storagePath: _FakePathProvider.base),
      ),
    ));
    await settle(tester);
  }

  const order = ['welcome', 'storage', 'account', 'engine', 'notify', 'theme'];

  for (final scale in [1.0, 1.3]) {
    testWidgets('six pages in order, back and forth (text x$scale)',
        (tester) async {
      await pumpPage(tester, scale: scale);
      expect(find.byKey(const ValueKey('onboardingBack')), findsNothing);
      for (var i = 0; i < order.length; i++) {
        expect(find.byKey(ValueKey('onboarding-${order[i]}')), findsOneWidget,
            reason: order[i]);
        expect(tester.takeException(), isNull, reason: order[i]);
        if (order[i] == 'account') {
          // Not signed in: the button says it can wait.
          expect(find.byKey(const ValueKey('syncSignIn')), findsOneWidget);
          expect(find.text('나중에'), findsOneWidget);
        }
        if (order[i] == 'engine') {
          expect(find.byKey(const ValueKey('translationEngine')),
              findsOneWidget);
        }
        if (i < order.length - 1) {
          await tester.tap(find.byKey(const ValueKey('onboardingNext')));
          await settle(tester);
        }
      }
      expect(find.text('시작하기'), findsOneWidget);
      // Nothing asks for money.
      expect(find.textContaining('GitHub'), findsNothing);
      expect(find.textContaining('후원'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('onboardingBack')));
      await settle(tester);
      expect(find.byKey(const ValueKey('onboarding-notify')), findsOneWidget);
    });
  }
}
