import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import '../utils/filename_sanitizer.dart';
import 'pdf_downloader.dart';

/// Triggers a browser `.pdf` download via `package:web` Blob + ObjectURL APIs.
Future<PdfDownloadResult> downloadPdfBytes({
  required Uint8List bytes,
  required String fileName,
}) async {
  final safeFileName = sanitizePdfDownloadFilename(fileName);
  String? objectUrl;
  try {
    final jsBytes = bytes.toJS;
    final parts = <JSAny>[jsBytes].toJS;
    final blob = web.Blob(parts, web.BlobPropertyBag(type: 'application/pdf'));
    objectUrl = web.URL.createObjectURL(blob);

    final anchor = web.document.createElement('a') as web.HTMLAnchorElement
      ..href = objectUrl
      ..download = safeFileName
      ..style.display = 'none';

    web.document.body?.appendChild(anchor);
    anchor.click();
    anchor.remove();

    final urlToRevoke = objectUrl;
    unawaited(
      Future<void>.delayed(const Duration(seconds: 2), () {
        try {
          web.URL.revokeObjectURL(urlToRevoke);
        } on Object {
          // Ignore revocation failures if document already unloaded.
        }
      }),
    );

    return PdfDownloadSuccess(safeFileName);
  } on Object {
    if (objectUrl != null) {
      try {
        web.URL.revokeObjectURL(objectUrl);
      } on Object {
        // Ignore cleanup failure.
      }
    }
    return const PdfDownloadFailure('Unable to trigger browser file download.');
  }
}
