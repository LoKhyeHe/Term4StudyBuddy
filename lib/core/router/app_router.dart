import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../screens/dashboard/dashboard_screen.dart';
import '../../screens/sessions/sessions_screen.dart';
import '../../screens/shell/app_shell.dart';
import '../../screens/subjects/subject_detail_screen.dart';
import '../../screens/subjects/subjects_screen.dart';
import '../../screens/timer/timer_screen.dart';
import '../../screens/news/news_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/dashboard',
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: DashboardScreen()),
          ),
          GoRoute(
            path: '/subjects',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SubjectsScreen()),
          ),
          GoRoute(
            path: '/subjects/:id',
            pageBuilder: (_, state) => NoTransitionPage(
              child: SubjectDetailScreen(
                subjectId: state.pathParameters['id']!,
              ),
            ),
          ),
          GoRoute(
            path: '/timer',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: TimerScreen()),
          ),
          GoRoute(
            path: '/sessions',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SessionsScreen()),
          ),
          GoRoute(
            path: '/news',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: NewsScreen()),
          ),
        ],
      ),
    ],
  );
});
