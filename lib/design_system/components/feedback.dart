import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/engine/engine.dart';
import '../tokens.dart';
import '../theme.dart';

/// Illustration vectorielle décorative (exclue de la lecture d'écran).
class Illustration extends StatelessWidget {
  const Illustration(this.name, {super.key, this.size = 96});
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SvgPicture.asset('assets/illustrations/$name.svg', width: size, height: size),
  );
}

/// Barre de progression : fond neutre, remplissage citron liseré, valeur textuelle obligatoire.
class SavingsProgressBar extends StatelessWidget {
  const SavingsProgressBar({
    super.key,
    required this.bp,
    this.height = 10,
    this.animate = true,
    this.label = 'Progression',
  });

  /// Points de base (0..10000).
  final int bp;
  final double height;
  final bool animate;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final target = (bp.clamp(0, 10000)) / 10000.0;
    return Semantics(
      label: label,
      value: MoneyFormat.percentBp(bp, decimals: 0),
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: target),
          duration: animate && !reduced ? Motion.progress : Duration.zero,
          curve: Motion.enter,
          builder: (context, v, _) => Container(
            height: height,
            decoration: BoxDecoration(color: c.progressTrack, borderRadius: BorderRadius.circular(height)),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: v,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF7CC400), Color(0xFF91D600)]),
                    borderRadius: BorderRadius.circular(height),
                    border: v > 0 ? Border.all(color: c.progressEdge, width: 1) : null,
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

/// Montant animé une seule fois quand la valeur change (jamais à chaque rebuild).
/// La valeur exacte est annoncée par TalkBack, l'interpolation ne l'est pas.
class AmountText extends StatelessWidget {
  const AmountText(
    this.minor,
    this.currency, {
    super.key,
    this.style,
    this.hidden = false,
    this.animate = true,
    this.signed = false,
    this.textAlign,
  });

  final int minor;
  final Currency currency;
  final TextStyle? style;
  final bool hidden;
  final bool animate;
  final bool signed;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final exact = MoneyFormat.format(minor, currency, signed: signed);
    if (hidden) {
      return Semantics(
        label: 'Montant masqué',
        child: ExcludeSemantics(
          child: Text('••••••${MoneyFormat.nbsp}${currency.symbol}', style: style, textAlign: textAlign),
        ),
      );
    }
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Semantics(
      label: exact,
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: minor.toDouble()),
          duration: animate && !reduced ? Motion.amount : Duration.zero,
          curve: Motion.enter,
          builder: (context, v, _) {
            final shown = (v - minor).abs() < 1 ? exact : MoneyFormat.format(v.round(), currency, signed: signed);
            // Montant insécable : réduit si nécessaire, jamais coupé ni tronqué.
            return FittedBox(
              fit: BoxFit.scaleDown,
              alignment: textAlign == TextAlign.end ? Alignment.centerRight : Alignment.centerLeft,
              child: Text(shown, style: style, textAlign: textAlign, maxLines: 1, softWrap: false),
            );
          },
        ),
      ),
    );
  }
}

enum ChipTone { info, success, warning, neutral, danger }

/// Puce de statut : icône + texte (jamais la couleur seule).
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.icon, this.tone = ChipTone.info});
  final String label;
  final IconData icon;
  final ChipTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = switch (tone) {
      ChipTone.info => (c.surfaceTint, c.primary),
      ChipTone.success => (c.limeContainer, c.successText),
      ChipTone.warning => (context.isDark ? const Color(0xFF3D2F14) : const Color(0xFFFFF1DB), c.warning),
      ChipTone.neutral => (c.progressTrack, c.textSecondary),
      ChipTone.danger => (context.isDark ? const Color(0xFF3D1E1E) : const Color(0xFFFDECEA), c.error),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(Radii.chip)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Pastille de pourcentage (ex. « 30 % »).
class PercentPill extends StatelessWidget {
  const PercentPill({super.key, required this.bp});
  final int bp;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: c.limeContainer, borderRadius: BorderRadius.circular(8)),
      child: Text(
        MoneyFormat.percentBp(bp, decimals: 0),
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: c.successText),
      ),
    );
  }
}

/// État vide : illustration légère, message explicite, action utile, sans culpabilisation.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.illustration = 'empty_projects',
    this.action,
  });
  final String title;
  final String message;
  final String illustration;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.xl, horizontal: Space.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Illustration(illustration, size: 120),
          const SizedBox(height: Space.md),
          Semantics(
            header: true,
            child: Text(title, style: context.text.titleLarge, textAlign: TextAlign.center),
          ),
          const SizedBox(height: Space.xs),
          Text(message, style: context.text.bodyMedium, textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: Space.lg), action!],
        ],
      ),
    );
  }
}

