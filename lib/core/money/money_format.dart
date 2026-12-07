import 'currency.dart';

/// Formatage français des montants : groupes de milliers séparés par une
/// espace fine insécable (U+202F), devise séparée par une espace insécable.
/// Les montants ne sont jamais tronqués.
class MoneyFormat {
  static const groupSep = ' ';
  static const nbsp = ' ';

  static String digits(int value) {
    final neg = value < 0;
    final s = value.abs().toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(groupSep);
      b.write(s[i]);
    }
    return neg ? '−$b' : b.toString();
  }

  /// Montant en unités mineures -> texte (ex. 1 250 000 FCFA, 12,50 €).
  static String format(int minor, Currency c, {bool withSymbol = true, bool signed = false}) {
    final neg = minor < 0;
    final abs = minor.abs();
    String body;
    if (c.decimals == 0) {
      body = digits(abs);
    } else {
      final major = abs ~/ c.minorPerMajor;
      final frac = (abs % c.minorPerMajor).toString().padLeft(c.decimals, '0');
      body = '${digits(major)},$frac';
    }
    final sign = neg ? '−' : (signed && minor > 0 ? '+' : '');
    return withSymbol ? '$sign$body$nbsp${c.symbol}' : '$sign$body';
  }

  /// Saisie utilisateur -> unités mineures. Accepte espaces, points de milliers
  /// et virgule décimale. Retourne null si la saisie est invalide.
  static int? parse(String input, Currency c) {
    var s = input.trim().replaceAll(RegExp(r'[\s  ]'), '');
    s = s.replaceAll(c.symbol, '').replaceAll(RegExp('fcfa', caseSensitive: false), '');
    if (s.isEmpty) return null;
    if (c.decimals == 0) {
      // Les points éventuels sont des séparateurs de milliers.
      s = s.replaceAll('.', '');
      if (!RegExp(r'^\d+$').hasMatch(s)) return null;
      if (s.length > 15) return null;
      return int.parse(s);
    }
    s = s.replaceAll('.', ',');
    final parts = s.split(',');
    if (parts.length > 2) return null;
    if (!RegExp(r'^\d+$').hasMatch(parts[0])) return null;
    var frac = parts.length == 2 ? parts[1] : '';
    if (frac.isNotEmpty && !RegExp(r'^\d+$').hasMatch(frac)) return null;
    if (frac.length > c.decimals) return null;
    frac = frac.padRight(c.decimals, '0');
    if (parts[0].length > 15) return null;
    return int.parse(parts[0]) * c.minorPerMajor + int.parse(frac);
  }

  /// Pourcentage en points de base (1 % = 100) -> « 39,73 % ».
  static String percentBp(int bp, {int decimals = 2}) {
    if (decimals == 0) {
      final rounded = (bp + 50) ~/ 100;
      return '$rounded$nbsp%';
    }
    final whole = bp ~/ 100;
    final frac = (bp % 100).toString().padLeft(2, '0');
    return '$whole,$frac$nbsp%';
  }
}
