import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/prefs/app_prefs.dart';
import '../../../design_system/design_system.dart';

/// Célébration sobre d'une étape réelle (25/50/75/100 %), une seule fois, bouton Fermer immédiat.
Future<void> showMilestoneCelebration(BuildContext context, WidgetRef ref, int threshold, String projectName) {
  final motion = MotionPolicy.of(context, ref.read(prefsProvider));
  return showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (motion.celebrate) const Positioned.fill(child: IgnorePointer(child: _Confetti())),
          Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Illustration('trophy', size: 110),
                const SizedBox(height: Space.sm),
                Semantics(
                  liveRegion: true,
                  header: true,
                  child: Text(
                    threshold == 100 ? 'Objectif atteint !' : 'Étape franchie : $threshold %',
                    style: ctx.text.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: Space.xs),
                Text(
                  threshold == 100
                      ? 'Bravo, « $projectName » est réalisé selon votre épargne déclarée.'
                      : 'Vous avancez à votre rythme sur « $projectName ».',
                  textAlign: TextAlign.center,
                  style: ctx.text.bodyMedium,
                ),
                const SizedBox(height: Space.lg),
                AppButton(label: 'Fermer', onPressed: () => Navigator.of(ctx).pop()),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Confetti extends StatefulWidget {
  const _Confetti();
  @override
  State<_Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<_Confetti> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Motion.celebration)..forward();
  final _rnd = math.Random(7);
  late final List<(double, double, double, Color)> _p = [
    for (var i = 0; i < 36; i++)
      (
        _rnd.nextDouble(),
        0.4 + _rnd.nextDouble() * 0.6,
        _rnd.nextDouble() * math.pi,
        const [Color(0xFF91D600), Color(0xFF00BFC8), Color(0xFF0059C7), Color(0xFFF5B82E)][i % 4],
      ),
  ];

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, _) => CustomPaint(painter: _ConfettiPainter(_c.value, _p)),
  );
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t, this.p);
  final double t;
  final List<(double, double, double, Color)> p;
  @override
  void paint(Canvas canvas, Size size) {
    if (t >= 1) return;
    final fade = (1 - t).clamp(0.0, 1.0);
    for (final (x, speed, rot, color) in p) {
      final paint = Paint()..color = color.withValues(alpha: fade);
      final dy = -20 + t * speed * size.height * 1.1;
      canvas.save();
      canvas.translate(x * size.width, dy);
      canvas.rotate(rot + t * 6);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-4, -2, 8, 4), const Radius.circular(1)), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter o) => o.t != t;
}