/// Message d'erreur ou d'information en ligne.
class InlineMessage extends StatelessWidget {
  const InlineMessage({super.key, required this.text, this.tone = ChipTone.info, this.icon});
  final String text;
  final ChipTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg, ic) = switch (tone) {
      ChipTone.info => (c.surfaceTint, c.textPrimary, Icons.info_outline_rounded),
      ChipTone.success => (c.limeContainer, c.successText, Icons.check_circle_outline_rounded),
      ChipTone.warning => (
        context.isDark ? const Color(0xFF3D2F14) : const Color(0xFFFFF5E6),
        c.warning,
        Icons.lightbulb_outline_rounded,
      ),
      ChipTone.neutral => (c.progressTrack, c.textSecondary, Icons.info_outline_rounded),
      ChipTone.danger => (
        context.isDark ? const Color(0xFF3D1E1E) : const Color(0xFFFDECEA),
        c.error,
        Icons.error_outline_rounded,
      ),
    };
    return Semantics(
      liveRegion: tone == ChipTone.danger,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(Space.sm),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(Radii.field)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon ?? ic, color: tone == ChipTone.info ? c.primary : fg, size: 20),
            const SizedBox(width: Space.xs),
            Expanded(
              child: Text(
                text,
                style: context.text.bodyMedium?.copyWith(color: fg, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Carte de section standard (rayon 20, padding 16).
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Space.md),
    this.color,
    this.onTap,
  });
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: color ?? c.surface,
      borderRadius: BorderRadius.circular(Radii.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.card),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Radii.card),
            border: Border.all(color: c.outline.withValues(alpha: 0.6)),
          ),
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

/// Titre de section avec action facultative (« Voir tout »).
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.lg, bottom: Space.sm),
    child: Row(
      children: [
        Expanded(
          child: Semantics(header: true, child: Text(title, style: context.text.titleLarge)),
        ),
        if (action != null)
          TextButton(
            onPressed: onAction,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [Text(action!), const Icon(Icons.chevron_right_rounded)],
            ),
          ),
      ],
    ),
  );
}

/// Bandeau descriptif bleu (hauteur maximale ~160 dp), texte sur la partie sombre.
class HeroBanner extends StatelessWidget {
  const HeroBanner({super.key, required this.title, required this.subtitle, this.overline, this.illustration});
  final String title;
  final String subtitle;
  final String? overline;
  final String? illustration;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 120),
      decoration: BoxDecoration(gradient: AppColors.bannerGradient, borderRadius: BorderRadius.circular(Radii.card)),
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.xs, Space.md),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (overline != null)
                  Text(
                    overline!.toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFFB5EE3A),
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      letterSpacing: 1.2,
                    ),
                  ),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: context.text.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: Space.xxs),
                Text(subtitle, style: context.text.bodyMedium?.copyWith(color: const Color(0xFFE3EEFF))),
              ],
            ),
          ),
          if (illustration != null) Illustration(illustration!, size: 96),
        ],
      ),
    );
  }
}

/// Petite tuile de statistique.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, this.icon, this.valueColor, this.tint});
  final String label;
  final String value;
  final IconData? icon;
  final Color? valueColor;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(Space.sm),
      decoration: BoxDecoration(color: tint ?? c.surfaceTint, borderRadius: BorderRadius.circular(16)),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[Icon(icon, size: 18, color: c.primary), const SizedBox(width: 6)],
                Expanded(child: Text(label, style: context.text.labelMedium)),
              ],
            ),
            const SizedBox(height: 4),
            if (value.contains(MoneyFormat.nbsp) || value.contains(MoneyFormat.groupSep))
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  maxLines: 1,
                  softWrap: false,
                  style: amountStyle(context, size: 17, weight: FontWeight.w800, color: valueColor),
                ),
              )
            else
              Text(
                value,
                style: amountStyle(context, size: 17, weight: FontWeight.w800, color: valueColor),
              ),
          ],
        ),
      ),
    );
  }
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirm = 'Confirmer',
  String cancel = 'Annuler',
  bool destructive = false,
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(cancel)),
        FilledButton(
          style: destructive ? FilledButton.styleFrom(backgroundColor: ctx.colors.error) : null,
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(confirm),
        ),
      ],
    ),
  );
  return r ?? false;
}

void showAppSnack(BuildContext context, String message, {ChipTone tone = ChipTone.info, String? detail}) {
  final m = ScaffoldMessenger.maybeOf(context);
  if (m == null) return;
  m.hideCurrentSnackBar();
  m.showSnackBar(
    SnackBar(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message),
          if (detail != null) Text(detail, style: const TextStyle(fontWeight: FontWeight.w400, fontSize: 13)),
        ],
      ),
      duration: const Duration(seconds: 3),
    ),
  );
}

/// Grille de tuiles à hauteur intrinsèque : le nombre de colonnes s'adapte
/// à la largeur et à la taille du texte (jamais de débordement).
class TileGrid extends StatelessWidget {
  const TileGrid({
    super.key,
    required this.children,
    this.maxColumns = 2,
    this.minTileWidth = 150,
    this.gap = Space.xs,
  });
  final List<Widget> children;
  final int maxColumns;
  final double minTileWidth;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    return LayoutBuilder(
      builder: (context, cons) {
        final minW = minTileWidth * (scale > 1 ? scale : 1);
        var cols = ((cons.maxWidth + gap) / (minW + gap)).floor().clamp(1, maxColumns);
        if (children.length < cols) cols = children.length.clamp(1, maxColumns);
        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += cols) {
          final cells = <Widget>[];
          for (var k = 0; k < cols; k++) {
            if (k > 0) cells.add(SizedBox(width: gap));
            cells.add(Expanded(child: i + k < children.length ? children[i + k] : const SizedBox()));
          }
          rows.add(
            Padding(
              padding: EdgeInsets.only(bottom: i + cols < children.length ? gap : 0),
              child: IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: cells),
              ),
            ),
          );
        }
        return Column(mainAxisSize: MainAxisSize.min, children: rows);
      },
    );
  }
}
