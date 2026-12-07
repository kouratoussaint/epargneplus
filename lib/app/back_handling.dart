import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/clock.dart';

/// Double appui retour sur l'accueil : le second appui dans la fenêtre
/// (2 s, temps monotone) quitte via le mécanisme système, jamais exit(0).
class DoubleBackExitGuard {
  DoubleBackExitGuard(this.clock, {this.window = const Duration(seconds: 2)});

  final Clock clock;
  final Duration window;
  int? _firstAt;

  bool get armed => _firstAt != null;

  /// Retourne true si l'application doit se fermer maintenant.
  bool onBack() {
    final now = clock.monotonicMs();
    final first = _firstAt;
    if (first != null && now - first <= window.inMilliseconds) {
      _firstAt = null;
      return true;
    }
    _firstAt = now;
    return false;
  }

  /// Changement de route ou d'onglet, pause/reprise, ouverture de modale.
  void reset() => _firstAt = null;
}

/// Observateur de navigation : toute navigation réinitialise le compteur de sortie.
class NavigationResetObserver extends NavigatorObserver {
  NavigationResetObserver(this.onNavigation);
  final VoidCallback onNavigation;
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => onNavigation();
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => onNavigation();
  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) => onNavigation();
  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => onNavigation();
}

enum DirtyChoice { saveDraft, discard, stay }

/// Formulaire modifié : retour système ou flèche => choix explicite, jamais de perte silencieuse.
/// Pendant un enregistrement, la sortie est bloquée jusqu'au commit.
class DirtyFormScope extends StatefulWidget {
  const DirtyFormScope({
    super.key,
    required this.dirty,
    required this.child,
    this.saving = false,
    this.onSaveDraft,
    this.onDiscard,
  });

  final bool dirty;
  final bool saving;
  final Widget child;
  final FutureOr<void> Function()? onSaveDraft;
  final FutureOr<void> Function()? onDiscard;

  @override
  State<DirtyFormScope> createState() => _DirtyFormScopeState();
}

class _DirtyFormScopeState extends State<DirtyFormScope> {
  bool _release = false;
  bool _asking = false;

  Future<void> _handle() async {
    if (widget.saving) {
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Enregistrement en cours…')));
      return;
    }
    if (_asking) return;
    _asking = true;
    final choice = await showDialog<DirtyChoice>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Quitter le formulaire ?'),
        content: const Text('Vos saisies ne sont pas enregistrées.'),
        actionsAlignment: MainAxisAlignment.end,
        actionsOverflowDirection: VerticalDirection.down,
        actionsOverflowButtonSpacing: 4,
        actions: [
          if (widget.onSaveDraft != null)
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(DirtyChoice.saveDraft),
              child: const Text('Enregistrer le brouillon'),
            ),
          TextButton(onPressed: () => Navigator.of(ctx).pop(DirtyChoice.discard), child: const Text('Abandonner')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(DirtyChoice.stay), child: const Text('Continuer')),
        ],
      ),
    );
    _asking = false;
    if (!mounted) return;
    switch (choice) {
      case DirtyChoice.saveDraft:
        await widget.onSaveDraft?.call();
      case DirtyChoice.discard:
        await widget.onDiscard?.call();
      case DirtyChoice.stay || null:
        return;
    }
    if (!mounted) return;
    setState(() => _release = true);
    // Pop contrôlé après reconstruction (canPop = true), sans récursion.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final canPop = _release || (!widget.dirty && !widget.saving);
    return PopScope<Object?>(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        // Un autre PopScope de la même page peut bloquer le retour (ex. étape précédente) :
        // on n'intervient que si c'est ce formulaire qui retient la sortie.
        if (didPop || canPop) return;
        _handle();
      },
      child: widget.child,
    );
  }
}
