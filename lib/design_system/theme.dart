import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

const _font = 'PlusJakartaSans';

class _NoTransitionsBuilder extends PageTransitionsBuilder {
  const _NoTransitionsBuilder();
  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}

TextTheme _textTheme(AppColors c) {
  TextStyle s(double size, double height, FontWeight w, Color color) =>
      TextStyle(fontFamily: _font, fontSize: size, height: height / size, fontWeight: w, color: color);
  return TextTheme(
    displaySmall: s(28, 36, FontWeight.w800, c.textPrimary),
    headlineMedium: s(26, 34, FontWeight.w800, c.textPrimary),
    headlineSmall: s(24, 32, FontWeight.w700, c.textPrimary),
    titleLarge: s(18, 26, FontWeight.w700, c.textPrimary),
    titleMedium: s(16, 24, FontWeight.w600, c.textPrimary),
    titleSmall: s(14, 20, FontWeight.w600, c.textPrimary),
    bodyLarge: s(16, 24, FontWeight.w400, c.textPrimary),
    bodyMedium: s(14, 22, FontWeight.w400, c.textSecondary),
    bodySmall: s(12, 18, FontWeight.w400, c.textSecondary),
    labelLarge: s(15, 20, FontWeight.w700, c.textPrimary),
    labelMedium: s(13, 18, FontWeight.w500, c.textSecondary),
    labelSmall: s(12, 16, FontWeight.w500, c.textSecondary),
  );
}

/// Style des montants : chiffres tabulaires alignés, jamais tronqués.
TextStyle amountStyle(BuildContext context, {double size = 30, FontWeight weight = FontWeight.w800, Color? color}) =>
    TextStyle(
      fontFamily: _font,
      fontSize: size,
      height: 1.2,
      fontWeight: weight,
      color: color ?? context.colors.textPrimary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

ThemeData buildTheme(Brightness brightness, {bool transitions = true}) {
  final c = brightness == Brightness.dark ? AppColors.dark : AppColors.light;
  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.primary,
    onPrimary: brightness == Brightness.dark ? c.brandNavy : Colors.white,
    primaryContainer: c.surfaceTint,
    onPrimaryContainer: c.textPrimary,
    secondary: c.accentTurquoise,
    onSecondary: c.brandNavy,
    secondaryContainer: c.turquoiseContainer,
    onSecondaryContainer: c.textPrimary,
    tertiary: c.accentLime,
    onTertiary: c.brandNavy,
    tertiaryContainer: c.limeContainer,
    onTertiaryContainer: c.textPrimary,
    error: c.error,
    onError: brightness == Brightness.dark ? c.brandNavy : Colors.white,
    surface: c.surface,
    onSurface: c.textPrimary,
    onSurfaceVariant: c.textSecondary,
    outline: c.fieldOutline,
    outlineVariant: c.outline,
    surfaceContainerLowest: c.surface,
    surfaceContainerLow: c.surface,
    surfaceContainer: c.background,
    surfaceContainerHigh: c.surfaceTint,
    surfaceContainerHighest: c.surfaceTint,
    inverseSurface: brightness == Brightness.dark ? c.textPrimary : c.brandNavy,
    onInverseSurface: brightness == Brightness.dark ? c.brandNavy : Colors.white,
    shadow: Colors.black,
    scrim: Colors.black,
  );
  final text = _textTheme(c);
  final fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(Radii.field),
    borderSide: BorderSide(color: c.fieldOutline),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: _font,
    textTheme: text,
    scaffoldBackgroundColor: c.background,
    extensions: [c],
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    // Android : transition « fade forwards » native. La transition prédictive de page est écartée :
    // avec des navigateurs imbriqués (onglets conservés), chaque page au sommet de SON navigateur
    // intercepte le geste prédictif, et un seul geste fermait plusieurs écrans (ex. Versement + Projet).
    // Le geste reste traité par le routeur, qui ne ferme que l'écran visible.
    pageTransitionsTheme: transitions
        ? const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
              TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
            },
          )
        : const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: _NoTransitionsBuilder(),
              TargetPlatform.iOS: _NoTransitionsBuilder(),
              TargetPlatform.linux: _NoTransitionsBuilder(),
            },
          ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.background,
      foregroundColor: c.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.headlineSmall,
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.card),
        side: BorderSide(color: c.outline.withValues(alpha: 0.6)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: brightness == Brightness.dark ? c.background : const Color(0xFFF8FAFD),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: fieldBorder,
      enabledBorder: fieldBorder,
      focusedBorder: fieldBorder.copyWith(borderSide: BorderSide(color: c.primary, width: 2)),
      errorBorder: fieldBorder.copyWith(borderSide: BorderSide(color: c.error, width: 1.5)),
      focusedErrorBorder: fieldBorder.copyWith(borderSide: BorderSide(color: c.error, width: 2)),
      labelStyle: text.labelMedium,
      floatingLabelStyle: text.labelMedium?.copyWith(color: c.primary),
      hintStyle: text.bodyMedium?.copyWith(color: c.textSecondary.withValues(alpha: 0.8)),
      errorStyle: text.bodySmall?.copyWith(color: c.error, fontWeight: FontWeight.w600),
      helperStyle: text.bodySmall,
      errorMaxLines: 3,
      helperMaxLines: 3,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.button)),
        textStyle: text.labelLarge,
        backgroundColor: c.primary,
        foregroundColor: scheme.onPrimary,
        disabledBackgroundColor: c.progressTrack,
        disabledForegroundColor: c.textSecondary,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.button)),
        side: BorderSide(color: c.primary, width: 1.5),
        foregroundColor: c.primary,
        textStyle: text.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: c.primary,
        textStyle: text.labelLarge,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.surface,
      selectedColor: c.surfaceTint,
      side: BorderSide(color: c.outline),
      labelStyle: text.labelMedium?.copyWith(color: c.textPrimary),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.chip)),
      showCheckmark: true,
      checkmarkColor: c.primary,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.surface,
      indicatorColor: c.surfaceTint,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: _font,
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          color: states.contains(WidgetState.selected) ? c.primary : c.textSecondary,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(size: 24, color: states.contains(WidgetState.selected) ? c.primary : c.textSecondary),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: text.bodyMedium?.copyWith(color: scheme.onInverseSurface, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.field)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.card)),
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyMedium,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.card))),
    ),
    dividerTheme: DividerThemeData(color: c.outline.withValues(alpha: 0.7), thickness: 1, space: 1),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : c.fieldOutline,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.primary : c.progressTrack,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.primary : c.fieldOutline,
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: c.primary,
      titleTextStyle: text.titleSmall,
      subtitleTextStyle: text.bodySmall,
      minVerticalPadding: 12,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: c.primary,
        selectedForegroundColor: scheme.onPrimary,
        foregroundColor: c.textPrimary,
        side: BorderSide(color: c.fieldOutline),
        minimumSize: const Size(48, 48),
        textStyle: text.labelMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    ),
  );
}
