import 'dart:convert';

import 'package:flutter/services.dart';

import '../core/catalog.dart';
import '../mathematics/annual.dart';
import '../mathematics/square.dart';
import 'docx.dart';
import 'pdf.dart';
import 'serialization.dart';

/// One snapshot for all formats, even if the UI language later changes.
class Report {
  Report(this.data, this.t, this.person, {CivilDate? today})
    : future = person.date.compareTo(today ?? CivilDate.today()) > 0;
  final Catalog data;
  final Words t;
  final Person person;
  final bool future;
  int get n => person.number;
  CivilDate get date => person.date;
  Year get y => date.principalYear;
  Map<String, dynamic> get profile => t.profile(n);
  String get title => t(future ? 'hypReport' : 'report');
  String get subject => '$n · ${t.name(n)}';
  String get element => t.label(data.element(n));
  String get trigram => data.trigrams[n - 1] ?? t('none');
  String get boundary =>
      t(date.year == date.adjusted ? 'currentYear' : 'previousYear');
  String get cycle => y.cycle.join('   ·   ');
  String get imprint => '$appName   /   $version';
  String get opposite => Square.equation([n, data.square.opposite(n)]);
  List<String> get steps => [...y.steps, y.modular];
  Map<String, String> get facts => {
    'birthDate': t.date(date),
    'adjusted': y.text,
    'annualNumber': '$n',
    'symbol': t.name(n),
    'archetype': profile['archetype'],
    'element': element,
    'trigram': trigram,
    'direction': profile['direction'],
    'family': profile['family'],
  };
  Map<String, String> get extras => {
    'position': t.cell(data.square, n),
    'opposite': opposite,
    'cycle': cycle,
    'periodicity': periodicity,
    'method': t('yearNote'),
    'boundary': t('boundary'),
    'history': t('history'),
    'attribution': t('attribution'),
    'disclaimer': t('disclaimer'),
  };

  List<List<int>> get grid => data.square.lines.take(3).toList();

  Map<String, dynamic> asMap() => {
    'schema': 'lo-shu-report/1',
    'version': version,
    'language': t.code,
    'title': title,
    'name': person.name.isEmpty ? null : person.name,
    'date': date.toString(),
    'hypothetical': future,
    'adjusted_year': y.text,
    'number': n,
    'symbol': data.symbols[n - 1],
    'element': data.element(n),
    'element_label': element,
    'trigram': data.trigrams[n - 1],
    'calculation': {
      'formula': formula,
      'steps': y.steps,
      'modular': y.modular,
      'convention': t('boundary'),
      'adjustment': boundary,
    },
    'profile': profile,
    'square': grid,
    'row': data.square.row(n) + 1,
    'column': data.square.column(n) + 1,
    'opposite': data.square.opposite(n),
    'cycle': y.cycle,
    'periodicity': periodicity,
    'assumption': t('yearNote'),
    'context': t('history'),
    'attribution': t('attribution'),
    'disclaimer': t('disclaimer'),
    if (future) 'notice': t('future'),
  };

  String plainText() => [
    imprint,
    title,
    if (person.name.isNotEmpty) person.name,
    if (future) t('future'),
    '',
    for (final e in facts.entries) '${t(e.key)}  ${e.value}',
    '',
    t('calculation'),
    boundary,
    if (date.adjusted == 0) t('zero'),
    t('digitMethod'),
    ...steps,
    t('modulo'),
    '',
    t('square'),
    for (final row in grid) row.join('   '),
    '',
    t('position'),
    extras['position']!,
    opposite,
    '',
    t('cycle'),
    cycle,
    periodicity,
    t('yearNote'),
    '',
    t('interpretation'),
    for (final key in t.sections) ...['', t(key), t.section(n, key)],
    '',
    t('context'),
    t('boundary'),
    t('history'),
    t('attribution'),
    t('disclaimer'),
    '',
  ].join('\n');

  Uint8List csv() => csvBytes([
    [t('field'), t('value')],
    ['$appName ${t('version')}', version],
    [t('report'), title],
    [t('name'), person.name],
    if (future) [t('future'), t('future')],
    for (final e in facts.entries) [t(e.key), e.value],
    [
      t('calculation'),
      [boundary, ...steps].join('\n'),
    ],
    [t('square'), grid.map((r) => r.join(' ')).join('\n')],
    for (final key in t.sections) [t(key), t.section(n, key)],
    for (final e in extras.entries) [t(e.key), e.value],
  ]);

