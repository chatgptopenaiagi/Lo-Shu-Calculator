import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lo_shu_calculator/core/catalog.dart';
import 'package:lo_shu_calculator/mathematics/annual.dart';
import 'package:lo_shu_calculator/mathematics/square.dart';
import 'package:lo_shu_calculator/reports/report.dart';
import 'package:lo_shu_calculator/reports/serialization.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Catalog catalog;
  setUpAll(() async {
    catalog = await Catalog.load();
  });

  for (final lang in languages.keys) {
    test('six formats preserve every portrait in $lang', () async {
      final words = catalog.locales[lang]!;
      final output = Platform.environment['LO_SHU_QA'];
      for (var n = 1; n <= 9; n++) {
        final person = Person(
          n == 2
              ? CivilDate(1, 1, 1)
              : n == 1
              ? CivilDate(1990, 6, 15)
              : CivilDate(2009 - n, 6, 15),
          n == 3
              ? '=1+1, "Änne" & <script>'
              : n == 4
              ? 'W' * 80
              : 'Mira · Ștefan · Weiß',
        );
        expect(person.number, n);
        final report = Report(catalog, words, person);
        for (final ext in Report.formats) {
          final bytes = await report.export(ext);
          expect(bytes, isNotEmpty);
          if (output != null) {
            final file = File('$output/$lang-$n.$ext');
            file.parent.createSync(recursive: true);
            file.writeAsBytesSync(bytes);
          }
          if (ext == 'docx') {
            final archive = ZipDecoder().decodeBytes(bytes, verify: true);
            final xml = utf8.decode(
              archive.findFile('word/document.xml')!.content,
            );
            expect(xml, contains(words('disclaimer')));
            expect(xml, contains('<w:tbl>'));
            expect(xml, contains('w:pStyle w:val="Title"'));
            expect(xml, isNot(contains('<script>')));
            expect(archive.findFile('word/media/print.jpg'), isNotNull);
            expect(
              archive.findFile('word/media/trigram.png'),
              n == 5 ? isNull : isNotNull,
            );
          } else if (ext == 'pdf') {
            expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
          } else {
            final text = utf8.decode(bytes);
            if (ext == 'json') {
              final data = jsonDecode(text);
              expect(data['name'], person.name);
              expect(data['number'], n);
              expect(data['adjusted_year'], isA<String>());
              expect(data['trigram'], catalog.trigrams[n - 1]);
              expect(data['cycle'].length, 5);
              expect(data['disclaimer'], words('disclaimer'));
            } else if (ext == 'html') {
              expect(text, isNot(contains('<script>')));
              expect(text, contains('data:image/jpeg;base64,'));
            } else if (ext == 'csv') {
              expect(text.startsWith('\ufeff') || bytes[0] == 239, isTrue);
              if (n == 3) expect(text, contains('"\'=1+1, ""Änne""'));
            } else {
              expect(text, contains(words('disclaimer')));
              for (final key in words.sections) {
                expect(text, contains(words.section(n, key)));
              }
            }
          }
        }
      }
    }, timeout: const Timeout(Duration(minutes: 3)));
  }
  test(
    'future, date zero, spreadsheet injection and huge signed years',
    () async {
      final t = catalog.locales['en']!;
      final r = Report(
        catalog,
        t,
        Person(CivilDate(9999, 12, 31)),
        today: CivilDate(2025, 1, 1),
      );
      expect(r.plainText(), contains(t('future')));
      expect(r.asMap()['hypothetical'], true);
      for (final x in [
        '  +1',
        '@test',
        '-10',
        '\tcmd',
        '=1',
        '10000000000000000000000000',
      ]) {
        expect(csvCell(x), startsWith('"\''));
      }
      final y = Year('-${'8' * 5000}');
      final json = jsonDecode(
        utf8.decode(exportYears(t, [(y, y.shift(9))], 'json')),
      );
      expect(json['results'][0]['year'], y.text);
      expect(json['results'][0]['comparison']['year'], y.shift(9).text);
      expect(utf8.decode(exportYears(t, [(y, null)], 'csv')), contains(y.text));
      final output = Platform.environment['LO_SHU_QA'];
      if (output != null) {
        Directory(output).createSync(recursive: true);
        for (final code in languages.keys) {
          final words = catalog.locales[code]!;
          final future = Report(
            catalog,
            words,
            r.person,
            today: CivilDate(2025, 1, 1),
          );
          for (final ext in Report.formats) {
            File(
              '$output/$code-future.$ext',
            ).writeAsBytesSync(await future.export(ext));
          }
          for (final ext in ['json', 'csv']) {
            File('$output/$code-years.$ext').writeAsBytesSync(
              exportYears(words, [
                (y, y.shift(9)),
                (Year('0'), Year('9')),
              ], ext),
            );
          }
        }
      }
    },
  );
}
