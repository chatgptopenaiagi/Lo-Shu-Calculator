// Deliberately standalone. This runs on the Dart VM without a desktop engine.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:lo_shu_calculator/mathematics/annual.dart';

void main(List<String> args) {
  final dst = File(args.single).openSync(mode: FileMode.write);
  final buf = Uint8List(366 * 4);
  var count = 0;
  try {
    for (var y = 1; y <= 9999; y++) {
      var index = 0;
      final earlier = calculateDigits('${y - 1}');
      final current = calculateDigits('$y');
      for (var m = 1; m <= 12; m++) {
        for (var d = 1; d <= monthDays(y, m); d++) {
          final date = CivilDate(y, m, d);
          if (date.number != (date.adjusted == y ? current : earlier)) {
            throw StateError('$date');
          }
          buf[index++] = date.adjusted >> 8;
          buf[index++] = date.adjusted & 255;
          buf[index++] = date.number;
          buf[index++] = date.weekday;
          count++;
        }
      }
      dst.writeFromSync(buf, 0, index);
    }
  } finally {
    dst.closeSync();
  }
  stdout.writeln(count);
  stdin.transform(utf8.decoder).transform(const LineSplitter()).listen((line) {
    final pair = line.split(' ');
    final y = Year(pair[0]), k = Year(pair[1]);
    final shifted = y.repeat(k);
    stdout.writeln(
      '${y.number} ${calculateDigits(pair[0])} $shifted ${shifted.number} ${calculateDigits(shifted.text)}',
    );
  });
}