  String html(Uint8List logo, Uint8List art, Uint8List? glyph) {
    const escape = HtmlEscape();
    final e = escape.convert;
    String value(MapEntry<String, String> p) =>
        p.key == 'trigram' && glyph != null
        ? '<img width="28" style="border-radius:0" alt="${e(p.value)}" src="data:image/png;base64,${base64Encode(glyph)}">'
        : e(p.value);
    return '''<!doctype html>
<html lang="${t.code}"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; img-src data:; style-src 'unsafe-inline'">
<title>${e(title)}</title>
<style>
@page{size:A4;margin:16mm}body{max-width:48rem;margin:auto;padding:2rem;color:#142941;background:#fffcf4;font:1.1rem/1.53 system-ui,sans-serif;overflow-wrap:anywhere}
h1,h2,h3{font-family:Georgia,serif;line-height:1.2;break-after:avoid}
h2{color:#804512}article,figure,table,aside{break-inside:avoid}
img{vertical-align:middle;border-radius:12px;margin-right:.6em}
.hero{width:100%;max-height:23rem;object-fit:cover}aside{background:#e8f1ef;padding:1rem}
td,th{padding:.35rem .7rem;text-align:left;vertical-align:top}table{border-collapse:collapse}
.square td{border:1px solid #977445;text-align:center;min-width:2.5rem;font:1.6rem Georgia}
.mine{background:#f4cd83;font-weight:bold}pre{white-space:pre-wrap;font:inherit}
@media print{body{padding:0;font-size:11pt;background:white}}
</style></head>
<body><header><img width="48" alt="$appName" src="data:image/png;base64,${base64Encode(logo)}">$imprint</header>
<h1>${e(title)}</h1>${person.name.isEmpty ? '' : '<p>${e(person.name)}</p>'}
${future ? '<aside>${e(t('future'))}</aside>' : ''}
<img class="hero" alt="${e(subject)}" src="data:image/jpeg;base64,${base64Encode(art)}">
<h2>${e(subject)}</h2>
<table>${facts.entries.map((p) => '<tr><th>${e(t(p.key))}</th><td>${value(p)}</td></tr>').join()}</table>
<h2>${e(t('calculation'))}</h2><p>${e(boundary)} ${e(t('digitMethod'))}</p>
<pre>${e(steps.join('\n'))}</pre><p>${e(t('modulo'))}</p>
<h2>${e(t('square'))}</h2><table class="square">
${grid.map((row) => '<tr>${row.map((v) => '<td class="${v == n ? 'mine' : ''}">$v</td>').join()}</tr>').join()}
</table><p>${e(t.cell(data.square, n))} · $opposite</p>
<h2>${e(t('cycle'))}</h2><p>$cycle<br>$periodicity<br>${e(t('yearNote'))}</p>
<p>${e(t('interpretation'))}</p>
${t.sections.map((key) => '<article><h2>${e(t(key))}</h2><p>${e(t.section(n, key))}</p></article>').join()}
<h2>${e(t('context'))}</h2><p>${e(t('boundary'))} ${e(t('history'))}</p>
<p>${e(t('attribution'))}</p><aside>${e(t('disclaimer'))}</aside></body></html>''';
  }

  static Future<Uint8List> bytes(String asset) async {
    final buffer = await rootBundle.load(asset);
    return buffer.buffer.asUint8List(
      buffer.offsetInBytes,
      buffer.lengthInBytes,
    );
  }

  static const formats = ['pdf', 'docx', 'txt', 'json', 'csv', 'html'];

  Future<Uint8List> export(String ext) async {
    switch (ext) {
      case 'json':
        return jsonBytes(asMap());
      case 'csv':
        return csv();
      case 'txt':
        return utf8Bytes(plainText());
    }
    final logo = await bytes(logoPath);
    final art = await bytes(illustration(n));
    final glyph = data.trigrams[n - 1] == null || ext == 'pdf'
        ? null
        : await bytes('assets/icons/trigram$n.png');
    return switch (ext) {
      'html' => utf8Bytes(html(logo, art, glyph)),
      'pdf' => await buildPdf(this, logo, art),
      'docx' => buildDocx(this, logo, art, glyph),
      _ => throw ArgumentError('format'),
    };
  }
}
