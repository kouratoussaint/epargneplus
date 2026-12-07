/// Métadonnées monétaires ISO 4217. Aucune conversion n'est jamais faite.
class Currency {
  const Currency(this.code, this.label, this.symbol, this.decimals);

  final String code;
  final String label;
  final String symbol;

  /// Nombre de décimales de l'unité minimale (XOF : 0, EUR : 2).
  final int decimals;

  int get minorPerMajor {
    var f = 1;
    for (var i = 0; i < decimals; i++) {
      f *= 10;
    }
    return f;
  }

  static const xof = Currency('XOF', 'Franc CFA (UEMOA)', 'FCFA', 0);
  static const xaf = Currency('XAF', 'Franc CFA (CEMAC)', 'FCFA', 0);
  static const eur = Currency('EUR', 'Euro', '€', 2);
  static const usd = Currency('USD', 'Dollar américain', '\$', 2);
  static const ghs = Currency('GHS', 'Cedi ghanéen', 'GH₵', 2);
  static const ngn = Currency('NGN', 'Naira nigérian', '₦', 2);

  static const all = [xof, xaf, eur, usd, ghs, ngn];

  static Currency byCode(String code) =>
      all.firstWhere((c) => c.code == code, orElse: () => throw ArgumentError.value(code, 'code', 'devise inconnue'));

  @override
  bool operator ==(Object other) => other is Currency && other.code == code;
  @override
  int get hashCode => code.hashCode;
  @override
  String toString() => code;
}
