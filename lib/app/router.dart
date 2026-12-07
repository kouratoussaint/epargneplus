import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/engine/engine.dart';
import '../core/prefs/app_prefs.dart';
import '../design_system/design_system.dart';
import '../features/reports/presentation/reports_screen.dart';
import '../features/budget/presentation/budget_edit_screen.dart';
import '../features/budget/presentation/budget_screen.dart';
import '../features/update/presentation/update_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/ledger/presentation/operation_screen.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/onboarding/presentation/setup_screen.dart';
import '../features/onboarding/presentation/splash_screen.dart';
import '../features/projects/presentation/project_detail_screen.dart';
import '../features/projects/presentation/project_form_screen.dart';
import '../features/projects/presentation/projects_screen.dart';
import '../features/projects/presentation/replan_screen.dart';
import '../features/projects/presentation/schedule_screen.dart';
import '../features/settings/presentation/backup_screen.dart';
import '../features/settings/presentation/help_screen.dart';
import '../features/settings/presentation/profile_screen.dart';
import '../features/settings/presentation/security_screen.dart';
import '../features/settings/presentation/unlock_screen.dart';
import '../features/simulator/presentation/simulate_screen.dart';
import '../features/simulator/presentation/simulation_form_screen.dart';
import '../features/simulator/presentation/simulation_result_screen.dart';
import '../features/simulator/presentation/simulation_save_screen.dart';
import '../features/tracking/presentation/tracking_screen.dart';
import 'back_handling.dart';
import 'services.dart';
import 'shell.dart';

final rootNavigatorKeyProvider = Provider<GlobalKey<NavigatorState>>(
  (ref) => GlobalKey<NavigatorState>(debugLabel: 'root'),
);

/// Relaye les changements d'état (préférences, verrou) au routeur pour réévaluer les gardes.
class RouterRefresh extends ChangeNotifier {
  void ping() => notifyListeners();
}

const _publicRoutes = {'/splash', '/onboarding', '/setup', '/unlock', '/help'};

