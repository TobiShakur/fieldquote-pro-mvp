import 'dart:typed_data';

import 'pdf_downloader.dart';

/// Non-web stub returning unsupported cleanly without crashing.
Future<PdfDownloadResult> downloadPdfBytes({
  required Uint8List bytes,
  required String fileName,
}) async {
  return const PdfDownloadUnsupported();
}
