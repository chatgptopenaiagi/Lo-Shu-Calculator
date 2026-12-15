/// Annual Nine Star Ki. Neither the integer engine nor the civil calendar
/// relies on local time, floating point or a platform-sized year.
library;

int _digit(int c) {
  if (c < 48 || c > 57) throw const FormatException('decimal');
  return c - 48;
}

int _start(String s) {
  if (s.isEmpty) throw const FormatException('empty');
  final offset = s[0] == '-' || s[0] == '+' ? 1 : 0;
  if (offset == s.length) throw const FormatException('sign');
  return offset;
}

/// Constant auxiliary space, including for a million-digit year.
int calculateYear(String text) {
  var remainder = 0;
  for (var i = _start(text); i < text.length; i++) {
    remainder = (remainder * 10 + _digit(text.codeUnitAt(i))) % 9;
  }
  if (text.startsWith('-')) remainder = -remainder;
  return 1 + (1 - remainder) % 9;
}

int annual(int year) => 1 + ((1 - year % 9) % 9);

int _sum(String text) {
  var total = 0;
  for (var i = _start(text); i < text.length; i++) {
    total += _digit(text.codeUnitAt(i));
  }
  return total;
}

int reduceDigits(String text) {
  var sum = _sum(text);
  while (sum > 9) {
    sum = _sum('$sum');
  }
  return text[0] == '-' ? -sum : sum;
}

int calculateDigits(String year) => reduceDigits('${11 - reduceDigits(year)}');

/// Signed, canonical ASCII decimals. Navigation never parses the full value
/// as a native integer, even on a JavaScript target.
final class Year implements Comparable<Year> {
  const Year._(this.text);
  final String text;
  bool get negative => text.startsWith('-');
  String get digits => negative ? text.substring(1) : text;
  int get number => calculateYear(text);

  factory Year(String s) {
    var first = s.length;
    for (var i = _start(s); i < s.length; i++) {
      if (_digit(s.codeUnitAt(i)) != 0 && first == s.length) first = i;
    }
    if (first == s.length) return const Year._('0');
    return Year._((s[0] == '-' ? '-' : '') + s.substring(first));
  }

  static int _compare(String a, String b) =>
      a.length != b.length ? a.length.compareTo(b.length) : a.compareTo(b);

  @override
  int compareTo(Year other) {
    if (negative != other.negative) return negative ? -1 : 1;
    return (negative ? -1 : 1) * _compare(digits, other.digits);
  }

  Year shift(int distance) => this + Year('$distance');
  Year repeat(Year k) => this + k.timesNine();

  Year timesNine() {
    final a = digits;
    final reversed = <int>[];
    var carry = 0;
    for (var i = a.length - 1; i >= 0; i--) {
      final v = (a.codeUnitAt(i) - 48) * 9 + carry;
      reversed.add(48 + v % 10);
      carry = v ~/ 10;
    }
    if (carry != 0) reversed.add(48 + carry);
    return Year._(
      (negative ? '-' : '') + String.fromCharCodes(reversed.reversed),
    );
  }

  Year operator +(Year other) {
    var a = digits, b = other.digits;
    var minus = negative;
    if (_compare(a, b) < 0) {
      (a, b) = (b, a);
      minus = other.negative;
    }
    final sign = negative == other.negative ? 1 : -1;
    var carry = 0;
    final reversed = <int>[];
    for (var i = a.length - 1, j = b.length - 1; i >= 0; i--, j--) {
      final v =
          a.codeUnitAt(i) -
          48 +
          carry +
          (j < 0 ? 0 : sign * (b.codeUnitAt(j) - 48));
      reversed.add(48 + v % 10);
      carry = v < 0 ? -1 : v ~/ 10;
    }
    if (carry == 1) reversed.add(49);
    while (reversed.length > 1 && reversed.last == 48) {
      reversed.removeLast();
    }
    final result = String.fromCharCodes(reversed.reversed);
    return Year._((minus && result != '0' ? '-' : '') + result);
  }

