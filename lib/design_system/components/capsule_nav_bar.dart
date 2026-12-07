import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// Destination de la barre capsule.
class CapsuleDestination {
  const CapsuleDestination({required this.label, required this.icon, required this.selectedIcon});
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Barre de navigation « capsule flottante » (proposition A validée).
///
/// - L'onglet actif devient une pastille dégradée marine → bleu qui s'élargit,
///   avec le libellé à côté de l'icône et un point citron quand la place le permet ;
///   sinon (petit écran, grand texte) la pastille garde l'icône au-dessus du libellé.
/// - Libellés toujours visibles, zones tactiles >= 48 dp, aucune animation si
///   [animate] est faux (réduction des animations système ou préférence).
class CapsuleNavBar extends StatelessWidget {
  const CapsuleNavBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.animate = true,
  });

  final List<CapsuleDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool animate;

  /// Mise à l'échelle maximale des libellés (au-delà, la barre deviendrait illisible
  /// sur 320 dp ; le nom complet reste annoncé par TalkBack et l'infobulle).
  static const maxLabelScale = 1.3;

  static const _gap = 4.0;
  static const _pad = 6.0;
  static const _activeFlex = 2.2;
  static const _activeFlexStacked = 1.25;
  static const _duration = Duration(milliseconds: 320);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = context.isDark;
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: maxLabelScale);
    final k = scaler.scale(10) / 10;
    final double barHeight = 64 * math.max(1.0, k * 0.92);
    final side = MediaQuery.sizeOf(context).width < 360 ? 8.0 : 12.0;
    final n = destinations.length;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(side, 4, side, 10),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final inner = constraints.maxWidth - _pad * 2 - 2 - _gap * (n - 1);
            final inline = _fitsInline(context, destinations[selectedIndex].label, inner, scaler, n);
            final weights = [
              for (var i = 0; i < n; i++) i == selectedIndex ? (inline ? _activeFlex : _activeFlexStacked) : 1.0,
            ];
            final sum = weights.fold<double>(0, (a, b) => a + b);
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: scaler),
              child: Container(
                height: barHeight,
                padding: const EdgeInsets.all(_pad),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: dark ? c.outline : c.progressTrack),
                  boxShadow: [
                    BoxShadow(
                      color: dark ? Colors.black.withValues(alpha: 0.45) : c.brandNavy.withValues(alpha: 0.16),
                      blurRadius: 28,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                // Chaque largeur s'anime avec la même durée et la même courbe : leur somme reste constante.
                child: Row(
                  children: [
                    for (var i = 0; i < n; i++) ...[
                      if (i > 0) const SizedBox(width: _gap),
                      AnimatedContainer(
                        duration: animate ? _duration : Duration.zero,
                        curve: Curves.easeOutCubic,
                        width: math.max(0.0, inner * weights[i] / sum),
                        child: _Tab(
                          destination: destinations[i],
                          index: i,
                          count: n,
                          selected: i == selectedIndex,
                          inline: inline,
                          animate: animate,
                          onTap: () => onSelected(i),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Le libellé actif tient-il à côté de l'icône dans la part élargie de la pastille ?
  static bool _fitsInline(BuildContext context, String label, double inner, TextScaler scaler, int n) {
    final tp = TextPainter(
      text: TextSpan(text: label, style: _labelStyle(context, active: true, inline: true)),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final needed = 10 + 22 + 6 + tp.width + 6 + 6 + 10;
    tp.dispose();
    final share = inner * _activeFlex / (_activeFlex + n - 1);
    return needed <= share;
  }
}

TextStyle _labelStyle(BuildContext context, {required bool active, required bool inline}) =>
    (context.text.labelSmall ?? const TextStyle()).copyWith(
      fontSize: active && inline ? 13 : 11,
      height: 1.2,
      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
      letterSpacing: 0,
    );

class _Tab extends StatelessWidget {
  const _Tab({
    required this.destination,
    required this.index,
    required this.count,
    required this.selected,
    required this.inline,
    required this.animate,
    required this.onTap,
  });

  final CapsuleDestination destination;
  final int index;
  final int count;
  final bool selected;
  final bool inline;
  final bool animate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = context.isDark;
    final fg = selected ? Colors.white : c.textSecondary;
    final rowLayout = selected && inline;
    final label = Text(
      destination.label,
      maxLines: 1,
      softWrap: false,
      style: _labelStyle(context, active: selected, inline: inline).copyWith(color: fg),
    );
    final icon = Icon(selected ? destination.selectedIcon : destination.icon, size: 22, color: fg);
    final content = rowLayout
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(width: 6),
              Flexible(child: label),
              const SizedBox(width: 6),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: c.accentLime, shape: BoxShape.circle),
              ),
            ],
          )
        : Column(mainAxisSize: MainAxisSize.min, children: [icon, const SizedBox(height: 2), label]);
    final gradient = dark
        ? const LinearGradient(colors: [Color(0xFF0059C7), Color(0xFF1F74E0)])
        : LinearGradient(colors: [c.brandNavy, c.primary]);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: '${destination.label}, onglet ${index + 1} sur $count',
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: destination.label,
        excludeFromSemantics: true,
        child: AnimatedContainer(
          duration: animate ? const Duration(milliseconds: 200) : Duration.zero,
          decoration: BoxDecoration(gradient: selected ? gradient : null, borderRadius: BorderRadius.circular(999)),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              key: ValueKey('nav-tab-$index'),
              customBorder: const StadiumBorder(),
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: rowLayout ? 10 : 2),
                    child: FittedBox(fit: BoxFit.scaleDown, child: content),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
