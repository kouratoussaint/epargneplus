import 'dates/civil_date.dart';

/// Horloge injectable : aucune fonction métier n'appelle DateTime.now()
/// directement, ce qui rend les calculs testables et reproductibles.
abstract class Clock {
  const Clock();
  DateTime now();
  CivilDate today() => CivilDate.fromDateTime(now());

  /// Temps monotone (ms) pour les délais d'interface (double retour).
  int monotonicMs();
}

class SystemClock extends Clock {
  SystemClock();
  final Stopwatch _sw = Stopwatch()..start();
  @override
  DateTime now() => DateTime.now();
  @override
  int monotonicMs() => _sw.elapsedMilliseconds;
}

/// Horloge figée pour les tests.
class FixedClock extends Clock {
  FixedClock(this._now);
  DateTime _now;
  int _mono = 0;
  @override
  DateTime now() => _now;
  @override
  int monotonicMs() => _mono;
  void advance(Duration d) {
    _now = _now.add(d);
    _mono += d.inMilliseconds;
  }

  void set(DateTime t) => _now = t;
}
