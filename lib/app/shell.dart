import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/prefs/app_prefs.dart';
import '../design_system/tokens.dart';
import 'back_handling.dart';
import 'providers.dart';

/// Contrôleur de sortie partagé (réinitialisé par toute navigation).
final exitGuardProvider = Provider<DoubleBackExitGuard>((ref) => DoubleBackExitGuard(ref.watch(clockProvider)));

/// Mécanisme système de sortie, remplaçable en test.
final systemExitProvider = Provider<Future<void> Function()>(
  (ref) =>
      () => SystemNavigator.pop(),
);

const appTabs = [
  (path: '/home', label: 'Accueil', icon: Icons.home_outlined, selected: Icons.home_rounded),
  (path: '/projects', label: 'Projets', icon: Icons.folder_open_outlined, selected: Icons.folder_rounded),
  (path: '/simulate', label: 'Simuler', icon: Icons.calculate_outlined, selected: Icons.calculate_rounded),
  (path: '/tracking', label: 'Suivi', icon: Icons.bar_chart_outlined, selected: Icons.bar_chart_rounded),
  (path: '/profile', label: 'Profil', icon: Icons.person_outline_rounded, selected: Icons.person_rounded),
];

/// Coquille des 5 onglets : état de chaque onglet conservé (IndexedStack),
/// retour sur une racine d'onglet => Accueil ; sur l'accueil => double appui.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.resumed) {
      ref.read(exitGuardProvider).reset();
    }
  }

  @override
  void didUpdateWidget(covariant AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.shell.currentIndex != widget.shell.currentIndex) ref.read(exitGuardProvider).reset();
  }

  void _select(int i) {
    ref.read(exitGuardProvider).reset();
    widget.shell.goBranch(i, initialLocation: i == widget.shell.currentIndex);
  }

  Future<void> _onRootBack() async {
    final guard = ref.read(exitGuardProvider);
    if (widget.shell.currentIndex != 0) {
      guard.reset();
      widget.shell.goBranch(0);
      return;
    }
    if (guard.onBack()) {
      ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
      await ref.read(systemExitProvider)();
      return;
    }
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: const Text('Appuyez encore pour quitter'), duration: guard.window));
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(prefsProvider);
    final motion = MotionPolicy.of(context, prefs);
    final c = context.colors;
    return PopScope<Object?>(
      // Racines interceptées : pas d'animation prédictive de sortie (conséquence assumée).
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _onRootBack();
      },
      child: Scaffold(
        body: TabFadeScope(enabled: motion.transitions, child: widget.shell),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            color: c.surface,
            border: Border(top: BorderSide(color: c.outline.withValues(alpha: 0.6))),
          ),
          child: NavigationBar(
            selectedIndex: widget.shell.currentIndex,
            onDestinationSelected: _select,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: [
              for (final t in appTabs)
                NavigationDestination(
                  icon: Icon(t.icon),
                  selectedIcon: Icon(t.selected),
                  label: t.label,
                  tooltip: t.label,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Active ou non le fondu entre onglets (lu par [FadeIndexedStack]).
class TabFadeScope extends InheritedWidget {
  const TabFadeScope({super.key, required this.enabled, required super.child});
  final bool enabled;
  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<TabFadeScope>()?.enabled ?? true;
  @override
  bool updateShouldNotify(TabFadeScope old) => old.enabled != enabled;
}

/// Pile indexée avec fondu léger (180 ms) : les navigateurs des onglets ne sont
/// jamais recréés, leur état (défilement, filtres) est conservé.
class FadeIndexedStack extends StatefulWidget {
  const FadeIndexedStack({super.key, required this.index, required this.children});
  final int index;
  final List<Widget> children;
  @override
  State<FadeIndexedStack> createState() => _FadeIndexedStackState();
}

class _FadeIndexedStackState extends State<FadeIndexedStack> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Motion.tab, value: 1);
  late final Animation<double> _fade = CurvedAnimation(parent: _c, curve: Curves.easeOut);

  @override
  void didUpdateWidget(covariant FadeIndexedStack old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) {
      if (TabFadeScope.of(context)) {
        _c.forward(from: 0);
      } else {
        _c.value = 1;
      }
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          Offstage(
            offstage: i != widget.index,
            child: TickerMode(
              enabled: i == widget.index,
              // Structure identique pour tous les enfants : aucun sous-arbre n'est recréé.
              child: FadeTransition(
                opacity: i == widget.index ? _fade : const AlwaysStoppedAnimation<double>(1),
                child: widget.children[i],
              ),
            ),
          ),
      ],
    );
  }
}
