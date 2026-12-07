import 'package:material_ui/material_ui.dart';

/// Couleurs normatives (03-direction-artistique.md). Aucune autre couleur
/// de marque ne doit être définie ailleurs dans l'application.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.primary,
    required this.brandNavy,
    required this.accentTurquoise,
    required this.accentLime,
    required this.textPrimary,
    required this.textSecondary,
    required this.outline,
    required this.successText,
    required this.warning,
    required this.error,
    required this.surfaceTint,
    required this.limeContainer,
    required this.turquoiseContainer,
    required this.progressTrack,
    required this.fieldOutline,
    required this.progressEdge,
  });

  final Color background;
  final Color surface;
  final Color primary;
  final Color brandNavy;
  final Color accentTurquoise;
  final Color accentLime;
  final Color textPrimary;
  final Color textSecondary;
  final Color outline;
  final Color successText;
  final Color warning;
  final Color error;

  /// Fonds doux dérivés (cartes d'action, puces).
  final Color surfaceTint;
  final Color limeContainer;
  final Color turquoiseContainer;
  final Color progressTrack;

  /// Bordure des champs (>= 3:1 sur la surface, WCAG 1.4.11).
  final Color fieldOutline;

  /// Liseré de la barre de progression citron (contraste composant >= 3:1).
  final Color progressEdge;

  static const light = AppColors(
    background: Color(0xFFF4F7FB),
    surface: Color(0xFFFFFFFF),
    primary: Color(0xFF0059C7),
    brandNavy: Color(0xFF082C60),
    accentTurquoise: Color(0xFF00BFC8),
    accentLime: Color(0xFF91D600),
    textPrimary: Color(0xFF082C60),
    textSecondary: Color(0xFF475569),
    outline: Color(0xFFCBD5E1),
    successText: Color(0xFF286600),
    warning: Color(0xFF925000),
    error: Color(0xFFB42318),
    surfaceTint: Color(0xFFE8F1FD),
    limeContainer: Color(0xFFEFF9DC),
    turquoiseContainer: Color(0xFFE1F7F8),
    progressTrack: Color(0xFFE2E8F0),
    fieldOutline: Color(0xFF718096),
    progressEdge: Color(0xFF4E8A00),
  );

  static const dark = AppColors(
    background: Color(0xFF07172C),
    surface: Color(0xFF10243F),
    primary: Color(0xFF79B5FF),
    brandNavy: Color(0xFF082C60),
    accentTurquoise: Color(0xFF00BFC8),
    accentLime: Color(0xFF91D600),
    textPrimary: Color(0xFFF4F7FB),
    textSecondary: Color(0xFFB8C8DA),
    outline: Color(0xFF40536D),
    successText: Color(0xFFB6F35D),
    warning: Color(0xFFFFD18A),
    error: Color(0xFFFFB4AB),
    surfaceTint: Color(0xFF16345A),
    limeContainer: Color(0xFF1E3A26),
    turquoiseContainer: Color(0xFF0F3A47),
    progressTrack: Color(0xFF2A3F5C),
    fieldOutline: Color(0xFF8DA2BF),
    progressEdge: Color(0xFFB6F35D),
  );

  /// Dégradé du bandeau : #082C60 -> #0059C7 -> #00BFC8 (texte blanc sur la partie sombre).
  static const bannerGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF082C60), Color(0xFF0059C7), Color(0xFF00A6B5)],
    stops: [0.0, 0.62, 1.0],
  );

  static const ctaGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF0048A8), Color(0xFF0059C7)],
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      background: l(background, other.background),
      surface: l(surface, other.surface),
      primary: l(primary, other.primary),
      brandNavy: l(brandNavy, other.brandNavy),
      accentTurquoise: l(accentTurquoise, other.accentTurquoise),
      accentLime: l(accentLime, other.accentLime),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      outline: l(outline, other.outline),
      successText: l(successText, other.successText),
      warning: l(warning, other.warning),
      error: l(error, other.error),
      surfaceTint: l(surfaceTint, other.surfaceTint),
      limeContainer: l(limeContainer, other.limeContainer),
      turquoiseContainer: l(turquoiseContainer, other.turquoiseContainer),
      progressTrack: l(progressTrack, other.progressTrack),
      fieldOutline: l(fieldOutline, other.fieldOutline),
      progressEdge: l(progressEdge, other.progressEdge),
    );
  }
}

/// Échelle d'espacement 4/8/12/16/20/24/32 dp et rayons.
abstract final class Space {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const screenH = 20.0;
}

abstract final class Radii {
  static const card = 20.0;
  static const field = 12.0;
  static const button = 16.0;
  static const chip = 999.0;
}

abstract final class Motion {
  static const tab = Duration(milliseconds: 180);
  static const page = Duration(milliseconds: 250);
  static const sheet = Duration(milliseconds: 220);
  static const amount = Duration(milliseconds: 320);
  static const progress = Duration(milliseconds: 420);
  static const chart = Duration(milliseconds: 350);
  static const press = Duration(milliseconds: 100);
  static const success = Duration(milliseconds: 200);
  static const theme = Duration(milliseconds: 300);
  static const celebration = Duration(milliseconds: 1400);
  static const enter = Curves.easeOutCubic;
  static const move = Curves.easeInOut;
}

extension AppThemeX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>() ?? AppColors.light;
  TextTheme get text => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
