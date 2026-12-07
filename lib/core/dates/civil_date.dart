/// Date civile (année, mois, jour) sans heure ni fuseau.
///
/// Les échéances d'épargne sont des dates calendaires : elles ne doivent
/// jamais dériver avec les changements d'heure ni les fuseaux. Toutes les
/// opérations arithmétiques passent par un calcul de jour julien entier.
class CivilDate implements Comparable<CivilDate> {
  const CivilDate._(this.year, this.month, this.day);

  /// Construit une date en vérifiant sa validité (pas de 31 avril).
  factory CivilDate(int year, int month, int day) {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'mois invalide');
    }
    if (day < 1 || day > daysInMonth(year, month)) {
      throw ArgumentError.value(day, 'day', 'jour invalide');
    }
    if (year < 1900 || year > 9999) {
      throw ArgumentError.value(year, 'year', 'année hors bornes');
    }
    return CivilDate._(year, month, day);
  }

  /// Date civile locale d'un instant (utilise le fuseau de l'appareil).
  factory CivilDate.fromDateTime(DateTime dt) => CivilDate(dt.year, dt.month, dt.day);

  /// Analyse une date ISO `YYYY-MM-DD` stricte.
  factory CivilDate.parse(String iso) {
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(iso.trim());
    if (m == null) throw FormatException('Date ISO attendue', iso);
    return CivilDate(int.parse(m.group(1)!), int.parse(m.group(2)!), int.parse(m.group(3)!));
  }

  static CivilDate? tryParse(String? iso) {
    if (iso == null) return null;
    try {
      return CivilDate.parse(iso);
    } on Object {
      return null;
    }
  }

  final int year;
  final int month;
  final int day;

  static bool isLeapYear(int y) => (y % 4 == 0 && y % 100 != 0) || y % 400 == 0;

  static int daysInMonth(int y, int m) {
    const days = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    if (m == 2 && isLeapYear(y)) return 29;
    return days[m - 1];
  }

  /// Numéro de jour continu (algorithme civil de H. Hinnant).
  int get epochDay {
    final y = month <= 2 ? year - 1 : year;
    final era = (y >= 0 ? y : y - 399) ~/ 400;
    final yoe = y - era * 400;
    final mp = (month + 9) % 12;
    final doy = (153 * mp + 2) ~/ 5 + day - 1;
    final doe = yoe * 365 + yoe ~/ 4 - yoe ~/ 100 + doy;
    return era * 146097 + doe - 719468;
  }

  static CivilDate fromEpochDay(int z) {
    z += 719468;
    final era = (z >= 0 ? z : z - 146096) ~/ 146097;
    final doe = z - era * 146097;
    final yoe = (doe - doe ~/ 1460 + doe ~/ 36524 - doe ~/ 146096) ~/ 365;
    final y = yoe + era * 400;
    final doy = doe - (365 * yoe + yoe ~/ 4 - yoe ~/ 100);
    final mp = (5 * doy + 2) ~/ 153;
    final d = doy - (153 * mp + 2) ~/ 5 + 1;
    final m = mp < 10 ? mp + 3 : mp - 9;
    return CivilDate(m <= 2 ? y + 1 : y, m, d);
  }

  CivilDate addDays(int days) => fromEpochDay(epochDay + days);

  /// Ajoute des mois en conservant le jour d'ancrage original.
  /// 31 janvier + 1 mois = 28/29 février ; + 2 mois = 31 mars.
  CivilDate addMonthsAnchored(int months, {int? anchorDay}) {
    final total = year * 12 + (month - 1) + months;
    final y = total ~/ 12;
    final m = total % 12 + 1;
    final anchor = anchorDay ?? day;
    final d = anchor > daysInMonth(y, m) ? daysInMonth(y, m) : anchor;
    return CivilDate(y, m, d);
  }

  int daysUntil(CivilDate other) => other.epochDay - epochDay;

  /// Jour de semaine ISO : 1 = lundi … 7 = dimanche.
  int get weekday => ((epochDay + 3) % 7 + 7) % 7 + 1;

  DateTime toDateTimeLocal({int hour = 0, int minute = 0}) => DateTime(year, month, day, hour, minute);

  DateTime toUtcMidnight() => DateTime.utc(year, month, day);

  bool isBefore(CivilDate o) => compareTo(o) < 0;
  bool isAfter(CivilDate o) => compareTo(o) > 0;
  bool operator <(CivilDate o) => compareTo(o) < 0;
  bool operator <=(CivilDate o) => compareTo(o) <= 0;
  bool operator >(CivilDate o) => compareTo(o) > 0;
  bool operator >=(CivilDate o) => compareTo(o) >= 0;

  static CivilDate min(CivilDate a, CivilDate b) => a <= b ? a : b;
  static CivilDate max(CivilDate a, CivilDate b) => a >= b ? a : b;

  @override
  int compareTo(CivilDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      other is CivilDate && other.year == year && other.month == month && other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  String toIso() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

  @override
  String toString() => toIso();
}
