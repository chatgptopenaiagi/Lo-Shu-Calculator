import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:printing/printing.dart';

import '../core/catalog.dart';
import '../mathematics/annual.dart';
import '../mathematics/square.dart';
import '../reports/report.dart';

/// Explicit desktop smoke test. Never inspects, saves or transmits user data.
/// Each phase has its own exit code for windowed executables without stdout.
Future<Never> verifyDesktop(Catalog catalog, Widget app) async {
  var code = 10;
  var frameworkError = false;
  FlutterError.onError = (_) {
    frameworkError = true;
  };
  try {
    runApp(IgnorePointer(child: ExcludeFocus(child: app)));
    await WidgetsBinding.instance.waitUntilFirstFrameRasterized.timeout(
      const Duration(minutes: 4),
    );
    code = 11;
    for (final name in [
      logoPath,
      for (var n = 1; n <= 9; n++) illustration(n),
    ]) {
      final image = await ui.instantiateImageCodec(
        await Report.bytes(name),
        targetWidth: 80,
      );
      final frame = await image.getNextFrame();
      frame.image.dispose();
      image.dispose();
    }
    code = 12;
    final person = Person(CivilDate(2001, 2, 3));
    if (person.number != 9 ||
        person.date.adjusted != 2000 ||
        calculateYear('-1') != 3 ||
        catalog.square.total != 45 ||
        catalog.locales.length != 3) {
      exit(code);
    }
    code = 13;
    for (final t in catalog.locales.values) {
      for (var n = 1; n <= 9; n++) {
        if (t.name(n).isEmpty ||
            t.sections.any((k) => t.section(n, k).isEmpty)) {
          exit(code);
        }
      }
    }
    final report = Report(catalog, catalog.locales['ro']!, person);
    for (final (i, ext) in Report.formats.indexed) {
      code = 20 + i;
      final data = await report.export(ext);
      if (data.isEmpty) exit(code);
      if (ext == 'pdf') {
        code = 30;
        final page = await Printing.raster(
          data,
          pages: [0],
          dpi: 40,
        ).first.timeout(const Duration(minutes: 2));
        if (page.width < 300 || page.height < 400 || page.pixels.isEmpty) {
          exit(code);
        }
      }
    }
    if (frameworkError) exit(40);
    exit(0);
  } catch (_) {
    exit(code);
  }
}
