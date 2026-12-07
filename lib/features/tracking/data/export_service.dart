import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/engine/engine.dart';
import '../../projects/domain/project.dart';

/// Protège une cellule CSV contre l'injection de formule (=, +, -, @, tab, CR)
/// et échappe guillemets et séparateurs.
String csvCell(String v, {String sep = ';'}) {
  var s = v;
  if (s.isNotEmpty && '=+-@\t\r'.contains(s[0])) s = "'$s";
  if (s.contains(sep) || s.contains('"') || s.contains('\n') || s.contains('\r')) {
    s = '"${s.replaceAll('"', '""')}"';
  }
  return s;
}

/// CSV UTF-8 (BOM), séparateur « ; », dates JJ/MM/AAAA et heure HH:MM, montants en unités principales.
String buildOperationsCsv(List<ProjectSnapshot> projects, {String sep = ';'}) {
  final b = StringBuffer('﻿');
  b.writeln(
    [
      'date',
      'heure',
      'projet',
      'nature',
      'montant',
      'devise',
      'statut',
      'note',
      'identifiant',
      'annule_id',
    ].map((e) => csvCell(e, sep: sep)).join(sep),
  );
  for (final s in projects) {
    final c = s.currency;
    String amt(int minor) => c.decimals == 0
        ? '$minor'
        : '${minor ~/ c.minorPerMajor},${(minor.abs() % c.minorPerMajor).toString().padLeft(c.decimals, '0')}';
    b.writeln(
      [
        DateFormatFr.dmy(s.project.initialDate),
        '',
        s.project.name,
        'epargne_initiale',
        amt(s.project.initial),
        c.code,
        'declare',
        '',
        '',
        '',
      ].map((e) => csvCell(e, sep: sep)).join(sep),
    );
    for (final e in s.ledger.chronological) {
      b.writeln(
        [
          DateFormatFr.dmy(e.effectiveDate),
          DateFormatFr.time(e.effectiveMinute),
          s.project.name,
          e.type.id,
          amt(s.ledger.signedAmount(e)),
          c.code,
          s.ledger.isReversed(e.id) ? 'annule' : 'declare',
          e.note ?? '',
          e.id,
          e.reversesId ?? '',
        ].map((x) => csvCell(x, sep: sep)).join(sep),
      );
    }
  }
  return b.toString();
}

