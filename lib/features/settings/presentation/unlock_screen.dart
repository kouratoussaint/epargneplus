import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/services.dart';
import '../../../core/prefs/app_prefs.dart';
import '../../../core/security/lock_service.dart';
import '../../../design_system/design_system.dart';

/// Déverrouillage : PIN (dérivation lente, essais limités) ou biométrie système.
/// « Code oublié » ne contourne jamais le verrou : seul un effacement explicite est proposé,
/// suivi éventuellement de la restauration d'une sauvegarde chiffrée.
class UnlockScreen extends ConsumerStatefulWidget {
  const UnlockScreen({super.key});
  @override
  ConsumerState<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends ConsumerState<UnlockScreen> {
  String _pin = '';
  String? _error;
  bool _busy = false;
  Timer? _timer;
  Duration? _wait;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _refreshLockout();
      if (ref.read(prefsProvider).biometric) _bio();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refreshLockout() async {
    final w = await ref.read(lockServiceProvider).lockedOutFor();
    if (!mounted) return;
    setState(() => _wait = w);
    _timer?.cancel();
    if (w != null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) async {
        final w2 = await ref.read(lockServiceProvider).lockedOutFor();
        if (!mounted) return;
        setState(() => _wait = w2);
        if (w2 == null) _timer?.cancel();
      });
    }
  }

  void _open() {
    ref.read(lockedProvider.notifier).unlock();
    final p = ref.read(prefsProvider);
    context.go(!p.onboardingDone ? '/onboarding' : (!p.setupDone ? '/setup' : '/home'));
  }

  Future<void> _bio() async {
    final ok = await ref.read(biometricProvider).authenticate('Déverrouiller Épargne+');
    if (ok && mounted) _open();
  }

  Future<void> _submit() async {
    if (_busy || _pin.length < 4) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final r = await ref.read(lockServiceProvider).verify(_pin);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _pin = '';
    });
    switch (r) {
      case UnlockOk():
        _open();
      case UnlockWrong(:final remainingBeforeDelay):
        setState(() => _error = 'Code incorrect. $remainingBeforeDelay essai(s) avant une attente.');
      case UnlockLockedOut():
        setState(() => _error = 'Trop d’essais. Patientez avant de réessayer.');
        _refreshLockout();
    }
  }

  void _key(String k) {
    if (_wait != null || _busy) return;
    setState(() {
      _error = null;
      if (k == '⌫') {
        if (_pin.isNotEmpty) _pin = _pin.substring(0, _pin.length - 1);
      } else if (_pin.length < 8) {
        _pin += k;
      }
    });
  }

  Future<void> _forgot() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Code oublié'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sans le code, vos données ne peuvent pas être affichées. Vous pouvez effacer toutes les données de '
                'l’application et le verrou, puis restaurer une sauvegarde chiffrée si vous en avez une.\n\n'
                'Pour confirmer, saisissez EFFACER.',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                onChanged: (_) => setS(() {}),
                decoration: const InputDecoration(hintText: 'EFFACER'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: ctx.colors.error),
              onPressed: ctrl.text.trim() == 'EFFACER' ? () => Navigator.pop(ctx, true) : null,
              child: const Text('Tout effacer'),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
    if (ok != true) return;
    final db = ref.read(databaseProvider);
    await db.transaction(() async {
      for (final t in ['budget_allocations', 'budgets', 'inbox_items', 'milestone_events', 'reminder_rules']) {
        await db.customStatement('DELETE FROM $t');
      }
      await db.customStatement('DELETE FROM ledger_entries WHERE reverses_id IS NOT NULL');
      for (final t in ['ledger_entries', 'installments', 'plan_versions', 'projects', 'app_settings']) {
        await db.customStatement('DELETE FROM $t');
      }
    });
    await ref.read(lockServiceProvider).clearPin();
    await ref.read(reminderServiceProvider).cancelAll();
    await ref.read(prefsProvider.notifier).update((p) => p.copyWith(lockEnabled: false, biometric: false));
    if (!mounted) return;
    ref.read(lockedProvider.notifier).unlock();
    context.go('/profile/backup');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bio = ref.watch(prefsProvider).biometric;
    final waitText = _wait == null ? null : 'Réessayez dans ${_wait!.inSeconds + 1} s';
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, cons) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: Space.xl),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: cons.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: Space.lg),
                      const AppLogo(variant: LogoVariant.picto, height: 72),
                      const SizedBox(height: Space.md),
                      Semantics(header: true, child: Text('Saisissez votre code', style: context.text.headlineSmall)),
                      const SizedBox(height: Space.md),
                      Semantics(
                        label: '${_pin.length} chiffre(s) saisi(s)',
                        child: ExcludeSemantics(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (var i = 0; i < (_pin.length > 4 ? _pin.length : 4); i++)
                                Container(
                                  margin: const EdgeInsets.all(6),
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: i < _pin.length ? c.primary : Colors.transparent,
                                    border: Border.all(color: c.fieldOutline, width: 2),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 44,
                        child: Center(
                          child: Text(
                            waitText ?? _error ?? '',
                            textAlign: TextAlign.center,
                            style: context.text.bodyMedium?.copyWith(color: c.error, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      for (final row in const [
                        ['1', '2', '3'],
                        ['4', '5', '6'],
                        ['7', '8', '9'],
                        ['bio', '0', '⌫'],
                      ])
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (final k in row)
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: k == 'bio'
                                    ? SizedBox(
                                        width: 72,
                                        height: 72,
                                        child: bio
                                            ? IconButton(
                                                tooltip: 'Biométrie',
                                                onPressed: _bio,
                                                icon: Icon(Icons.fingerprint_rounded, size: 34, color: c.primary),
                                              )
                                            : null,
                                      )
                                    : SizedBox(
                                        width: 72,
                                        height: 72,
                                        child: Semantics(
                                          button: true,
                                          label: k == '⌫' ? 'Effacer' : k,
                                          excludeSemantics: true,
                                          child: Material(
                                            color: c.surfaceTint,
                                            shape: const CircleBorder(),
                                            child: InkWell(
                                              customBorder: const CircleBorder(),
                                              onTap: () => _key(k),
                                              child: Center(
                                                child: k == '⌫'
                                                    ? Icon(Icons.backspace_outlined, color: c.textPrimary)
                                                    : Text(k, style: context.text.headlineSmall),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                              ),
                          ],
                        ),
                      const SizedBox(height: Space.md),
                      AppButton(
                        label: 'Déverrouiller',
                        icon: Icons.lock_open_rounded,
                        onPressed: _pin.length >= 4 && _wait == null ? _submit : null,
                        loading: _busy,
                      ),
                      TextButton(onPressed: _forgot, child: const Text('Code oublié ?')),
                      const SizedBox(height: Space.md),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