  /// Linear in results displayed. Unmatched years are skipped arithmetically.
  Iterable<Year> through(Year end, {int? filter}) sync* {
    final dir = compareTo(end) <= 0 ? 1 : -1;
    var value = this;
    if (filter != null) {
      RangeError.checkValueInInterval(filter, 1, 9);
      value = shift(((number - filter) * dir % 9) * dir);
    }
    while (value.compareTo(end) * dir <= 0) {
      yield value;
      value = value.shift(dir * (filter == null ? 1 : 9));
    }
  }

  List<String> get cycle => [for (var k = -2; k <= 2; k++) shift(9 * k).text];

  List<String> get steps {
    final rows = <String>[];
    String reduce(String s) {
      while (s.length > 1) {
        final total = _sum(s).toString();
        final addition = s.length > 64 ? 'Σ |Y|' : s.split('').join(' + ');
        rows.add('$addition = $total');
        s = total;
      }
      return s;
    }

    final root = reduce(digits);
    final signed = negative ? '(−$root)' : root;
    final difference = 11 - (negative ? -1 : 1) * int.parse(root);
    rows.add('11 − $signed = $difference');
    if (reduce('$difference') != '$number') {
      throw StateError('Independent annual methods disagree');
    }
    return rows;
  }

  String get modular => '1 + ((1 − ($text)) mod 9) = $number';
  @override
  String toString() => text;
  @override
  bool operator ==(Object other) => other is Year && other.text == text;
  @override
  int get hashCode => text.hashCode;
}

bool isLeap(int y) => y % 4 == 0 && (y % 100 != 0 || y % 400 == 0);

int monthDays(int y, int m) => switch (m) {
  2 => isLeap(y) ? 29 : 28,
  4 || 6 || 9 || 11 => 30,
  1 || 3 || 5 || 7 || 8 || 10 || 12 => 31,
  _ => throw const FormatException('month'),
};

final class CivilDate implements Comparable<CivilDate> {
  final int year;
  final int month;
  final int day;

  CivilDate(this.year, this.month, this.day) {
    if (year < 1 || year > 9999 || day < 1 || day > monthDays(year, month)) {
      throw const FormatException('date');
    }
  }
  factory CivilDate.iso(String s) {
    if (s.length != 10 || s[4] != '-' || s[7] != '-') {
      throw const FormatException('date');
    }
    return CivilDate.fields(
      s.substring(0, 4),
      s.substring(5, 7),
      s.substring(8),
    );
  }

  factory CivilDate.fields(String year, String month, String day) {
    int part(String value, int width) {
      if (value.isEmpty || value.length > width) {
        throw const FormatException('field');
      }
      var n = 0;
      for (final c in value.codeUnits) {
        n = n * 10 + _digit(c);
      }
      return n;
    }

    return CivilDate(part(year, 4), part(month, 2), part(day, 2));
  }

  factory CivilDate.today() {
    final now = DateTime.now();
    return CivilDate(now.year, now.month, now.day);
  }

  int get adjusted => month == 1 || month == 2 && day <= 3 ? year - 1 : year;
  int get number => annual(adjusted);
  Year get principalYear => Year('$adjusted');

  /// Monday = 0. Day 0001-01-01 began the proleptic Monday-based week.
  int get weekday {
    final y = year - 1;
    var count = y * 365 + y ~/ 4 - y ~/ 100 + y ~/ 400;
    for (var i = 1; i < month; i++) {
      count += monthDays(year, i);
    }
    return (count + day - 1) % 7;
  }

  @override
  int compareTo(CivilDate other) => (year * 10000 + month * 100 + day)
      .compareTo(other.year * 10000 + other.month * 100 + other.day);

  @override
  String toString() =>
      '${'$year'.padLeft(4, '0')}-${'$month'.padLeft(2, '0')}-${'$day'.padLeft(2, '0')}';
}
