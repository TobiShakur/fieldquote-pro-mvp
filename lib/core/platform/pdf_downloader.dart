import 'dart:typed_data';

import 'pdf_downloader_stub.dart'
    if (dart.library.js_interop) 'pdf_downloader_web.dart';

/// Result returned when attempting to download generated PDF bytes.
sealed class PdfDownloadResult {
  const PdfDownloadResult();
}

final class PdfDownloadSuccess extends PdfDownloadResult {
  const PdfDownloadSuccess(this.fileName);
  final String fileName;
}

final class PdfDownloadUnsupported extends PdfDownloadResult {
  const PdfDownloadUnsupported();
}

final class PdfDownloadFailure extends PdfDownloadResult {
  const PdfDownloadFailure(this.message);
  final String message;
}

/// Abstract downloader injected into `QuotesBloc` for testability with mocktail.
abstract interface class PdfDownloader {
  Future<PdfDownloadResult> download({
    required Uint8List bytes,
    required String fileName,
  });
}

/// Default platform-aware downloader delegating to conditional imports.
final class PlatformPdfDownloader implements PdfDownloader {
  const PlatformPdfDownloader();

  @override
  Future<PdfDownloadResult> download({
    required Uint8List bytes,
    required String fileName,
  }) => downloadPdfBytes(bytes: bytes, fileName: fileName);
}
