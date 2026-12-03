import 'package:go_router/go_router.dart';

import '../features/fasting/fast_history_list.dart';
import '../features/fasting/fasting_screens.dart';
import '../features/plans/flexi_plan_screen.dart';
import '../features/plans/plans_screen.dart';
import '../features/settings/data_settings_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/tracking/tracking_screens.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/dashboard',
  routes: [
    GoRoute(path: '/dashboard', builder: (_, _) => const DashboardScreen()),
    GoRoute(
      path: '/fast/history',
      builder: (_, _) => const FastHistoryScreen(),
    ),
    GoRoute(
      path: '/fast/all',
      builder: (_, _) => const FastHistoryListScreen(),
    ),
    GoRoute(path: '/plans', builder: (_, _) => const PlansScreen()),
    GoRoute(path: '/plans/flexi', builder: (_, _) => const FlexiPlanScreen()),
    GoRoute(path: '/tracking', builder: (_, _) => const TrackingHomeScreen()),
    GoRoute(path: '/tracking/weight', builder: (_, _) => const WeightScreen()),
    GoRoute(path: '/tracking/blood', builder: (_, _) => const BloodScreen()),
    GoRoute(path: '/tracking/body', builder: (_, _) => const BodyScreen()),
    GoRoute(path: '/notes', builder: (_, _) => const NotesScreen()),
    GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
    GoRoute(
      path: '/settings/data',
      builder: (_, _) => const DataSettingsScreen(),
    ),
  ],
);
