import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import '../clock.dart';
import '../prefs/app_prefs.dart';

/// Événements métier confirmés (jamais déclenchés au rebuild ni à l'ouverture d'un historique).
enum FeedbackEvent {
  startup('startup', 1),
  tap('tap', 0),
  projectSaved('project_saved', 2),
  deposit('deposit', 2),
  withdrawal('withdrawal', 2),
  simulation('simulation', 1),
  milestone('milestone', 3),
  goalReached('goal_reached', 4),
  error('error', 3);

  const FeedbackEvent(this.file, this.priority);
  final String file;
  final int priority;
}

abstract class SoundPlayer {
  Future<void> play(String asset, double volume);
  Future<void> stop();
  Future<void> dispose();
}

class AudioplayersSoundPlayer implements SoundPlayer {
  AudioplayersSoundPlayer() {
    _player.setPlayerMode(PlayerMode.lowLatency);
    _player.setReleaseMode(ReleaseMode.stop);
    _player.setAudioContext(
      AudioContext(
        android: const AudioContextAndroid(
          contentType: AndroidContentType.sonification,
          usageType: AndroidUsageType.assistanceSonification,
          // Pas de prise de focus : n'interrompt jamais la musique de l'utilisateur.
          audioFocus: AndroidAudioFocus.none,
        ),
      ),
    );
  }

  final AudioPlayer _player = AudioPlayer();

  @override
  Future<void> play(String asset, double volume) => _player.play(AssetSource(asset), volume: volume);
  @override
  Future<void> stop() => _player.stop();
  @override
  Future<void> dispose() => _player.dispose();
}

abstract class Haptics {
  Future<void> light();
  Future<void> selection();
  Future<void> confirm();
}

class SystemHaptics implements Haptics {
  const SystemHaptics();
  @override
  Future<void> light() => HapticFeedback.lightImpact();
  @override
  Future<void> selection() => HapticFeedback.selectionClick();
  @override
  Future<void> confirm() => HapticFeedback.mediumImpact();
}

/// Service unique de sons et vibrations : anti-rebond, priorités, aucun chevauchement,
/// échec silencieux si l'audio est indisponible. Sons désactivés par défaut.
class FeedbackService {
  FeedbackService({required this.clock, SoundPlayer? player, Haptics? haptics})
    : _playerFactory = player == null ? AudioplayersSoundPlayer.new : (() => player),
      _haptics = haptics ?? const SystemHaptics();

  final Clock clock;
  final SoundPlayer Function() _playerFactory;
  final Haptics _haptics;
  SoundPlayer? _player;
  AppPrefs _prefs = const AppPrefs();
  int _lastAt = -100000;
  FeedbackEvent? _last;
  final List<FeedbackEvent> played = [];

  void updatePrefs(AppPrefs p) => _prefs = p;

  bool _soundAllowed(FeedbackEvent e) => switch (e) {
    FeedbackEvent.startup => _prefs.startupSound,
    FeedbackEvent.milestone || FeedbackEvent.goalReached => _prefs.celebrationSounds || _prefs.soundEffects,
    _ => _prefs.soundEffects,
  };

  Future<void> _haptic(FeedbackEvent e) async {
    if (!_prefs.haptics) return;
    try {
      switch (e) {
        case FeedbackEvent.tap || FeedbackEvent.deposit || FeedbackEvent.milestone || FeedbackEvent.error:
          await _haptics.light();
        case FeedbackEvent.projectSaved || FeedbackEvent.withdrawal:
          await _haptics.selection();
        case FeedbackEvent.goalReached:
          await _haptics.confirm();
        case FeedbackEvent.startup || FeedbackEvent.simulation:
          break;
      }
    } on Object {
      // Vibreur indisponible : ignoré.
    }
  }

  Future<void> emit(FeedbackEvent e) async {
    final now = clock.monotonicMs();
    // Anti-rebond : même événement < 400 ms, ou événement moins prioritaire < 250 ms.
    if (_last != null) {
      final dt = now - _lastAt;
      if (_last == e && dt < 400) return;
      if (_last!.priority > e.priority && dt < 250) return;
    }
    _last = e;
    _lastAt = now;
    await _haptic(e);
    if (!_soundAllowed(e)) return;
    played.add(e);
    try {
      _player ??= _playerFactory();
      await _player!.stop();
      await _player!.play('sounds/${e.file}.ogg', e == FeedbackEvent.tap ? 0.35 : 0.55);
    } on Object {
      // Focus audio ou lecteur indisponible : on saute le son sans erreur.
    }
  }

  Future<void> stop() async {
    try {
      await _player?.stop();
    } on Object {
      // ignoré
    }
  }

  Future<void> dispose() async {
    await _player?.dispose();
    _player = null;
  }
}
