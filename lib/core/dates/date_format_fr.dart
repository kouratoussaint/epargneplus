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

  // Les dates complètes s'affichent toujours au format JJ/MM/AAAA (décision du porteur du projet) :
  // utiliser [dmy] ou [dateTime]. Les noms de mois ne servent qu'aux titres de mois du calendrier.

  /// mai 2028
  static String monthYear(CivilDate d) => '${months[d.month - 1]} ${d.year}';

  static String monthYearCap(CivilDate d) {
    final s = monthYear(d);
    return s[0].toUpperCase() + s.substring(1);
  }

  /// Format de référence de l'application : JJ/MM/AAAA (ex. 30/06/2027).
  static String numeric(CivilDate d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  /// Alias explicite du format de référence.
  static String dmy(CivilDate d) => numeric(d);

  /// 14:05 (minutes depuis minuit).
  static String time(int minuteOfDay) =>
      '${(minuteOfDay ~/ 60).toString().padLeft(2, '0')}:${(minuteOfDay % 60).toString().padLeft(2, '0')}';

  /// 30/06/2027 à 14:05
  static String dateTime(CivilDate d, int minuteOfDay) => '${numeric(d)} à ${time(minuteOfDay)}';

  /// Date et heure locales d'un instant : 30/06/2027 à 14:05
  static String instant(DateTime t) {
    final l = t.toLocal();
    return dateTime(CivilDate.fromDateTime(l), l.hour * 60 + l.minute);
  }

  /// 06/2027 (axes de graphiques, périodes).
  static String monthNumeric(CivilDate d) => '${d.month.toString().padLeft(2, '0')}/${d.year}';

  /// « 14:05 » -> 845 ; null si invalide.
  static int? parseTime(String hhmm) {
    final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(hhmm.trim());
    if (m == null) return null;
    final h = int.parse(m.group(1)!), mi = int.parse(m.group(2)!);
    if (h > 23 || mi > 59) return null;
    return h * 60 + mi;
  }

  /// « 40 mois (3 ans et 4 mois) » pour un nombre de mois.
  static String months2(int m) {
    if (m < 12) return '$m mois';
    final y = m ~/ 12;
    final r = m % 12;
    final ys = y == 1 ? '1 an' : '$y ans';
    return r == 0 ? '$m mois ($ys)' : '$m mois ($ys et $r mois)';
  }
}
