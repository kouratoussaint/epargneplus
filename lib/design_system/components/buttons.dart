import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

enum ButtonKind { primary, lime, secondary, subtle, danger }

/// Bouton d'action : anti double appui (désactivé pendant l'exécution),
/// état de chargement, échelle 0,98 au toucher (désactivée si animations réduites).
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.kind = ButtonKind.primary,
    this.expand = true,
    this.loading = false,
    this.semanticsHint,
  });

  final String label;
  final FutureOr<void> Function()? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final ButtonKind kind;
  final bool expand;
  final bool loading;
  final String? semanticsHint;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _busy = false;
  bool _pressed = false;

  bool get _disabled => widget.onPressed == null || widget.loading || _busy;

  Future<void> _tap() async {
    if (_disabled) return;
    setState(() => _busy = true);
    try {
      await widget.onPressed!();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final dark = context.isDark;
    Color fg;
    Gradient? gradient;
    Color? bg;
    BoxBorder? border;
    switch (widget.kind) {
      case ButtonKind.primary:
        fg = dark ? c.brandNavy : Colors.white;
        if (dark) {
          bg = c.primary;
        } else {
          gradient = AppColors.ctaGradient;
        }
      case ButtonKind.lime:
        fg = c.brandNavy; // texte bleu nuit sur citron (jamais de blanc sur vert clair)
        gradient = const LinearGradient(colors: [Color(0xFFA6E22E), Color(0xFF91D600)]);
      case ButtonKind.secondary:
        fg = c.primary;
        bg = Colors.transparent;
        border = Border.all(color: c.primary, width: 1.5);
      case ButtonKind.subtle:
        fg = c.primary;
        bg = c.surfaceTint;
      case ButtonKind.danger:
        fg = dark ? c.brandNavy : Colors.white;
        bg = c.error;
    }
    if (_disabled && !widget.loading && !_busy) {
      fg = c.textSecondary;
      gradient = null;
      bg = c.progressTrack;
      border = null;
    }
    // Le verrou interne empêche le double appui ; l'indicateur n'apparaît que pendant
    // l'enregistrement effectif (loading), pas pendant une boîte de confirmation.
    final showSpinner = widget.loading;
    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (showSpinner)
          SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.4, color: fg))
        else if (widget.icon != null)
          Icon(widget.icon, color: fg, size: 22),
        if (showSpinner || widget.icon != null) const SizedBox(width: Space.xs),
        Flexible(
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            style: context.text.labelLarge?.copyWith(color: fg, fontSize: 16),
          ),
        ),
        if (widget.trailingIcon != null && !showSpinner) ...[
          const SizedBox(width: Space.xs),
          Icon(widget.trailingIcon, color: fg, size: 22),
        ],
      ],
    );
    return Semantics(
      button: true,
      enabled: !_disabled,
      label: widget.label,
      hint: widget.semanticsHint,
      excludeSemantics: true,
      onTap: _disabled ? null : _tap,
      child: AnimatedScale(
        scale: _pressed && !reduced ? 0.98 : 1,
        duration: Motion.press,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _disabled ? null : _tap,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            borderRadius: BorderRadius.circular(Radii.button),
            child: Ink(
              decoration: BoxDecoration(
                color: bg,
                gradient: gradient,
                border: border,
                borderRadius: BorderRadius.circular(Radii.button),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52, minWidth: 64),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.sm),
                  child: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
