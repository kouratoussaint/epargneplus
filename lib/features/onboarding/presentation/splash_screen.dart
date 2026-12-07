import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/services.dart';
import '../../../core/feedback/feedback_service.dart';
import '../../../core/prefs/app_prefs.dart';
import '../../../design_system/design_system.dart';

/// Splash : logo officiel intact, initialisation locale, aucun délai forcé.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      setState(() => _visible = true);
      final prefs = ref.read(prefsProvider);
      ref.read(feedbackProvider).emit(FeedbackEvent.startup);
      // Initialisation locale réelle (base ouverte au bootstrap) : on attend la première lecture.
      try {
        // Le fournisseur est observé dans build() : sans écoute active, Riverpod 3 le met en pause.
        await ref.read(projectsProvider.future).timeout(const Duration(seconds: 8));
      } on Object {
        // L'écran d'accueil affichera l'erreur locale.
      }
      if (!mounted) return;
      if (ref.read(lockedProvider)) {
        context.go('/unlock');
      } else if (!prefs.onboardingDone) {
        context.go('/onboarding');
      } else if (!prefs.setupDone) {
        context.go('/setup');
      } else {
        context.go('/home');
        final link = ref.read(launchLinkProvider);
        final id = link.projectId;
        link.projectId = null;
        if (id != null) {
          final s = await ref.read(projectRepositoryProvider).load(id);
          if (s != null && mounted) GoRouter.of(context).push('/projects/$id');
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(projectsProvider);
    final motion = MotionPolicy.of(context, ref.watch(prefsProvider));
    final d = motion.animate ? const Duration(milliseconds: 350) : Duration.zero;
    return Scaffold(
      backgroundColor: context.isDark ? context.colors.background : Colors.white,
      body: SafeArea(
        child: Center(
          child: AnimatedOpacity(
            opacity: _visible ? 1 : 0,
            duration: d,
            curve: Motion.enter,
            child: AnimatedScale(
              scale: _visible ? 1 : 0.97,
              duration: d,
              curve: Motion.enter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LayoutBuilder(
                    builder: (context, c) {
                      final h =
                          (MediaQuery.sizeOf(context).width * 0.62).clamp(160.0, 320.0) / LogoVariant.lockup.aspect;
                      return AppLogo(variant: LogoVariant.lockup, height: h, onWhite: true);
                    },
                  ),
                  const SizedBox(height: Space.xl),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.xl),
                    child: Text(
                      'Votre assistant de planification de projets et d’épargne',
                      textAlign: TextAlign.center,
                      style: context.text.bodyLarge?.copyWith(color: context.colors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
