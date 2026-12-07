import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

enum LogoVariant {
  /// Logo complet (pictogramme + mot-symbole + slogan) : splash, à propos, onboarding.
  lockup('assets/brand/logo_lockup.png', 900 / 792),

  /// Mot-symbole recadré depuis le master (sans slogan) : en-têtes compacts. À valider.
  wordmark('assets/brand/logo_wordmark.png', 900 / 260),

  /// Pictogramme seul : icône, petits emplacements.
  picto('assets/brand/logo_picto.png', 600 / 692);

  const LogoVariant(this.asset, this.aspect);
  final String asset;
  final double aspect;
}

/// Logo officiel, jamais recoloré ni déformé. En mode sombre, posé sur un cartouche clair.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.variant = LogoVariant.lockup, required this.height, this.onWhite = false});

  final LogoVariant variant;
  final double height;

  /// Vrai si le logo est posé sur une surface blanche (le fond du master est blanc) ;
  /// sinon il est placé sur un cartouche blanc, sans aucune retouche de ses pixels.
  final bool onWhite;

  @override
  Widget build(BuildContext context) {
    final img = Semantics(
      label: 'Épargne+',
      image: true,
      child: Image.asset(
        variant.asset,
        height: height,
        width: height * variant.aspect,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      ),
    );
    if (!context.isDark && onWhite) return img;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: height * 0.18, vertical: height * 0.12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(height * 0.22)),
      child: img,
    );
  }
}

/// Bouton d'icône rond 48 dp avec pastille facultative.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badge = 0,
    this.filled = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final int badge;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final label = badge > 0 ? '$tooltip, $badge non lue${badge > 1 ? 's' : ''}' : tooltip;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: tooltip,
        child: InkResponse(
          onTap: onPressed,
          radius: 28,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: filled ? c.primary : c.surface,
                    shape: BoxShape.circle,
                    border: filled ? null : Border.all(color: c.outline),
                  ),
                  child: Icon(icon, color: filled ? Colors.white : c.textPrimary, size: 22),
                ),
                if (badge > 0)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: c.error,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: c.surface, width: 1.5),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        badge > 9 ? '9+' : '$badge',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: context.isDark ? c.brandNavy : Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// En-tête de marque des écrans racines : logo à gauche, notifications et profil à droite.
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, required this.onNotifications, required this.onProfile, this.unread = 0, this.initial});

  final VoidCallback onNotifications;
  final VoidCallback onProfile;
  final int unread;
  final String? initial;

  @override
  Widget build(BuildContext context) {
    return Container(
      // Bandeau blanc en mode clair : le logo officiel (fond blanc) n'est jamais détouré.
      color: context.isDark ? null : Colors.white,
      margin: const EdgeInsets.only(bottom: Space.xs),
      padding: const EdgeInsets.fromLTRB(Space.md, Space.xs, Space.xs, Space.xs),
      child: Row(
        children: [
          const Flexible(
            child: Align(
              alignment: Alignment.centerLeft,
              child: AppLogo(variant: LogoVariant.wordmark, height: 34, onWhite: true),
            ),
          ),
          const SizedBox(width: Space.xs),
          RoundIconButton(
            icon: Icons.notifications_none_rounded,
            tooltip: 'Notifications',
            badge: unread,
            onPressed: onNotifications,
          ),
          const SizedBox(width: Space.xxs),
          _AvatarButton(initial: initial, onPressed: onProfile),
        ],
      ),
    );
  }
}

class _AvatarButton extends StatelessWidget {
  const _AvatarButton({required this.initial, required this.onPressed});
  final String? initial;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: 'Profil',
      excludeSemantics: true,
      child: InkResponse(
        onTap: onPressed,
        radius: 28,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: initial == null || initial!.isEmpty
                  ? Icon(Icons.person_outline_rounded, color: context.isDark ? c.brandNavy : Colors.white)
                  : Text(
                      initial!.characters.first.toUpperCase(),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: context.isDark ? c.brandNavy : Colors.white,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Barre des sous-écrans : flèche retour distincte (retour contextuel simple) et titre.
class SubPageBar extends StatelessWidget implements PreferredSizeWidget {
  const SubPageBar({super.key, required this.title, this.onBack, this.actions = const [], this.trailing});

  final String title;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final Widget? trailing;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: 64,
        child: Row(
          children: [
            const SizedBox(width: Space.xs),
            Semantics(
              button: true,
              label: 'Retour',
              excludeSemantics: true,
              child: InkResponse(
                onTap: onBack ?? () => Navigator.of(context).maybePop(),
                radius: 28,
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Center(
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(color: c.surfaceTint, borderRadius: BorderRadius.circular(12)),
                      child: Icon(Icons.arrow_back_rounded, color: c.textPrimary),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title, style: context.text.headlineSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ),
            ?trailing,
            ...actions,
            const SizedBox(width: Space.xs),
          ],
        ),
      ),
    );
  }
}
