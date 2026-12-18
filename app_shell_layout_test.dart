import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tdp_racing_next/core/providers.dart';
import 'package:tdp_racing_next/core/widgets/app_shell.dart';
import 'package:tdp_racing_next/domain/race_models.dart';
import 'package:tdp_racing_next/features/dashboard/dashboard_page.dart';

void configureDesktopViewport(WidgetTester tester, Size size) {
  debugDefaultTargetPlatformOverride = TargetPlatform.windows;
  addTearDown(() => debugDefaultTargetPlatformOverride = null);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

ProviderScope testScope({required Widget child}) => ProviderScope(
  overrides: [
    // Keep layout tests independent from SQLite/path-provider plugins.
    appSnapshotProvider.overrideWith(
      (ref) async => const AppSnapshot(drivers: [], races: [], results: []),
    ),
  ],
  child: MaterialApp(home: child),
);

void main() {
  testWidgets(
    'AppShell expands routed content across a wide desktop viewport',
    (tester) async {
      configureDesktopViewport(tester, const Size(2047, 1078));
      const contentKey = ValueKey('wide-page-content');

      await tester.pumpWidget(
        testScope(
          child: const AppShell(
            location: '/dashboard',
            child: ColoredBox(key: contentKey, color: Color(0xFF101010)),
          ),
        ),
      );

      await tester.pumpAndSettle();
      final contentSize = tester.getSize(find.byKey(contentKey));
      expect(contentSize.width, greaterThan(1700));
      expect(contentSize.width, lessThanOrEqualTo(1900));
    },
  );

  testWidgets(
    'DashboardPage fills the available width at the desktop resolution',
    (tester) async {
      configureDesktopViewport(tester, const Size(1668, 895));

      await tester.pumpWidget(
        testScope(
          child: const AppShell(location: '/dashboard', child: DashboardPage()),
        ),
      );

      // The Top 3 uses a repeating glow animation, so pump explicit frames
      // instead of pumpAndSettle (which can never settle on an infinite animation).
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        tester.takeException(),
        isNull,
        reason: 'Dashboard must lay out without unbounded-height render exceptions.',
      );

      final dashboardSize = tester.getSize(
        find.byKey(const ValueKey('dashboard-page-root')),
      );
      // 1668 px viewport minus the 68 px desktop gutters.
      expect(dashboardSize.width, greaterThan(1500));
    },
  );

  testWidgets('AppShell uses a touch navigation bar on Android', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      testScope(
        child: const AppShell(
          location: '/dashboard',
          child: ColoredBox(color: Color(0xFF101010)),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('TDP RACING'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
