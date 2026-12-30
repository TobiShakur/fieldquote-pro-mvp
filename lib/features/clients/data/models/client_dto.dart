import '../../../../core/utils/domain_bounds.dart';
import '../../domain/entities/client_entity.dart';
import '../../domain/entities/client_segment.dart';

/// Null-safe DTO for [ClientEntity].
final class ClientDto {
  const ClientDto({
    required this.id,
    required this.name,
    required this.segment,
    required this.contactName,
    required this.email,
    required this.phone,
    required this.propertyAddress,
    required this.notes,
    required this.createdAt,
  });

  factory ClientDto.fromMap(
    Map<String, dynamic> map, {
    DateTime? fallbackNow,
  }) {
    final now = fallbackNow ?? DateTime.now();
    final segmentWire =
        map['segment'] is String ? map['segment'] as String : null;
    return ClientDto(
      id: DomainBounds.safeString(
        map['id'],
        maxLength: DomainBounds.maxShortTextLength,
      ),
      name: DomainBounds.safeString(
        map['name'],
        maxLength: DomainBounds.maxShortTextLength,
      ),
      segment: ClientSegment.fromWire(segmentWire),
      contactName: DomainBounds.safeString(
        map['contactName'],
        maxLength: DomainBounds.maxShortTextLength,
      ),
      email: DomainBounds.safeString(
        map['email'],
        maxLength: DomainBounds.maxEmailLength,
      ),
      phone: DomainBounds.safeString(
        map['phone'],
        maxLength: DomainBounds.maxShortTextLength,
      ),
      propertyAddress: DomainBounds.safeString(
        map['propertyAddress'],
        maxLength: DomainBounds.maxShortTextLength * 2,
      ),
      notes: DomainBounds.safeString(map['notes']),
      createdAt: map['createdAt'] is String
          ? DateTime.tryParse(map['createdAt'] as String) ?? now
          : now,
    );
  }

  factory ClientDto.fromEntity(ClientEntity entity) {
    return ClientDto(
      id: entity.id,
      name: entity.name,
      segment: entity.segment,
      contactName: entity.contactName,
      email: entity.email,
      phone: entity.phone,
      propertyAddress: entity.propertyAddress,
      notes: entity.notes,
      createdAt: entity.createdAt,
    );
  }

  final String id;
  final String name;
  final ClientSegment segment;
  final String contactName;
  final String email;
  final String phone;
  final String propertyAddress;
  final String notes;
  final DateTime createdAt;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'id': id,
    'name': name,
    'segment': segment.name,
    'contactName': contactName,
    'email': email,
    'phone': phone,
    'propertyAddress': propertyAddress,
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
  };

  ClientEntity toEntity() => ClientEntity(
    id: id,
    name: name,
    segment: segment,
    contactName: contactName,
    email: email,
    phone: phone,
    propertyAddress: propertyAddress,
    notes: notes,
    createdAt: createdAt,
  );
}
