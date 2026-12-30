import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// Output artifact wrapping binary `%PDF-` bytes and download metadata.
@immutable
final class PdfDocumentResult extends Equatable {
  const PdfDocumentResult({
    required this.bytes,
    required this.fileName,
    required this.pageCount,
  });

  final Uint8List bytes;
  final String fileName;
  final int pageCount;

  int get byteSize => bytes.length;

  String get formattedSize {
    if (byteSize < 1024) return '$byteSize B';
    return '${(byteSize / 1024).toStringAsFixed(1)} KB';
  }

  @override
  List<Object?> get props => <Object?>[fileName, pageCount, bytes.length];
}
