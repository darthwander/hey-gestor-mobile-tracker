import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hey_gestor_mobile_tracker/src/features/auth/application/auth_controller.dart';
import 'package:hey_gestor_mobile_tracker/src/features/auth/presentation/login_page.dart';
import 'package:hey_gestor_mobile_tracker/src/features/auth/presentation/splash_page.dart';
import 'package:hey_gestor_mobile_tracker/src/features/dashboard/presentation/dashboard_page.dart';
import 'package:hey_gestor_mobile_tracker/src/features/settings/presentation/settings_page.dart';
import 'package:hey_gestor_mobile_tracker/src/features/tasks/domain/pending_task.dart';
import 'package:hey_gestor_mobile_tracker/src/features/tasks/presentation/tasks_page.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/application/work_logs_controller.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/presentation/export_page.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/presentation/home_page.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/presentation/work_log_detail_page.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/presentation/work_log_form_page.dart';
import 'package:hey_gestor_mobile_tracker/src/features/work_logs/presentation/work_log_list_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authControllerProvider);
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      if (auth.isLoading) return '/splash';
      final loggedIn = auth.valueOrNull != null;
      final onLogin = state.matchedLocation == '/login';
      final onSplash = state.matchedLocation == '/splash';

      if (!loggedIn && !onLogin) return '/login';
      if (loggedIn && (onLogin || onSplash)) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/', builder: (_, __) => const HomePage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/activities', builder: (_, __) => const WorkLogListPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/dashboard', builder: (_, __) => const DashboardPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/settings', builder: (_, __) => const SettingsPage()),
            ],
          ),
        ],
      ),
      GoRoute(path: '/tasks', builder: (_, __) => const TasksPage()),
      GoRoute(
        path: '/new-work-log',
        builder: (_, state) => WorkLogFormPage(prefillTask: state.extra as PendingTask?),
      ),
      GoRoute(
        path: '/edit-work-log/:localId',
        builder: (context, state) => WorkLogDetailEditLoader(localId: state.pathParameters['localId']!),
      ),
      GoRoute(
        path: '/work-logs/:localId',
        builder: (_, state) => WorkLogDetailPage(localId: state.pathParameters['localId']!),
      ),
      GoRoute(path: '/export', builder: (_, __) => const ExportPage()),
    ],
  );
});

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.schedule_outlined), label: 'Atividades'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Configuracoes'),
        ],
      ),
    );
  }
}

class WorkLogDetailEditLoader extends ConsumerWidget {
  const WorkLogDetailEditLoader({super.key, required this.localId});

  final String localId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workLog = ref
        .watch(workLogsControllerProvider)
        .valueOrNull
        ?.where((item) => item.localId == localId)
        .firstOrNull;
    if (workLog == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return WorkLogFormPage(initial: workLog);
  }
}
