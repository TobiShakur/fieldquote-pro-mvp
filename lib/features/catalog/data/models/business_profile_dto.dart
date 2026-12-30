import '../../../../core/utils/domain_bounds.dart';
import '../../domain/entities/business_profile_entity.dart';

/// Null-safe DTO for [BusinessProfileEntity].
final class BusinessProfileDto {
  const BusinessProfileDto({
    required this.companyName,
    required this.tradeTagline,
    required this.licenseNumber,
    required this.email,
    required this.phone,
    required this.address,
    required this.defaultTaxPercent,
    required this.defaultValidUntilDays,
    required this.paymentTerms,
    required this.targetMarginPercent,
  });

  factory BusinessProfileDto.fromMap(Map<String, dynamic> map) {
    return BusinessProfileDto(
      companyName: DomainBounds.safeString(
        map['companyName'],
        maxLength: DomainBounds.maxShortTextLength,
      ),
      tradeTagline: DomainBounds.safeString(
        map['tradeTagline'],
        maxLength: DomainBounds.maxShortTextLength,
      ),
      licenseNumber: DomainBounds.safeString(
        map['licenseNumber'],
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
      address: DomainBounds.safeString(
        map['address'],
        maxLength: DomainBounds.maxShortTextLength * 2,
      ),
      defaultTaxPercent: DomainBounds.safeFiniteDouble(
        map['defaultTaxPercent'],
        fallback: 8.25,
        min: 0.0,
        max: 50.0,
      ),
      defaultValidUntilDays: DomainBounds.safeClampedInt(
        map['defaultValidUntilDays'],
        fallback: 14,
        min: 1,
        max: 365,
      ),
      paymentTerms: DomainBounds.safeString(map['paymentTerms']),
      targetMarginPercent: DomainBounds.safeFiniteDouble(
        map['targetMarginPercent'],
        fallback: 35.0,
        min: 5.0,
        max: 90.0,
      ),
    );
  }

  factory BusinessProfileDto.fromEntity(BusinessProfileEntity entity) {
    return BusinessProfileDto(
      companyName: entity.companyName,
      tradeTagline: entity.tradeTagline,
      licenseNumber: entity.licenseNumber,
      email: entity.email,
      phone: entity.phone,
      address: entity.address,
      defaultTaxPercent: entity.defaultTaxPercent,
      defaultValidUntilDays: entity.defaultValidUntilDays,
      paymentTerms: entity.paymentTerms,
      targetMarginPercent: entity.targetMarginPercent,
    );
  }

  final String companyName;
  final String tradeTagline;
  final String licenseNumber;
  final String email;
  final String phone;
  final String address;
  final double defaultTaxPercent;
  final int defaultValidUntilDays;
  final String paymentTerms;
  final double targetMarginPercent;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'companyName': companyName,
    'tradeTagline': tradeTagline,
    'licenseNumber': licenseNumber,
    'email': email,
    'phone': phone,
    'address': address,
    'defaultTaxPercent': defaultTaxPercent,
    'defaultValidUntilDays': defaultValidUntilDays,
    'paymentTerms': paymentTerms,
    'targetMarginPercent': targetMarginPercent,
  };

  BusinessProfileEntity toEntity() => BusinessProfileEntity(
    companyName: companyName,
    tradeTagline: tradeTagline,
    licenseNumber: licenseNumber,
    email: email,
    phone: phone,
    address: address,
    defaultTaxPercent: defaultTaxPercent,
    defaultValidUntilDays: defaultValidUntilDays,
    paymentTerms: paymentTerms,
    targetMarginPercent: targetMarginPercent,
  );
}
