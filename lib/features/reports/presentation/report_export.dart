import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../../app/providers.dart';
import '../../../core/engine/engine.dart';
import '../../../design_system/design_system.dart';
import '../report_data.dart';

/// PDF du rapport d'une période : synthèse, prévu et réalisé, mois par mois, détail par projet.
Future<Uint8List> buildPeriodReportPdf(
  PeriodReport r, {
  required ByteData regular,
  required ByteData bold,
  required DateTime generatedAt,
  int? budgeted,
  Uint8List? logo,
}) async {
  final f = pw.Font.ttf(regular);
  final fb = pw.Font.ttf(bold);
  final navy = PdfColor.fromInt(0xFF082C60);
  final royal = PdfColor.fromInt(0xFF0059C7);
  final grey = PdfColor.fromInt(0xFF475569);
  String m(int v, {bool signed = false}) => MoneyFormat.format(
    v,
    r.currency,
    signed: signed,
  ).replaceAll(MoneyFormat.groupSep, ' ').replaceAll(MoneyFormat.nbsp, ' ');
  String pct(int? bp) => bp == null ? '—' : '${(bp / 100).round()} %';
  final t = r.total;

  pw.Widget kv(String k, String v, {bool strong = false}) => pw.Padding(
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
          style: pw.TextStyle(font: strong ? fb : f, fontSize: 10, color: navy),
        ),
      ],
    ),
  );

  final doc = pw.Document(title: 'Épargne+ — ${r.period.label}', author: 'Épargne+', creator: 'Épargne+');
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      theme: pw.ThemeData.withFont(base: f, bold: fb),
      header: (ctx) => pw.Row(
        children: [
          if (logo != null) pw.Image(pw.MemoryImage(logo), height: 36),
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
              'Montants déclarés par l’utilisateur ; prévisions indicatives. Aucun argent n’est détenu par Épargne+.',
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
        pw.SizedBox(height: 10),
        pw.Text(
          'Rapport — ${r.period.label}',
          style: pw.TextStyle(font: fb, fontSize: 20, color: navy),
        ),
        pw.Text(
          r.period.range,
          style: pw.TextStyle(font: f, fontSize: 10, color: grey),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'Ce document peut contenir des données personnelles.',
          style: pw.TextStyle(font: f, fontSize: 9, color: grey),
        ),
        pw.SizedBox(height: 14),
        pw.Text(
          'Synthèse (${r.currency.code})',
          style: pw.TextStyle(font: fb, fontSize: 12, color: royal),
        ),
        kv('Épargne au début', m(t.opening)),
        if (t.initialInPeriod > 0) kv('Épargne initiale (projets commencés)', m(t.initialInPeriod)),
        kv('Versements', m(t.deposits)),
        kv('Retraits', m(t.withdrawals)),
        kv('Épargne à la fin', m(t.closing), strong: true),
        kv('Épargne nette déclarée', m(t.net, signed: true)),
        kv('Versements prévus', m(t.planned)),
        kv('Réalisation du prévu', pct(t.realisationBp), strong: true),
        if (budgeted != null) kv('Budget réparti', m(budgeted)),
        kv('Opérations déclarées', '${t.operations}'),
        if (r.months.isNotEmpty) ...[
          pw.SizedBox(height: 14),
          pw.Text(
            'Mois par mois',
            style: pw.TextStyle(font: fb, fontSize: 12, color: royal),
          ),
          pw.SizedBox(height: 4),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(font: fb, fontSize: 9, color: navy),
            cellStyle: pw.TextStyle(font: f, fontSize: 9),
            cellAlignments: {1: pw.Alignment.centerRight, 2: pw.Alignment.centerRight, 3: pw.Alignment.centerRight},
            headers: ['Mois', 'Épargne nette', 'Prévu', 'Réalisation'],
            data: [
              for (final mo in r.months)
                [
                  DateFormatFr.monthNumeric(mo.month),
                  m(mo.figures.net, signed: true),
                  m(mo.figures.planned),
                  pct(mo.figures.realisationBp),
                ],
            ],
          ),
        ],
        pw.SizedBox(height: 14),
        pw.Text(
          'Par projet',
          style: pw.TextStyle(font: fb, fontSize: 12, color: royal),
        ),
        pw.SizedBox(height: 4),
        pw.TableHelper.fromTextArray(
          headerStyle: pw.TextStyle(font: fb, fontSize: 9, color: navy),
          cellStyle: pw.TextStyle(font: f, fontSize: 9),
          cellAlignments: {for (var i = 1; i <= 6; i++) i: pw.Alignment.centerRight},
          headers: ['Projet', 'Début', 'Versements', 'Retraits', 'Fin', 'Prévu', 'Réalisation'],
          data: [
            for (final l in r.lines)
              [
                l.snapshot.project.name,
                m(l.figures.opening + l.figures.initialInPeriod),
                m(l.figures.deposits),
                m(l.figures.withdrawals),
                m(l.figures.closing),
                m(l.figures.planned),
                pct(l.figures.realisationBp),
              ],
          ],
        ),
        if (r.otherCurrencyProjects > 0) ...[
          pw.SizedBox(height: 8),
          pw.Text(
            '${r.otherCurrencyProjects} projet(s) dans une autre devise : non additionné(s).',
            style: pw.TextStyle(font: f, fontSize: 9, color: grey),
          ),
        ],
        pw.SizedBox(height: 10),
        pw.Text(
          'Le prévu de chaque mois est celui du plan en vigueur à cette date : un réajustement ne réécrit pas le passé.',
          style: pw.TextStyle(font: f, fontSize: 9, color: grey),
        ),
      ],
    ),
  );
  return doc.save();
}

Future<void> exportPeriodReport(BuildContext context, WidgetRef ref, PeriodReport r, {int? budgeted}) async {
  final ok = await confirmDialog(
    context,
    title: 'Exporter ce rapport (PDF) ?',
    message:
        'Le fichier peut contenir des données personnelles (noms de projets, montants). Il est partagé uniquement '
        'via l’application que vous choisirez. Aucun envoi automatique.',
    confirm: 'Exporter',
  );
  if (!ok || !context.mounted) return;
  final dir = await getTemporaryDirectory();
  final name = 'epargne-plus-rapport-${r.period.start.toIso()}-${r.period.kind.name}.pdf';
  final file = File('${dir.path}/$name');
  try {
    final bytes = await buildPeriodReportPdf(
      r,
      regular: await rootBundle.load('assets/fonts/PlusJakartaSans-Regular.ttf'),
      bold: await rootBundle.load('assets/fonts/PlusJakartaSans-Bold.ttf'),
      generatedAt: ref.read(clockProvider).now(),
      budgeted: budgeted,
      logo: (await rootBundle.load('assets/brand/logo_lockup.png')).buffer.asUint8List(),
    );
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        subject: 'Épargne+ — rapport ${r.period.label}',
      ),
    );
  } on Object {
    if (context.mounted) showAppSnack(context, 'Export impossible.', tone: ChipTone.danger);
  } finally {
    try {
      if (await file.exists()) await file.delete();
    } on Object {
      // Fichier temporaire : sans conséquence.
    }
  }
}
