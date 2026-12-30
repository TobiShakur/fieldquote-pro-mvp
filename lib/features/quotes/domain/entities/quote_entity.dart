import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'quote_line_item_entity.dart';
import 'quote_status.dart';
import 'quote_totals_entity.dart';

/// Numbered commercial quote entity (`FQ-XXXX`).
@immutable
final class QuoteEntity extends Equatable {
  const QuoteEntity({
    required this.id,
    required this.quoteNumber,
    required this.clientId,
    required this.clientName,
    required this.title,
    required this.siteAddress,
    required this.status,
    required this.items,
    required this.discountPercent,
    required this.taxPercent,
    required this.validUntilDays,
    required this.issuedAt,
    required this.updatedAt,
    required this.notes,
    this.scheduledJobId,
    required this.totals,
  });

  final String id;
  final String quoteNumber;
  final String clientId;
  final String clientName;
  final String title;
  final String siteAddress;
  final QuoteStatus status;
  final List<QuoteLineItemEntity> items;
  final double discountPercent;
  final double taxPercent;
  final int validUntilDays;
  final DateTime issuedAt;
  final DateTime updatedAt;
  final String notes;
  final String? scheduledJobId;
  final QuoteTotalsEntity totals;

  DateTime get validUntilDate => issuedAt.add(Duration(days: validUntilDays));

  bool get isEditable => status == QuoteStatus.draft;

  bool get canScheduleJob =>
      status == QuoteStatus.approved && scheduledJobId == null;

  bool isExpired(DateTime now) =>
      (status == QuoteStatus.draft || status == QuoteStatus.sent) &&
      now.isAfter(validUntilDate);

  @override
  List<Object?> get props => <Object?>[
    id,
    quoteNumber,
    clientId,
    clientName,
    title,
    siteAddress,
    status,
    items,
    discountPercent,
    taxPercent,
    validUntilDays,
    issuedAt,
    updatedAt,
    notes,
    scheduledJobId,
    totals,
  ];
}
