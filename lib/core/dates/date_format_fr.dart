import 'civil_date.dart';

/// Formatage français déterministe (indépendant des données de locale).
abstract final class DateFormatFr {
  static const months = [
    'janvier',
    'février',
    'mars',
    'avril',
    'mai',
    'juin',
    'juillet',
    'août',
    'septembre',
    'octobre',
    'novembre',
    'décembre',
  ];
  static const monthsShort = [
    'janv.',
    'févr.',
    'mars',
    'avr.',
    'mai',
    'juin',
    'juil.',
    'août',
    'sept.',
    'oct.',
    'nov.',
    'déc.',
  ];
  static const weekdays = ['lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi', 'dimanche'];

  /// 30 juin 2027 (1er pour le premier du mois).
  static String long(CivilDate d) => '${d.day == 1 ? '1er' : d.day} ${months[d.month - 1]} ${d.year}';

  /// 15 févr. 2027
  static String short(CivilDate d) => '${d.day} ${monthsShort[d.month - 1]} ${d.year}';

  /// mai 2028
  static String monthYear(CivilDate d) => '${months[d.month - 1]} ${d.year}';

  static String monthYearCap(CivilDate d) {
    final s = monthYear(d);
    return s[0].toUpperCase() + s.substring(1);
  }

  /// 30/06/2027
  static String numeric(CivilDate d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  /// « 40 mois (3 ans et 4 mois) » pour un nombre de mois.
  static String months2(int m) {
    if (m < 12) return '$m mois';
    final y = m ~/ 12;
    final r = m % 12;
    final ys = y == 1 ? '1 an' : '$y ans';
    return r == 0 ? '$m mois ($ys)' : '$m mois ($ys et $r mois)';
  }
}
