import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lo_shu_calculator/mathematics/annual.dart';
import 'package:lo_shu_calculator/mathematics/square.dart';

void main() {
  final vectors = jsonDecode(
    File('../shared/test-vectors/annual.json').readAsStringSync(),
  );
  test('signed decimal vectors and independent methods', () {
    for (final v in vectors['years']) {
      expect(calculateYear(v['year']), v['number']);
      expect(calculateDigits(v['year']), v['number']);
      expect(Year(v['year']).steps.last, endsWith('= ${v['number']}'));
    }
    for (final v in vectors['invalidYears']) {
      for (final method in [Year.new, calculateYear, calculateDigits]) {
        expect(() => method(v), throwsFormatException);
      }
    }
    for (final sign in ['', '-']) {
      final huge = '$sign${'9' * 1000000}';
      expect(calculateYear(huge), 2);
      expect(calculateDigits(huge), 2);
    }
    expect(annual(-9223372036854775808), 1);
    expect(annual(9223372036854775807), 4);
    expect(Year('1990').steps, [
      '1 + 9 + 9 + 0 = 19',
      '1 + 9 = 10',
      '1 + 0 = 1',
      '11 − 1 = 10',
      '1 + 0 = 1',
    ]);
  });

  test('all calendar years, leap centuries and boundaries', () {
    for (final v in vectors['dates']) {
      final date = CivilDate.iso(v['date']);
      expect(date.toString(), v['date']);
      expect(date.adjusted, v['adjusted']);
      expect(date.number, v['number']);
    }
    for (final s in vectors['invalidDates']) {
      expect(() => CivilDate.iso(s), throwsFormatException, reason: s);
    }
    for (final y in vectors['leap']) {
      expect(CivilDate(y, 2, 29).number, annual(y));
    }
    for (final y in vectors['common']) {
      expect(() => CivilDate(y, 2, 29), throwsFormatException);
    }
    for (var y = 1; y <= 9999; y++) {
      expect(CivilDate(y, 2, 3).number, calculateDigits('${y - 1}'));
      expect(CivilDate(y, 2, 4).number, calculateDigits('$y'));
      expect(annual(y - 9 * 1000000000), annual(y + 9 * 222222222));
      expect(CivilDate(y, 12, 31).weekday, DateTime.utc(y, 12, 31).weekday - 1);
    }
  });

  test(
    'property samples against BigInt, inclusive pages in both directions',
    () {
      final random = Random(303);
      String sample() =>
          (random.nextBool() ? '-' : '+') +
          List.generate(
            1 + random.nextInt(300),
            (_) => random.nextInt(10),
          ).join();
      for (var i = 0; i < 500; i++) {
        final a = Year(sample()), b = Year(sample());
        final expected =
            BigInt.parse(a.text) + BigInt.from(9) * BigInt.parse(b.text);
        expect(a.repeat(b).text, expected.toString());
        expect(a.repeat(b).number, a.number);
        expect(
          a.number,
          1 + ((BigInt.one - expected) % BigInt.from(9)).toInt(),
        );
      }
      for (final (start, end) in [('-200', '300'), ('55', '-88'), ('0', '0')]) {
        final a = Year(start), b = Year(end);
        final full = a.through(b).toList();
        expect(full.first, a);
        expect(full.last, b);
        for (var n = 1; n <= 9; n++) {
          expect(a.through(b, filter: n), full.where((y) => y.number == n));
        }
      }
      expect(
        Year(
          '-9',
        ).through(Year('9' * 10000), filter: 8).take(2).map((x) => x.text),
        ['-6', '3'],
      );
      expect(Year('-0').cycle, ['-18', '-9', '0', '9', '18']);
    },
  );

  test('eight distinct squares, distributions and pairs', () {
    final source = jsonDecode(
      File('../shared/lo_shu_data/mathematics.json').readAsStringSync(),
    );
    final square = Square(
      (source['square'] as List)
          .expand((row) => (row as List).cast<int>())
          .toList(),
    );
    expect(square.cells, [4, 9, 2, 3, 5, 7, 8, 1, 6]);
    final variants = {
      for (var i = 0; i < 8; i++) square.transform(i).cells.join(),
    };
    expect(variants.length, 8);
    for (var i = 0; i < 8; i++) {
      final s = square.transform(i);
      expect(s.total, 45);
      expect(s.mean, 5);
      expect(s.cells[4], 5);
      expect(s.lines.map(Square.sum), everyElement(15));
      expect(s.pairs.map(Square.sum), everyElement(10));
      expect(s.pairs.last, [5, 5]);
    }
    final group = [
      for (final y in [2001, 1992, 2007]) Person(CivilDate(y, 6, 1)),
    ];
    final numbers = group.map((p) => p.number).toList();
    expect(counts(numbers), {8: 2, 2: 1});
    expect(Square.sum(numbers), 18);
    expect(reduceDigits('18'), 9);
    final pair = Pair(group.first, group.last, square);
    expect(pair.opposite, isTrue);
    expect(pair.sharedLines, [7]);
    expect(Pair(group.first, group[1], square).cycles, 1);
    expect(source['elements'], {
      'water': [1],
      'earth': [2, 5, 8],
      'wood': [3, 4],
      'metal': [6, 7],
      'fire': [9],
    });
  });
}