/// Rapport PDF daté, distinguant clairement le réel déclaré et la prévision.
Future<Uint8List> buildReportPdf(
  List<ProjectSnapshot> projects, {
  required ByteData regular,
  required ByteData bold,
  required DateTime generatedAt,
  Uint8List? logo,
}) async {
  final f = pw.Font.ttf(regular);
  final fb = pw.Font.ttf(bold);
  final navy = PdfColor.fromInt(0xFF082C60);
  final royal = PdfColor.fromInt(0xFF0059C7);
  final grey = PdfColor.fromInt(0xFF475569);
  final doc = pw.Document(title: 'Épargne+ — rapport', author: 'Épargne+', creator: 'Épargne+');
  String m(int v, Currency c) =>
      MoneyFormat.format(v, c).replaceAll(MoneyFormat.groupSep, ' ').replaceAll(MoneyFormat.nbsp, ' ');

  pw.Widget kv(String k, String v) => pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 2),
    child: pw.Row(
      children: [
        pw.Expanded(
          child: pw.Text(
            k,
            style: pw.TextStyle(font: f, fontSize: 10, color: grey),
          ),
        ),
        pw.Text(
          v,
          style: pw.TextStyle(font: fb, fontSize: 10, color: navy),
        ),
      ],
    ),
  );

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      theme: pw.ThemeData.withFont(base: f, bold: fb),
      header: (ctx) => pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          if (logo != null) pw.Image(pw.MemoryImage(logo), height: 42),
          pw.Spacer(),
          pw.Text(
            'Généré le ${DateFormatFr.instant(generatedAt)}',
            style: pw.TextStyle(font: f, fontSize: 9, color: grey),
          ),
        ],
      ),
      footer: (ctx) => pw.Row(
        children: [
          pw.Expanded(
            child: pw.Text(
              'Épargne déclarée par l’utilisateur. Aucun argent n’est détenu ni transféré par Épargne+. '
              'Les prévisions sont indicatives, sans intérêt ni rendement.',
              style: pw.TextStyle(font: f, fontSize: 8, color: grey),
            ),
          ),
          pw.Text(
            '${ctx.pageNumber}/${ctx.pagesCount}',
            style: pw.TextStyle(font: f, fontSize: 8, color: grey),
          ),
        ],
      ),
      build: (ctx) => [
        pw.SizedBox(height: 12),
        pw.Text(
          'Rapport d’épargne',
          style: pw.TextStyle(font: fb, fontSize: 22, color: navy),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'Ce document peut contenir des données personnelles.',
          style: pw.TextStyle(font: f, fontSize: 9, color: grey),
        ),
        pw.SizedBox(height: 14),
        for (final totals in computeGlobal(
          projects.map((s) => ProjectAmounts(currency: s.currency.code, net: s.net, target: s.project.target)),
        ))
          kv(
            'Total déclaré (${totals.currency}) sur ${totals.count} projet(s)',
            '${m(totals.sumNet, Currency.byCode(totals.currency))} / ${m(totals.sumTarget, Currency.byCode(totals.currency))} (${MoneyFormat.percentBp(totals.percentBp).replaceAll(MoneyFormat.nbsp, ' ')})',
          ),
        for (final s in projects) ...[
          pw.SizedBox(height: 18),
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromInt(0xFFF4F7FB),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  '${s.project.name} — ${s.project.category.label}',
                  style: pw.TextStyle(font: fb, fontSize: 14, color: navy),
                ),
                pw.SizedBox(height: 6),
                kv('Montant cible', m(s.project.target, s.currency)),
                kv('Net déclaré', m(s.net, s.currency)),
                kv('Reste', m(s.metrics.remaining, s.currency)),
                if (s.metrics.excess > 0) kv('Dépassement', m(s.metrics.excess, s.currency)),
                kv('Progression', MoneyFormat.percentBp(s.metrics.progressBp).replaceAll(MoneyFormat.nbsp, ' ')),
                kv('Statut', s.project.status.label),
                if (s.plannedEnd != null) kv('Fin prévue', DateFormatFr.dmy(s.plannedEnd!)),
              ],
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'Réel déclaré',
            style: pw.TextStyle(font: fb, fontSize: 11, color: royal),
          ),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(font: fb, fontSize: 9, color: navy),
            cellStyle: pw.TextStyle(font: f, fontSize: 9),
            headers: ['Date et heure', 'Nature', 'Montant', 'Statut'],
            data: [
              [DateFormatFr.dmy(s.project.initialDate), 'Épargne initiale', m(s.project.initial, s.currency), ''],
              for (final e in s.ledger.chronological)
                [
                  e.when,
                  e.type.label,
                  m(s.ledger.signedAmount(e), s.currency),
                  s.ledger.isReversed(e.id) ? 'Annulé' : '',
                ],
            ],
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'Prévision (versements prévus, non réalisés)',
            style: pw.TextStyle(font: fb, fontSize: 11, color: royal),
          ),
          if (s.metrics.installments.where((i) => i.state != InstallmentState.covered).isEmpty)
            pw.Text(
              'Aucun versement prévu.',
              style: pw.TextStyle(font: f, fontSize: 9, color: grey),
            )
          else
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(font: fb, fontSize: 9, color: navy),
              cellStyle: pw.TextStyle(font: f, fontSize: 9),
              headers: ['Versement prévu le', 'Montant prévu', 'Reste à couvrir'],
              data: [
                for (final i in s.metrics.installments.where((i) => i.state != InstallmentState.covered).take(60))
                  [
                    DateFormatFr.dmy(i.installment.dueDate),
                    m(i.installment.planned, s.currency),
                    m(i.remainder, s.currency),
                  ],
              ],
            ),
        ],
      ],
    ),
  );
  return doc.save();
}
