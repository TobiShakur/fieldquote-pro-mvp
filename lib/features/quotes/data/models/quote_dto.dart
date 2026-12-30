import '../../../../core/utils/domain_bounds.dart';
import '../../domain/entities/quote_entity.dart';
import '../../domain/entities/quote_status.dart';
import '../../domain/entities/quote_totals_entity.dart';
import '../../domain/usecases/calculate_quote_totals_usecase.dart';
import 'quote_line_item_dto.dart';

/// Null-safe DTO for [QuoteEntity] that recomputes totals on hydration.
final class QuoteDto {
  const QuoteDto({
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
  });

  factory QuoteDto.fromMap(
    Map<String, dynamic> map, {
    DateTime? fallbackNow,
  }) {
    final now = fallbackNow ?? DateTime.now();
    final issuedAt = map['issuedAt'] is String
        ? DateTime.tryParse(map['issuedAt'] as String) ?? now
        : now;
    final updatedAt = map['updatedAt'] is String
        ? DateTime.tryParse(map['updatedAt'] as String) ?? issuedAt
        : issuedAt;
    final rawItems = map['items'] is List<dynamic>
        ? map['items'] as List<dynamic>
        : const <dynamic>[];
    final statusWire = map['status'] is String ? map['status'] as String : null;

    return QuoteDto(
      id: DomainBounds.safeString(
        map['id'],
        maxLength: DomainBounds.maxShortTextLength,
      ),
      quoteNumber: DomainBounds.safeString(
        map['quoteNumber'],
        fallback: 'FQ-0000',
        maxLength: 32,
      ),
      clientId: DomainBounds.safeString(
        map['clientId'],
        maxLength: DomainBounds.maxShortTextLength,
      ),
      clientName: DomainBounds.safeString(
        map['clientName'],
        maxLength: DomainBounds.maxShortTextLength,
      ),
      title: DomainBounds.safeString(
        map['title'],
        maxLength: DomainBounds.maxShortTextLength * 2,
      ),
      siteAddress: DomainBounds.safeString(
        map['siteAddress'],
        maxLength: DomainBounds.maxShortTextLength * 2,
      ),
      status: QuoteStatus.fromWire(statusWire),
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .take(DomainBounds.maxLineItems)
          .map(QuoteLineItemDto.fromMap)
          .toList(),
      discountPercent: DomainBounds.safeFiniteDouble(
        map['discountPercent'],
        fallback: 0.0,
        min: 0.0,
        max: 100.0,
      ),
      taxPercent: DomainBounds.safeFiniteDouble(
        map['taxPercent'],
        fallback: 8.25,
        min: 0.0,
        max: 50.0,
      ),
      validUntilDays: DomainBounds.safeClampedInt(
        map['validUntilDays'],
        fallback: 14,
        min: 1,
        max: 365,
      ),
      issuedAt: issuedAt,
      updatedAt: updatedAt,
      notes: DomainBounds.safeString(map['notes']),
      scheduledJobId: map['scheduledJobId'] is String
          ? DomainBounds.safeString(
              map['scheduledJobId'],
              maxLength: DomainBounds.maxShortTextLength,
            )
          : null,
    );
  }

  factory QuoteDto.fromEntity(QuoteEntity entity) {
    return QuoteDto(
      id: entity.id,
      quoteNumber: entity.quoteNumber,
      clientId: entity.clientId,
      clientName: entity.clientName,
      title: entity.title,
      siteAddress: entity.siteAddress,
      status: entity.status,
      items: entity.items.map(QuoteLineItemDto.fromEntity).toList(),
      discountPercent: entity.discountPercent,
      taxPercent: entity.taxPercent,
      validUntilDays: entity.validUntilDays,
      issuedAt: entity.issuedAt,
      updatedAt: entity.updatedAt,
      notes: entity.notes,
      scheduledJobId: entity.scheduledJobId,
    );
  }

  final String id;
  final String quoteNumber;
  final String clientId;
  final String clientName;
  final String title;
  final String siteAddress;
  final QuoteStatus status;
  final List<QuoteLineItemDto> items;
  final double discountPercent;
  final double taxPercent;
  final int validUntilDays;
  final DateTime issuedAt;
  final DateTime updatedAt;
  final String notes;
  final String? scheduledJobId;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'id': id,
    'quoteNumber': quoteNumber,
    'clientId': clientId,
    'clientName': clientName,
    'title': title,
    'siteAddress': siteAddress,
    'status': status.name,
    'items': items.map((item) => item.toMap()).toList(),
    'discountPercent': discountPercent,
    'taxPercent': taxPercent,
    'validUntilDays': validUntilDays,
    'issuedAt': issuedAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'notes': notes,
    'scheduledJobId': scheduledJobId,
  };

  QuoteEntity toEntity({
    CalculateQuoteTotalsUseCase calculator = const CalculateQuoteTotalsUseCase(),
  }) {
    final entityItems = items.map((item) => item.toEntity()).toList();
    final QuoteTotalsEntity totals = entityItems.isEmpty
        ? QuoteTotalsEntity.zero
        : calculator(
            items: entityItems,
            discountPercent: discountPercent,
            taxPercent: taxPercent,
          );
    return QuoteEntity(
      id: id,
      quoteNumber: quoteNumber,
      clientId: clientId,
      clientName: clientName,
      title: title,
      siteAddress: siteAddress,
      status: status,
      items: entityItems,
      discountPercent: discountPercent,
      taxPercent: taxPercent,
      validUntilDays: validUntilDays,
      issuedAt: issuedAt,
      updatedAt: updatedAt,
      notes: notes,
      scheduledJobId: scheduledJobId,
      totals: totals,
    );
  }
}
