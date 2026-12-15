import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';

/// User-initiated exports only. The Android Storage Access Framework grants
/// access to one URI and requires no storage permission.
abstract final class ReportFiles {
  static const _platform = MethodChannel('lo_shu/files');
  static const _types = {
    'pdf': 'application/pdf',
    'html': 'text/html',
    'txt': 'text/plain',
    'docx':
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'csv': 'text/csv',
    'json': 'application/json',
  };

  static Future<bool> save(
    Uint8List bytes,
    String format, {
    String base = 'Lo-Shu',
  }) async {
    final name = '$base.$format';
    if (Platform.isAndroid) {
      return await _platform.invokeMethod<bool>('save', {
            'bytes': bytes,
            'name': name,
            'mime': _types[format]!,
          }) ??
          false;
    }
    final choice = await getSaveLocation(
      suggestedName: name,
      acceptedTypeGroups: [
        XTypeGroup(label: format.toUpperCase(), extensions: [format]),
      ],
    );
    if (choice == null) return false;
    await File(choice.path).writeAsBytes(bytes, flush: true);
    return true;
  }

  static Future<void> share(Uint8List pdf) async {
    if (!Platform.isAndroid) throw UnsupportedError('Android');
    await _platform.invokeMethod('share', {'bytes': pdf});
  }

  static Future<void> clearShares() async {
    if (Platform.isAndroid) {
      await _platform.invokeMethod<void>('clear');
    }
  }
}
