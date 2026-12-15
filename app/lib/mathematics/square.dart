import 'annual.dart';

typedef Grid = List<int>;

final class Square {
  Square(List<int> values) : cells = List.unmodifiable(values) {
    if (cells.length != 9 ||
        cells.toSet().length != 9 ||
        cells.any((v) => v < 1 || v > 9) ||
        cells[4] != 5 ||
        total != 45 ||
        mean != 5 ||
        lines.any((line) => sum(line) != 15) ||
        pairs.any((pair) => sum(pair) != 10)) {
      throw const FormatException('square');
    }
  }
  final Grid cells;
  static int sum(Iterable<int> entries) => entries.fold(0, (a, b) => a + b);
  static String equation(Grid values) =>
      '${values.join(' + ')} = ${sum(values)}';
  int get total => sum(cells);
  int get mean => total ~/ cells.length;
  int row(int n) => cells.indexOf(n) ~/ 3;
  int column(int n) => cells.indexOf(n) % 3;
  int opposite(int n) => cells[8 - cells.indexOf(n)];
  List<Grid> get pairs => [
    for (var n = 1; n <= 5; n++) [n, opposite(n)],
  ];
  List<Grid> get lines => [
    for (var i = 0; i < 9; i += 3) cells.sublist(i, i + 3),
    for (var i = 0; i < 3; i++) [cells[i], cells[i + 3], cells[i + 6]],
    [cells[0], cells[4], cells[8]],
    [cells[6], cells[4], cells[2]],
  ];

  Square transform(int variant) {
    RangeError.checkValueInInterval(variant, 0, 7);
    var result = cells;
    if (variant >= 4) {
      result = [for (var i = 0; i < 9; i++) cells[(i ~/ 3) * 3 + 2 - i % 3]];
    }
    for (var k = 0; k < variant % 4; k++) {
      result = [for (var i = 0; i < 9; i++) result[(2 - i % 3) * 3 + i ~/ 3]];
    }
    return Square(result);
  }
}

final class Person {
  const Person(this.date, [this.name = '']);
  final CivilDate date;
  final String name;
  int get number => date.number;
}

final class Pair {
  Pair(this.a, this.b, this.square);
  final Person a, b;
  final Square square;
  int get birthGap => (a.date.year - b.date.year).abs();
  int get adjustedGap => (a.date.adjusted - b.date.adjusted).abs();
  int get cycles => adjustedGap ~/ 9;
  int get remainder => adjustedGap % 9;
  bool get opposite => square.opposite(a.number) == b.number;
  List<int> get sharedLines => [
    for (final (i, line) in square.lines.indexed)
      if (line.contains(a.number) && line.contains(b.number)) i,
  ];
}

Map<T, int> counts<T>(Iterable<T> values) {
  final result = <T, int>{};
  for (final value in values) {
    result[value] = (result[value] ?? 0) + 1;
  }
  return result;
}
