import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/catalog.dart';
import 'report.dart';

/// The cover and two chapters start on fresh A4 pages. A narrative block
/// travels with its heading if future translations need extra space.
Future<Uint8List> buildPdf(
  Report r,
  Uint8List logoBytes,
  Uint8List artwork,
) async {
  final regular = pw.Font.ttf(
    await rootBundle.load('assets/fonts/SourceSans.ttf'),
  );
  final bold = pw.Font.ttf(
    await rootBundle.load('assets/fonts/SourceSansBold.ttf'),
  );
  final symbols = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Trigrams.ttf'),
  );
  final doc = pw.Document(
    title: r.title,
    creator: r.imprint,
    author: appName,
    theme: pw.ThemeData.withFont(
      base: regular,
      bold: bold,
      fontFallback: [symbols],
    ),
  );
  final t = r.t;
  final logo = pw.MemoryImage(logoBytes);
  final art = pw.MemoryImage(artwork);
  const navy = PdfColor.fromInt(0xff102944),
      ochre = PdfColor.fromInt(0xff864800),
      cream = PdfColor.fromInt(0xffffefcf),
      blue = PdfColor.fromInt(0xffe6f0f3),
      dim = PdfColor.fromInt(0xff38526a);
  pw.Widget gap(double height) => pw.SizedBox(height: height);
  pw.Widget text(
    String s, {
    double size = 11.2,
    bool strong = false,
    PdfColor color = navy,
    double leading = 1.6,
  }) => pw.Text(
    s,
    style: pw.TextStyle(
      fontWeight: strong ? pw.FontWeight.bold : pw.FontWeight.normal,
      fontSize: size,
      color: color,
      lineSpacing: leading,
      fontFallback: [symbols],
    ),
  );
  pw.Widget label(String s) => text(s, size: 14.5, strong: true, color: ochre);
  pw.Widget column(List<pw.Widget> children) => pw.Column(
    mainAxisSize: pw.MainAxisSize.min,
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: children,
  );
  pw.Widget entry(String k) => pw.Container(
    margin: const pw.EdgeInsets.only(bottom: 12),
    child: column([
      label(t(k)),
      gap(3),
      text(t.section(r.n, k), size: 11.4, leading: 1.65),
    ]),
  );
  pw.Widget card(List<pw.Widget> children, {PdfColor fill = blue}) =>
      pw.Container(
        width: double.infinity,
        color: fill,
        padding: const pw.EdgeInsets.all(12),
        child: column(children),
      );
  pw.Widget square() => pw.Column(
    mainAxisSize: pw.MainAxisSize.min,
    children: [
      for (final row in r.grid)
        pw.Row(
          mainAxisSize: pw.MainAxisSize.min,
          children: [
            for (final v in row)
              pw.Container(
                width: 30,
                height: 30,
                margin: const pw.EdgeInsets.all(1),
                color: v == r.n ? cream : navy,
                alignment: pw.Alignment.center,
                child: text(
                  '$v',
                  size: 15,
                  strong: true,
                  color: v == r.n ? ochre : PdfColors.white,
                ),
              ),
          ],
        ),
    ],
  );
  pw.Widget top(String s) => column([
    text(s, size: 24, strong: true),
    gap(5),
    text(
      '${r.subject}   /   ${r.profile['archetype']}',
      size: 15,
      color: ochre,
      strong: true,
    ),
    gap(15),
  ]);
  doc.addPage(
    pw.MultiPage(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(42, 34, 42, 32),
        buildBackground: (_) => pw.FullPage(
          ignoreMargins: true,
          child: pw.Container(color: PdfColors.white),
        ),
      ),
      header: (c) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 15),
        child: pw.Row(
          children: [
            pw.Image(logo, width: 28, height: 28),
            pw.SizedBox(width: 10),
            text(appName, size: 13, strong: true),
            pw.Spacer(),
            text(
              '${t('annualNumber')}    ${r.n}',
              size: 11,
              strong: true,
              color: dim,
            ),
          ],
        ),
      ),
      footer: (c) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 10),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            text(r.imprint, size: 9.5, color: dim),
            text(
              '${t('page')}  ${c.pageNumber} / ${c.pagesCount}',
              size: 9.5,
              color: dim,
            ),
          ],
        ),
      ),
      build: (context) => [
        text(r.title, size: 24, strong: true),
        if (r.person.name.isNotEmpty) ...[
          gap(3),
          text(r.person.name, size: 15, strong: true, color: dim),
        ],
        if (r.future) ...[
          gap(4),
          text(t('future'), strong: true, color: ochre),
        ],
        gap(13),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.SizedBox(
              width: 232,
              height: 173,
              child: pw.Image(art, fit: pw.BoxFit.cover),
            ),
            pw.SizedBox(width: 18),
            pw.Expanded(
              child: column([
                text(r.subject, size: 21, strong: true),
                text(
                  r.profile['archetype'],
                  size: 13.5,
                  color: ochre,
                  strong: true,
                ),
                gap(5),
                for (final e in r.facts.entries.where(
                  (e) =>
                      !['symbol', 'annualNumber', 'archetype'].contains(e.key),
                ))
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(top: 2.5),
                    child: pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.SizedBox(
                          width: 102,
                          child: text(t(e.key), size: 10.4, color: dim),
                        ),
                        pw.Expanded(
                          child: text(e.value, size: 10.7, strong: true),
                        ),
                      ],
                    ),
                  ),
              ]),
            ),
          ],
        ),
        gap(17),
        label(t('calculation')),
        gap(4),
        text(r.boundary),
        if (r.date.adjusted == 0) text(t('zero')),
        gap(6),
        card([
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: column([
                  for (final s in r.y.steps) text(s, strong: true),
                ]),
              ),
              pw.SizedBox(width: 16),
              pw.Expanded(
                child: column([
                  text(r.y.modular, size: 12, strong: true),
                  gap(4),
                  text(t('modulo'), size: 10.5),
                ]),
              ),
            ],
          ),
        ]),
        gap(12),
        text(t('digitMethod')),
        gap(14),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            square(),
            pw.SizedBox(width: 18),
            pw.Expanded(
              child: column([
                label(t('square')),
                gap(2),
                text(
                  '${t.cell(r.data.square, r.n)}    /    ${t('opposite')}    ${r.opposite}',
                ),
                gap(7),
                label(t('cycle')),
                text(r.cycle, size: 12, strong: true),
                text(periodicity, size: 10.5),
                text(t('yearNote'), size: 10.5),
              ]),
            ),
          ],
        ),
        gap(15),
        text(t('boundary'), size: 10.6, color: dim),
        pw.NewPage(),
        top(t('chapterTwo')),
        for (final k in t.sections.take(7)) entry(k),
        text(t('attribution'), size: 10.6, color: dim),
        pw.NewPage(),
        top(t('chapterThree')),
        for (final k in t.sections.skip(7)) entry(k),
        pw.Container(
          child: column([
            label(t('context')),
            gap(4),
            text(t('history'), size: 10.6),
            gap(8),
            card([
              text(t('disclaimer'), size: 10.6, strong: true),
            ], fill: cream),
          ]),
        ),
      ],
    ),
  );
  return doc.save();
}
