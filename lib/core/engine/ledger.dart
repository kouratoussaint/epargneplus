import '../dates/civil_date.dart';
import '../dates/date_format_fr.dart';
import 'engine_errors.dart';

enum LedgerType {
  deposit('deposit', 'Versement'),
  withdrawal('withdrawal', 'Retrait'),
  reversal('reversal', 'Annulation');

  const LedgerType(this.id, this.label);
  final String id;
  final String label;
  static LedgerType byId(String id) => values.firstWhere((t) => t.id == id);
}

/// Opération déclarée par l'utilisateur. Aucune ne déplace d'argent réel.
class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.type,
    required this.amount,
    required this.effectiveDate,
    required this.createdAt,
    this.effectiveMinute = 0,
    this.note,
    this.reversesId,
  }) : assert(effectiveMinute >= 0 && effectiveMinute < 1440);

  final String id;
  final LedgerType type;

  /// Toujours strictement positif ; le signe se déduit du type.
  final int amount;
  final CivilDate effectiveDate;

  /// Heure locale de l'opération, en minutes depuis minuit (0..1439).
  final int effectiveMinute;

  /// Horodatage UTC de saisie (audit).
  final DateTime createdAt;
  final String? note;
  final String? reversesId;

  /// « 15/03/2027 à 14:30 »
  String get when => DateFormatFr.dateTime(effectiveDate, effectiveMinute);
}

/// Solde après une opération, dans l'ordre chronologique (date, heure, saisie).
class TimelinePoint {
  const TimelinePoint(this.entry, this.balance);
  final LedgerEntry entry;
  final int balance;
}

class BalancePoint {
  const BalancePoint(this.date, this.balance);
  final CivilDate date;
  final int balance;
}

/// Registre d'un projet : calcule le net, l'historique et valide les opérations.
class Ledger {
  Ledger({required this.initial, required this.initialDate, required List<LedgerEntry> entries})
    : entries = List.unmodifiable(entries) {
    for (final e in this.entries) {
      _byId[e.id] = e;
    }
  }

  final int initial;
  final CivilDate initialDate;
  final List<LedgerEntry> entries;
  final Map<String, LedgerEntry> _byId = {};

  LedgerEntry? byId(String id) => _byId[id];

  Set<String> get reversedIds => {
    for (final e in entries)
      if (e.type == LedgerType.reversal && e.reversesId != null) e.reversesId!,
  };

  bool isReversed(String id) => reversedIds.contains(id);

  /// Effet signé : versement +, retrait −, annulation = opposé de l'opération annulée.
  int signedAmount(LedgerEntry e) {
    switch (e.type) {
      case LedgerType.deposit:
        return e.amount;
      case LedgerType.withdrawal:
        return -e.amount;
      case LedgerType.reversal:
        final orig = _byId[e.reversesId];
        if (orig == null) return 0;
        return -signedAmount(orig);
    }
  }

  static int _cmp(LedgerEntry a, LedgerEntry b) {
    final c = a.effectiveDate.compareTo(b.effectiveDate);
    if (c != 0) return c;
    final m = a.effectiveMinute.compareTo(b.effectiveMinute);
    if (m != 0) return m;
    // Une annulation porte la date et l'heure de l'opération annulée : elle se place toujours après.
    final r = (a.type == LedgerType.reversal ? 1 : 0).compareTo(b.type == LedgerType.reversal ? 1 : 0);
    if (r != 0) return r;
    final t = a.createdAt.compareTo(b.createdAt);
    if (t != 0) return t;
    return a.id.compareTo(b.id);
  }

  List<LedgerEntry> get chronological => [...entries]..sort(_cmp);

  int get net => initial + entries.fold<int>(0, (s, e) => s + signedAmount(e));

  int netAsOf(CivilDate d) =>
      initial + entries.where((e) => e.effectiveDate <= d).fold<int>(0, (s, e) => s + signedAmount(e));

  int get totalDeposits =>
      entries.where((e) => e.type == LedgerType.deposit && !isReversed(e.id)).fold(0, (s, e) => s + e.amount);

  int get totalWithdrawals =>
      entries.where((e) => e.type == LedgerType.withdrawal && !isReversed(e.id)).fold(0, (s, e) => s + e.amount);

