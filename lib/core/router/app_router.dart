import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/home/home_screen.dart';
import '../../features/routines/routine_screen.dart';
import '../../features/settings/data_policy_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/timer/timer_screen.dart';
import '../../features/zones/zone_detail_screen.dart';
import '../../features/zones/zones_screen.dart';
import '../models/routine.dart';
import '../widgets/app_shell.dart';
import '../widgets/calm_motion.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/zones',
                builder: (context, state) => const ZonesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/routine/:type',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final type = state.pathParameters['type'] == 'evening'
              ? RoutineType.evening
              : RoutineType.morning;
          return _calmPage(
            key: state.pageKey,
            child: RoutineScreen(type: type),
          );
        },
      ),
      GoRoute(
        path: '/zone/:id',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          return _calmPage(
            key: state.pageKey,
            child: ZoneDetailScreen(zoneId: state.pathParameters['id'] ?? ''),
          );
        },
      ),
      GoRoute(
        path: '/timer',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          final minutes =
              int.tryParse(state.uri.queryParameters['minutes'] ?? '') ?? 15;
          return _calmPage(
            key: state.pageKey,
            child: TimerScreen(requestedMinutes: minutes),
          );
        },
      ),
      GoRoute(
        path: '/data-policy',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          return _calmPage(
            key: state.pageKey,
            child: const DataPolicyScreen(),
          );
        },
      ),
    ],
  );
});

/// Открытие экрана: короткое проявление справа налево, без резкого среза.
Page<void> _calmPage({required LocalKey key, required Widget child}) {
  return CustomTransitionPage<void>(
    key: key,
    transitionDuration: calmEnter,
    reverseTransitionDuration: calmExit,
    child: child,
    transitionsBuilder: (context, animation, secondary, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
