// Run from the repository with python scripts/benchmark.py.
import 'dart:convert';
import 'dart:io';
import 'package:lo_shu_calculator/mathematics/annual.dart';

void main() {
  final input = '-${'1234567890' * 100000}';
  final durations = <int>[];
  for (var trial = 0; trial < 9; trial++) {
    final timer = Stopwatch()..start();
    final value = calculateYear(input);
    timer.stop();
    if (value != 2) throw StateError('Wrong million-digit result.');
    if (trial > 1) durations.add(timer.elapsedMicroseconds);
  }
  if (calculateDigits(input) != 2) throw StateError('Digit method mismatch.');
  durations.sort();
  stdout.writeln(
    jsonEncode({
      'runtime': 'Dart VM ${Platform.version.split(' ').first} JIT',
      'median_microseconds': durations[3],
      'samples_microseconds': durations,
    }),
  );
}
