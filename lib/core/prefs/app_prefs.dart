import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Préférences non sensibles (shared_preferences). Le PIN et les clés
/// sont exclusivement dans le stockage sécurisé (voir LockService).
@immutable
class AppPrefs {
  const AppPrefs({
    this.onboardingDone = false,
    this.setupDone = false,
    this.firstName,
    this.currency = 'XOF',
    this.themeMode = ThemeMode.system,
    this.animations = true,
    this.transitions = true,
    this.soundEffects = false,
    this.startupSound = false,
    this.celebrations = true,
    this.celebrationSounds = false,
    this.haptics = true,
    this.performanceMode = false,
    this.hideAmounts = false,
    this.notificationAmounts = false,
    this.draftsEnabled = true,
    this.lockEnabled = false,
    this.biometric = false,
    this.lockTimeoutSec = 60,
    this.secureScreen = true,
    this.reminderHour = 9,
    this.reminderMinute = 0,
    this.remindersDefault = false,
    this.autoUpdateCheck = true,
  });

  final bool onboardingDone;
  final bool setupDone;
  final String? firstName;
  final String currency;
  final ThemeMode themeMode;
  final bool animations;
  final bool transitions;
  final bool soundEffects;
  final bool startupSound;
  final bool celebrations;
  final bool celebrationSounds;
  final bool haptics;
  final bool performanceMode;
  final bool hideAmounts;
  final bool notificationAmounts;
  final bool draftsEnabled;
  final bool lockEnabled;
  final bool biometric;
  final int lockTimeoutSec;
  final bool secureScreen;
  final int reminderHour;
  final int reminderMinute;

  /// Rappel proposé par défaut à la création d'un projet (opt-in à la configuration).
  final bool remindersDefault;

  /// Variante APK direct : vérifier les mises à jour à chaque ouverture (choix du porteur).
  final bool autoUpdateCheck;

  AppPrefs copyWith({
    bool? onboardingDone,
    bool? setupDone,
    String? firstName,
    bool clearFirstName = false,
    String? currency,
    ThemeMode? themeMode,
    bool? animations,
    bool? transitions,
    bool? soundEffects,
    bool? startupSound,
    bool? celebrations,
    bool? celebrationSounds,
    bool? haptics,
    bool? performanceMode,
    bool? hideAmounts,
    bool? notificationAmounts,
    bool? draftsEnabled,
    bool? lockEnabled,
    bool? biometric,
    int? lockTimeoutSec,
    bool? secureScreen,
    int? reminderHour,
    int? reminderMinute,
    bool? remindersDefault,
    bool? autoUpdateCheck,
  }) => AppPrefs(
    onboardingDone: onboardingDone ?? this.onboardingDone,
    setupDone: setupDone ?? this.setupDone,
    firstName: clearFirstName ? null : (firstName ?? this.firstName),
    currency: currency ?? this.currency,
    themeMode: themeMode ?? this.themeMode,
    animations: animations ?? this.animations,
    transitions: transitions ?? this.transitions,
    soundEffects: soundEffects ?? this.soundEffects,
    startupSound: startupSound ?? this.startupSound,
    celebrations: celebrations ?? this.celebrations,
    celebrationSounds: celebrationSounds ?? this.celebrationSounds,
    haptics: haptics ?? this.haptics,
    performanceMode: performanceMode ?? this.performanceMode,
    hideAmounts: hideAmounts ?? this.hideAmounts,
    notificationAmounts: notificationAmounts ?? this.notificationAmounts,
    draftsEnabled: draftsEnabled ?? this.draftsEnabled,
    lockEnabled: lockEnabled ?? this.lockEnabled,
    biometric: biometric ?? this.biometric,
    lockTimeoutSec: lockTimeoutSec ?? this.lockTimeoutSec,
    secureScreen: secureScreen ?? this.secureScreen,
    reminderHour: reminderHour ?? this.reminderHour,
    reminderMinute: reminderMinute ?? this.reminderMinute,
    remindersDefault: remindersDefault ?? this.remindersDefault,
    autoUpdateCheck: autoUpdateCheck ?? this.autoUpdateCheck,
  );

