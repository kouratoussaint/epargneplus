import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/prefs/app_prefs.dart';
import '../../../design_system/design_system.dart';

class _Page {
  const _Page(this.title, this.body, this.illustration);
  final String title;
  final String body;
  final String illustration;
}

const _pages = [
  _Page(
    'Planifiez vos projets',
    'Définissez vos objectifs, leur montant et la date à laquelle vous voulez les atteindre.',
    'onb_plan',
  ),
  _Page(
    'Épargnez à votre rythme',
    'Choisissez votre capacité d’épargne et laissez l’application calculer le montant ou le temps nécessaire.',
    'onb_save',
  ),
  _Page(
    'Suivez votre progression',
    'Visualisez vos versements déclarés, recevez des rappels si vous le souhaitez et avancez sereinement.',
    'onb_track',
  ),
];

/// Onboarding facultatif en 3 pages : Passer, Retour, Suivant, Commencer. Revoir depuis l'aide.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.replay = false});
  final bool replay;
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pc = PageController();
  int _i = 0;

  Future<void> _finish() async {
    if (widget.replay) {
      if (context.canPop()) context.pop();
      return;
    }
    await ref.read(prefsProvider.notifier).update((p) => p.copyWith(onboardingDone: true));
    if (!mounted) return;
    context.go(ref.read(prefsProvider).setupDone ? '/home' : '/setup');
  }

  void _go(int i) {
    final motion = MotionPolicy.of(context, ref.read(prefsProvider));
    if (motion.transitions) {
      _pc.animateToPage(i, duration: Motion.page, curve: Motion.move);
    } else {
      _pc.jumpToPage(i);
    }
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final last = _i == _pages.length - 1;
    return PopScope<Object?>(
      // Retour système sur une page > 0 : page précédente (jamais de sortie surprise).
      canPop: _i == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _i > 0) _go(_i - 1);
      },
      child: Scaffold(
        backgroundColor: context.isDark ? null : Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: Space.md),
              const AppLogo(variant: LogoVariant.lockup, height: 92, onWhite: true),
              Expanded(
                child: PageView.builder(
                  controller: _pc,
                  itemCount: _pages.length,
                  onPageChanged: (i) => setState(() => _i = i),
                  itemBuilder: (context, i) {
                    final p = _pages[i];
                    return LayoutBuilder(
                      builder: (context, cons) {
                        final ill = (cons.maxHeight * 0.48).clamp(120.0, 300.0);
                        return SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: Space.xl),
                          child: Column(
                            children: [
                              const SizedBox(height: Space.md),
                              Illustration(p.illustration, size: ill),
                              const SizedBox(height: Space.lg),
                              Semantics(
                                header: true,
                                child: Text(p.title, textAlign: TextAlign.center, style: context.text.displaySmall),
                              ),
                              Container(
                                margin: const EdgeInsets.only(top: 8, bottom: 12),
                                width: 90,
                                height: 5,
                                decoration: BoxDecoration(color: c.accentLime, borderRadius: BorderRadius.circular(4)),
                              ),
                              Text(
                                p.body,
                                textAlign: TextAlign.center,
                                style: context.text.bodyLarge?.copyWith(color: c.textSecondary),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              Semantics(
                label: 'Page ${_i + 1} sur ${_pages.length}',
                child: ExcludeSemantics(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var k = 0; k < _pages.length; k++)
                        AnimatedContainer(
                          duration: Motion.tab,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: k == _i ? 22 : 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: k == _i ? c.primary : c.outline,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, Space.md),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextButton(
                        onPressed: _i == 0 ? _finish : () => _go(_i - 1),
                        child: Text(_i == 0 ? 'Passer' : 'Retour'),
                      ),
                    ),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      flex: 3,
                      child: AppButton(
                        label: last ? 'Commencer' : 'Suivant',
                        trailingIcon: last ? Icons.arrow_forward_rounded : Icons.chevron_right_rounded,
                        onPressed: last ? _finish : () => _go(_i + 1),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
