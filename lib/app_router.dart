import 'package:go_router/go_router.dart';
import 'package:tdp_racing_next/core/widgets/app_shell.dart';
import 'package:tdp_racing_next/features/dashboard/dashboard_page.dart';
import 'package:tdp_racing_next/features/drivers/drivers_page.dart';
import 'package:tdp_racing_next/features/forecast/forecast_page.dart';
import 'package:tdp_racing_next/features/import/import_page.dart';
import 'package:tdp_racing_next/features/mobile/mobile_settings_page.dart';
import 'package:tdp_racing_next/core/providers.dart';
import 'package:tdp_racing_next/features/how/how_page.dart';
import 'package:tdp_racing_next/features/races/races_page.dart';
import 'package:tdp_racing_next/features/settings/settings_page.dart';
import 'package:tdp_racing_next/features/standings/standings_page.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/dashboard',
  routes: <RouteBase>[
    ShellRoute(
      builder: (context, state, child) =>
          AppShell(location: state.uri.path, child: child),
      routes: <RouteBase>[
        GoRoute(
          path: '/dashboard',
          builder: (context, state) => const DashboardPage(),
        ),
        GoRoute(
          path: '/standings',
          builder: (context, state) => const StandingsPage(),
        ),
        GoRoute(
          path: '/drivers',
          builder: (context, state) => const DriversPage(),
        ),
        GoRoute(path: '/races', builder: (context, state) => const RacesPage()),
        GoRoute(
          path: '/forecast',
          builder: (context, state) => const ForecastPage(),
        ),
        GoRoute(path: '/how', builder: (context, state) => const HowPage()),
        GoRoute(
          path: '/import',
          builder: (context, state) => const ImportPage(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => isMobileReadOnly
              ? const MobileSettingsPage()
              : const SettingsPage(),
        ),
      ],
    ),
  ],
);
