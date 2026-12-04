import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;

/// Flutter-bound helper for saving temporary export files and loading offline PDF fonts.
abstract final class ExportPlatformHelper {
  static Future<pw.ThemeData> loadOfflinePdfTheme() async {
    try {
      final latinBytes = await rootBundle.load(
        'assets/fonts/NotoSans-Regular.ttf',
      );
      final devanagariBytes = await rootBundle.load(
        'assets/fonts/NotoSansDevanagari-Regular.ttf',
      );
      final base = pw.Font.ttf(latinBytes);
      final devanagari = pw.Font.ttf(devanagariBytes);
      return pw.ThemeData.withFont(
        base: base,
        bold: base,
        fontFallback: <pw.Font>[devanagari],
      );
    } catch (_) {
      return pw.ThemeData.base();
    }
  }

  static Future<File> saveTempFile(Uint8List bytes, String filename) async {
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, filename));
    return file.writeAsBytes(bytes, flush: true);
  }
}