  static AppPrefs read(SharedPreferences p) => AppPrefs(
    onboardingDone: p.getBool('onboardingDone') ?? false,
    setupDone: p.getBool('setupDone') ?? false,
    firstName: p.getString('firstName'),
    currency: p.getString('currency') ?? 'XOF',
    themeMode: ThemeMode.values.firstWhere((m) => m.name == p.getString('themeMode'), orElse: () => ThemeMode.system),
    animations: p.getBool('animations') ?? true,
    transitions: p.getBool('transitions') ?? true,
    soundEffects: p.getBool('soundEffects') ?? false,
    startupSound: p.getBool('startupSound') ?? false,
    celebrations: p.getBool('celebrations') ?? true,
    celebrationSounds: p.getBool('celebrationSounds') ?? false,
    haptics: p.getBool('haptics') ?? true,
    performanceMode: p.getBool('performanceMode') ?? false,
    hideAmounts: p.getBool('hideAmounts') ?? false,
    notificationAmounts: p.getBool('notificationAmounts') ?? false,
    draftsEnabled: p.getBool('draftsEnabled') ?? true,
    lockEnabled: p.getBool('lockEnabled') ?? false,
    biometric: p.getBool('biometric') ?? false,
    lockTimeoutSec: p.getInt('lockTimeoutSec') ?? 60,
    secureScreen: p.getBool('secureScreen') ?? true,
    reminderHour: p.getInt('reminderHour') ?? 9,
    reminderMinute: p.getInt('reminderMinute') ?? 0,
    remindersDefault: p.getBool('remindersDefault') ?? false,
    autoUpdateCheck: p.getBool('autoUpdateCheck') ?? true,
  );

  Future<void> write(SharedPreferences p) async {
    await p.setBool('onboardingDone', onboardingDone);
    await p.setBool('setupDone', setupDone);
    if (firstName == null) {
      await p.remove('firstName');
    } else {
      await p.setString('firstName', firstName!);
    }
    await p.setString('currency', currency);
    await p.setString('themeMode', themeMode.name);
    await p.setBool('animations', animations);
    await p.setBool('transitions', transitions);
    await p.setBool('soundEffects', soundEffects);
    await p.setBool('startupSound', startupSound);
    await p.setBool('celebrations', celebrations);
    await p.setBool('celebrationSounds', celebrationSounds);
    await p.setBool('haptics', haptics);
    await p.setBool('performanceMode', performanceMode);
    await p.setBool('hideAmounts', hideAmounts);
    await p.setBool('notificationAmounts', notificationAmounts);
    await p.setBool('draftsEnabled', draftsEnabled);
    await p.setBool('lockEnabled', lockEnabled);
    await p.setBool('biometric', biometric);
    await p.setInt('lockTimeoutSec', lockTimeoutSec);
    await p.setBool('secureScreen', secureScreen);
    await p.setInt('reminderHour', reminderHour);
    await p.setInt('reminderMinute', reminderMinute);
    await p.setBool('remindersDefault', remindersDefault);
    await p.setBool('autoUpdateCheck', autoUpdateCheck);
  }
}

final sharedPrefsProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError('initialisé au démarrage'));

class PrefsController extends Notifier<AppPrefs> {
  @override
  AppPrefs build() => AppPrefs.read(ref.watch(sharedPrefsProvider));

  /// Applique immédiatement puis persiste.
  Future<void> update(AppPrefs Function(AppPrefs p) change) async {
    state = change(state);
    await state.write(ref.read(sharedPrefsProvider));
  }
}

final prefsProvider = NotifierProvider<PrefsController, AppPrefs>(PrefsController.new);

/// Mouvement effectif : la réduction système prime sur le réglage utilisateur.
class MotionPolicy {
  const MotionPolicy({required this.animate, required this.transitions, required this.celebrate, required this.hero});
  final bool animate;
  final bool transitions;
  final bool celebrate;
  final bool hero;

  static MotionPolicy resolve(AppPrefs p, {required bool systemReduced}) {
    final reduced = systemReduced || p.performanceMode;
    return MotionPolicy(
      animate: !reduced && p.animations,
      transitions: !systemReduced && p.transitions,
      celebrate: !reduced && p.celebrations,
      hero: !reduced && p.animations,
    );
  }

  static MotionPolicy of(BuildContext context, AppPrefs p) =>
      resolve(p, systemReduced: MediaQuery.maybeDisableAnimationsOf(context) ?? false);

  Duration d(Duration value) => animate ? value : Duration.zero;
}