final routerProvider = Provider<GoRouter>((ref) {
  final rootKey = ref.watch(rootNavigatorKeyProvider);
  final refresh = RouterRefresh();
  ref.listen(lockedProvider, (_, _) => refresh.ping());
  ref.listen(prefsProvider.select((p) => (p.onboardingDone, p.setupDone)), (_, _) => refresh.ping());
  final reset = NavigationResetObserver(() => ref.read(exitGuardProvider).reset());
  List<NavigatorObserver> obs() => [NavigationResetObserver(() => ref.read(exitGuardProvider).reset())];

  GoRoute rootRoute(String path, Widget Function(GoRouterState s) b) =>
      GoRoute(path: path, parentNavigatorKey: rootKey, builder: (_, s) => b(s));

  final router = GoRouter(
    navigatorKey: rootKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    observers: [reset],
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (loc == '/splash') return null;
      if (ref.read(lockedProvider) && loc != '/unlock') return '/unlock';
      final p = ref.read(prefsProvider);
      if (!p.onboardingDone && !_publicRoutes.contains(loc)) return '/onboarding';
      return null;
    },
    errorBuilder: (context, state) => Scaffold(
      appBar: const SubPageBar(title: 'Page introuvable'),
      body: EmptyState(
        title: 'Cette page n’existe pas',
        message: 'Le lien ouvert ne correspond à aucun écran d’Épargne+.',
        action: AppButton(label: 'Revenir à l’accueil', expand: false, onPressed: () => context.go('/home')),
      ),
    ),
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/home'),
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: '/onboarding',
        builder: (_, s) => OnboardingScreen(replay: s.uri.queryParameters['replay'] == '1'),
      ),
      GoRoute(path: '/setup', builder: (_, _) => const SetupScreen()),
      GoRoute(path: '/unlock', builder: (_, _) => const UnlockScreen()),
      GoRoute(path: '/notifications', builder: (_, _) => const NotificationsScreen()),
      GoRoute(path: '/updates', builder: (_, _) => const UpdateScreen()),
      GoRoute(
        path: '/budget',
        builder: (_, s) => BudgetScreen(month: s.uri.queryParameters['month']),
      ),
      GoRoute(path: '/reports', builder: (_, _) => const ReportsScreen()),
      GoRoute(
        path: '/budget/edit/:month',
        builder: (_, s) => BudgetEditScreen(month: s.pathParameters['month']!),
      ),
      GoRoute(
        path: '/help',
        builder: (_, s) => HelpScreen(section: s.uri.queryParameters['section']),
      ),
      StatefulShellRoute(
        builder: (context, state, shell) => AppShell(shell: shell),
        navigatorContainerBuilder: (context, shell, children) =>
            FadeIndexedStack(index: shell.currentIndex, children: children),
        branches: [
          StatefulShellBranch(
            observers: obs(),
            routes: [GoRoute(path: '/home', builder: (_, _) => const HomeScreen())],
          ),
          StatefulShellBranch(
            observers: obs(),
            routes: [
              GoRoute(
                path: '/projects',
                builder: (_, _) => const ProjectsScreen(),
                routes: [
                  // Formulaires plein écran (navigation basse masquée, retour conservé).
                  rootRoute('new', (_) => const ProjectFormScreen()),
                  GoRoute(
                    path: ':id',
                    builder: (_, s) => ProjectDetailScreen(id: s.pathParameters['id']!),
                    routes: [
                      rootRoute('edit', (s) => ProjectFormScreen(editId: s.pathParameters['id'])),
                      rootRoute(
                        'deposit',
                        (s) => OperationScreen(
                          projectId: s.pathParameters['id']!,
                          type: LedgerType.deposit,
                          initialAmount: int.tryParse(s.uri.queryParameters['amount'] ?? ''),
                        ),
                      ),
                      rootRoute(
                        'withdraw',
                        (s) => OperationScreen(projectId: s.pathParameters['id']!, type: LedgerType.withdrawal),
                      ),
                      rootRoute(
                        'replan',
                        (s) => ReplanScreen(
                          projectId: s.pathParameters['id']!,
                          resume: s.uri.queryParameters['resume'] == '1',
                        ),
                      ),
                      GoRoute(
                        path: 'schedule',
                        builder: (_, s) => ScheduleScreen(projectId: s.pathParameters['id']!),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            observers: obs(),
            routes: [
              GoRoute(
                path: '/simulate',
                builder: (_, _) => const SimulateScreen(),
                routes: [
                  GoRoute(
                    path: 'amount',
                    builder: (_, _) => const SimulationFormScreen(mode: SimulationMode.amount),
                  ),
                  GoRoute(
                    path: 'duration',
                    builder: (_, _) => const SimulationFormScreen(mode: SimulationMode.duration),
                  ),
                  GoRoute(
                    path: 'capital',
                    builder: (_, _) => const SimulationFormScreen(mode: SimulationMode.capital),
                  ),
                  GoRoute(path: 'result', builder: (_, _) => const SimulationResultScreen()),
                  GoRoute(path: 'save', builder: (_, _) => const SimulationSaveScreen()),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            observers: obs(),
            routes: [
              GoRoute(
                path: '/tracking',
                builder: (_, _) => const TrackingScreen(),
                routes: [
                  GoRoute(
                    path: 'history',
                    builder: (_, s) => HistoryScreen(projectId: s.uri.queryParameters['project']),
                  ),
                  GoRoute(path: 'calendar', builder: (_, _) => const CalendarScreen()),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            observers: obs(),
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, _) => const ProfileScreen(),
                routes: [
                  GoRoute(path: 'experience', builder: (_, _) => const ExperienceScreen()),
                  GoRoute(path: 'security', builder: (_, _) => const SecurityScreen()),
                  GoRoute(path: 'backup', builder: (_, _) => const BackupScreen()),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