  /// Solde en fin de journée, pour chaque date ayant au moins une opération.
  List<BalancePoint> endOfDayBalances() {
    final byDate = <CivilDate, int>{};
    for (final e in entries) {
      byDate[e.effectiveDate] = (byDate[e.effectiveDate] ?? 0) + signedAmount(e);
    }
    final dates = byDate.keys.toList()..sort();
    var bal = initial;
    final out = <BalancePoint>[BalancePoint(initialDate, initial)];
    for (final d in dates) {
      bal += byDate[d]!;
      if (d == initialDate) {
        out[0] = BalancePoint(d, bal);
      } else {
        out.add(BalancePoint(d, bal));
      }
    }
    return out;
  }

  /// Solde après chaque opération, dans l'ordre chronologique exact.
  List<TimelinePoint> timeline() {
    var bal = initial;
    return [for (final e in chronological) TimelinePoint(e, bal += signedAmount(e))];
  }

  /// Valide une nouvelle opération ; lève [LedgerError] si refusée.
  /// [nowMinute] : heure locale actuelle (minutes) pour refuser une heure future le jour même.
  /// Le registre n'est jamais modifié : la validation précède l'écriture.
  void validateNew(LedgerEntry e, {required CivilDate today, int? nowMinute}) {
    if (e.type != LedgerType.reversal) {
      if (e.amount <= 0) {
        throw const LedgerError(LedgerErrorCode.nonPositiveAmount, 'Le montant doit être supérieur à zéro.');
      }
      if (e.amount > EngineLimits.maxAmountMinor) {
        throw const LedgerError(LedgerErrorCode.amountOutOfBounds, 'Montant trop élevé.');
      }
      if (e.effectiveDate > today || (e.effectiveDate == today && nowMinute != null && e.effectiveMinute > nowMinute)) {
        throw const LedgerError(
          LedgerErrorCode.futureDate,
          'Une opération réelle ne peut pas être datée dans le futur.',
        );
      }
      if (e.effectiveDate < initialDate) {
        throw LedgerError(
          LedgerErrorCode.beforeProjectStart,
          'Le projet commence le ${DateFormatFr.dmy(initialDate)} : la date de l’opération ne peut pas être antérieure.',
        );
      }
    } else {
      final orig = _byId[e.reversesId];
      if (orig == null) {
        throw const LedgerError(LedgerErrorCode.unknownEntry, 'Opération à annuler introuvable.');
      }
      if (orig.type == LedgerType.reversal) {
        throw const LedgerError(LedgerErrorCode.reversalOfReversal, 'Une annulation ne peut pas être annulée.');
      }
      if (isReversed(orig.id)) {
        throw const LedgerError(LedgerErrorCode.alreadyReversed, 'Cette opération est déjà annulée.');
      }
      if (e.amount != orig.amount ||
          e.effectiveDate != orig.effectiveDate ||
          e.effectiveMinute != orig.effectiveMinute) {
        throw const LedgerError(LedgerErrorCode.unknownEntry, 'Annulation incohérente avec l’opération d’origine.');
      }
    }
    // Contrôle chronologique (date, heure, saisie) : le solde ne doit jamais être négatif.
    final candidate = Ledger(initial: initial, initialDate: initialDate, entries: [...entries, e]);
    for (final p in candidate.timeline()) {
      if (p.balance < 0) {
        final own = identical(p.entry, e) && e.type == LedgerType.withdrawal;
        throw LedgerError(
          own ? LedgerErrorCode.insufficientBalance : LedgerErrorCode.negativeBalanceInHistory,
          own
              ? 'Le retrait dépasse l’épargne déclarée disponible le ${p.entry.when}.'
              : 'Cette opération rendrait le solde négatif le ${p.entry.when}.',
        );
      }
    }
  }

  /// Construit l'annulation d'une opération (même montant, mêmes date et heure effectives).
  LedgerEntry buildReversal(String entryId, {required String newId, required DateTime createdAt, String? note}) {
    final orig = _byId[entryId];
    if (orig == null) {
      throw const LedgerError(LedgerErrorCode.unknownEntry, 'Opération à annuler introuvable.');
    }
    return LedgerEntry(
      id: newId,
      type: LedgerType.reversal,
      amount: orig.amount,
      effectiveDate: orig.effectiveDate,
      effectiveMinute: orig.effectiveMinute,
      createdAt: createdAt,
      note: note,
      reversesId: orig.id,
    );
  }
}
