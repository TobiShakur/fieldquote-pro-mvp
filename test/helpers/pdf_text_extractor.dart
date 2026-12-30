import 'dart:io';
import 'dart:typed_data';

import 'package:fieldquote_pro_mvp/features/quotes/domain/usecases/generate_quote_pdf_usecase.dart';

/// Loads the bundled Inter & JetBrains Mono TTFs via `dart:io` for VM tests.
PdfFontBundle loadBundledTestPdfFonts() => PdfFontBundle(
  regular: Uint8List.fromList(
    File('assets/fonts/Inter-Regular.ttf').readAsBytesSync(),
  ),
  semiBold: Uint8List.fromList(
    File('assets/fonts/Inter-SemiBold.ttf').readAsBytesSync(),
  ),
  mono: Uint8List.fromList(
    File('assets/fonts/JetBrainsMono-Regular.ttf').readAsBytesSync(),
  ),
);

/// Extracts visible text from an uncompressed `package:pdf` byte buffer,
/// supporting both plain ASCII `[(...)]TJ` strings and Type0/CID `<HEX>TJ`
/// runs decoded through each font's own `ToUnicode` CMap.
String extractUncompressedPdfText(List<int> bytes) {
  final raw = String.fromCharCodes(bytes);

  // Parse object bodies by object number: "<N> 0 obj ... endobj".
  final objects = <int, String>{};
  for (final match in RegExp(r'(\d+)\s+0\s+obj\b([\s\S]*?)endobj').allMatches(raw)) {
    final objNum = int.tryParse(match.group(1)!);
    if (objNum != null) {
      objects[objNum] = match.group(2)!;
    }
  }

  // Parse ToUnicode CMaps for any object containing beginbfchar/endbfchar.
  final cmapByObj = <int, Map<String, int>>{};
  for (final entry in objects.entries) {
    final body = entry.value;
    if (!body.contains('beginbfchar')) continue;
    final map = <String, int>{};
    for (final block in RegExp(r'beginbfchar([\s\S]*?)endbfchar').allMatches(body)) {
      for (final pair
          in RegExp(r'<([0-9A-Fa-f]{4})>\s*<([0-9A-Fa-f]{4})>')
              .allMatches(block.group(1)!)) {
        final gid = pair.group(1)!.toUpperCase();
        final codePoint = int.parse(pair.group(2)!, radix: 16);
        map[gid] = codePoint;
      }
    }
    cmapByObj[entry.key] = map;
  }

  // Map font resource names (e.g. /F1) -> ToUnicode CMap.
  final fontNameToCmap = <String, Map<String, int>>{};
  for (final entry in objects.entries) {
    final body = entry.value;
    final toUniMatch = RegExp(r'/ToUnicode\s+(\d+)\s+0\s+R').firstMatch(body);
    if (toUniMatch == null) continue;
    final cmapObj = int.parse(toUniMatch.group(1)!);
    final cmap = cmapByObj[cmapObj];
    if (cmap == null) continue;
    final fontRefPattern = RegExp(r'/(\w+)\s+' + entry.key.toString() + r'\s+0\s+R');
    for (final objBody in objects.values) {
      for (final refMatch in fontRefPattern.allMatches(objBody)) {
        fontNameToCmap[refMatch.group(1)!] = cmap;
      }
    }
  }

  // Fallback for legacy Helvetica ASCII runs.
  final asciiMatches = RegExp(r'\[\(([^)]*)\)\]TJ').allMatches(raw);
  if (fontNameToCmap.isEmpty && asciiMatches.isNotEmpty) {
    return asciiMatches
        .map((m) => m.group(1)!.replaceAll(r'\(', '(').replaceAll(r'\)', ')'))
        .join(' ');
  }

  // Walk content streams tracking active font (/F1, /F2, ...).
  final buffer = StringBuffer();
  final tokenPattern = RegExp(
    r'/(\w+)\s+[\d.]+\s+Tf|\[<([0-9A-Fa-f]+)>\]TJ|\[\(([^)]*)\)\]TJ',
  );
  Map<String, int>? activeCmap;
  for (final match in tokenPattern.allMatches(raw)) {
    final fontName = match.group(1);
    final hex = match.group(2);
    final ascii = match.group(3);
    if (fontName != null) {
      activeCmap = fontNameToCmap[fontName];
    } else if (hex != null && activeCmap != null) {
      for (var i = 0; i + 4 <= hex.length; i += 4) {
        final gid = hex.substring(i, i + 4).toUpperCase();
        final cp = activeCmap[gid];
        if (cp != null && cp > 0) {
          buffer.writeCharCode(cp);
        }
      }
      buffer.write(' ');
    } else if (ascii != null) {
      buffer
        ..write(ascii.replaceAll(r'\(', '(').replaceAll(r'\)', ')'))
        ..write(' ');
    }
  }
  return buffer.toString();
}
