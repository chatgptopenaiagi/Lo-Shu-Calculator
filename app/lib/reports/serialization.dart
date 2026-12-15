import 'dart:convert';
import 'dart:typed_data';

import '../core/catalog.dart';
import '../mathematics/annual.dart';

Uint8List utf8Bytes(String s) => utf8.encode(s);
Uint8List jsonBytes(Object value) =>
    utf8Bytes(const JsonEncoder.withIndent('  ').convert(value));

/// Quoting alone does not stop formula interpretation. Prefix dangerous text
/// and long integer cells with a literal apostrophe, and quote every field.
String csvCell(Object? value) {
  var s = value?.toString() ?? '';
  final first = s.trimLeft();
  if (RegExp(r'^[=+@\-＝＋＠－]').hasMatch(first) ||
      RegExp(r'^[\t\r\n]').hasMatch(s) ||
      RegExp(r'^[0-9]{15,}$').hasMatch(s)) {
    s = "'$s";
  }
  return '"${s.replaceAll('"', '""')}"';
}

Uint8List csvBytes(Iterable<List<Object?>> rows) => utf8Bytes(
  '\ufeff${rows.map((r) => r.map(csvCell).join(',')).join('\r\n')}\r\n',
);

Uint8List exportYears(Words t, List<(Year, Year?)> years, String format) {
  final compare = years.any((e) => e.$2 != null);
  if (format == 'json') {
    return jsonBytes({
      'schema': 'lo-shu-years/1',
      'version': version,
      'language': t.code,
      'convention': t('yearNote'),
      'extension': t('integerNote'),
      'periodicity': periodicity,
      'results': [
        for (final (a, b) in years)
          {
            'year': a.text,
            'number': a.number,
            'symbol': t.name(a.number),
            if (b != null)
              'comparison': {
                'year': b.text,
                'number': b.number,
                'symbol': t.name(b.number),
              },
          },
      ],
    });
  }
  return csvBytes([
    [
      t('year'),
      t('number'),
      t('symbol'),
      if (compare) ...[t('second'), t('number'), t('symbol')],
      t('method'),
    ],
    for (final (a, b) in years)
      [
        a.text,
        a.number,
        t.name(a.number),
        if (b != null) ...[b.text, b.number, t.name(b.number)],
        t('yearNote'),
      ],
  ]);
}
