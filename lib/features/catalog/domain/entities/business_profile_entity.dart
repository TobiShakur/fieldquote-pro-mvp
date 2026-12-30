import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// Contractor company identity and estimating defaults synced live to PDFs.
@immutable
final class BusinessProfileEntity extends Equatable {
  const BusinessProfileEntity({
    required this.companyName,
    required this.tradeTagline,
    required this.licenseNumber,
    required this.email,
    required this.phone,
    required this.address,
    required this.defaultTaxPercent,
    required this.defaultValidUntilDays,
    required this.paymentTerms,
    this.targetMarginPercent = 35.0,
  });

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

  BusinessProfileEntity copyWith({
    String? companyName,
    String? tradeTagline,
    String? licenseNumber,
    String? email,
    String? phone,
    String? address,
    double? defaultTaxPercent,
    int? defaultValidUntilDays,
    String? paymentTerms,
    double? targetMarginPercent,
  }) {
    return BusinessProfileEntity(
      companyName: companyName ?? this.companyName,
      tradeTagline: tradeTagline ?? this.tradeTagline,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      defaultTaxPercent: defaultTaxPercent ?? this.defaultTaxPercent,
      defaultValidUntilDays:
          defaultValidUntilDays ?? this.defaultValidUntilDays,
      paymentTerms: paymentTerms ?? this.paymentTerms,
      targetMarginPercent: targetMarginPercent ?? this.targetMarginPercent,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    companyName,
    tradeTagline,
    licenseNumber,
    email,
    phone,
    address,
    defaultTaxPercent,
    defaultValidUntilDays,
    paymentTerms,
    targetMarginPercent,
  ];
}
