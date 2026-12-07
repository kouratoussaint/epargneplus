import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/prefs/app_prefs.dart';
import '../design_system/design_system.dart';
import 'providers.dart';
import 'router.dart';
import 'services.dart';

class EpargneApp extends ConsumerStatefulWidget {
  const EpargneApp({super.key});
  @override
  ConsumerState<EpargneApp> createState() => _EpargneAppState();
}

class _EpargneAppState extends ConsumerState<EpargneApp> with WidgetsBindingObserver {
  StreamSubscription<String?>? _taps;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _taps = ref.read(reminderServiceProvider).taps.listen(_openFromNotification);
  }

  @override
  void dispose() {
    _taps?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Lien profond d'un rappel : projet existant, sinon message neutre.
  Future<void> _openFromNotification(String? projectId) async {
    if (projectId == null) return;
    final router = ref.read(routerProvider);
    final s = await ref.read(projectRepositoryProvider).load(projectId);
    if (s != null) {
      router.push('/projects/$projectId');
    } else {
      final ctx = ref.read(rootNavigatorKeyProvider).currentContext;
      if (ctx != null && ctx.mounted) showAppSnack(ctx, 'Ce projet n’est plus disponible.');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final prefs = ref.read(prefsProvider);
    final tracker = ref.read(inactivityProvider);
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      tracker.paused();
      ref.read(feedbackProvider).stop();
    } else if (state == AppLifecycleState.resumed) {
      if (prefs.lockEnabled && tracker.resumedShouldLock(Duration(seconds: prefs.lockTimeoutSec))) {
        ref.read(lockedProvider.notifier).lock();
      }
      // Changement de fuseau, de date ou reboot : réconciliation à la reprise.
      ref.read(afterCommitProvider)();
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(prefsProvider);
    final router = ref.watch(routerProvider);
    final systemReduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final transitions = prefs.transitions && !systemReduced;
    return MaterialApp.router(
      title: 'Épargne+',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      themeMode: prefs.themeMode,
      theme: buildTheme(Brightness.light, transitions: transitions),
      darkTheme: buildTheme(Brightness.dark, transitions: transitions),
      themeAnimationDuration: prefs.animations && !systemReduced ? Motion.theme : Duration.zero,
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
