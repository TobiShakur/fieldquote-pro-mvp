import '../../../../core/utils/domain_bounds.dart';
import '../entities/business_profile_entity.dart';
import '../errors/catalog_error.dart';

/// Validates contractor identity and default quoting bounds.
final class ValidateBusinessProfileUseCase {
  const ValidateBusinessProfileUseCase();

  void call(BusinessProfileEntity profile) {
    final name = profile.companyName.trim();
    if (name.isEmpty || name.length > DomainBounds.maxShortTextLength) {
      throw const BusinessProfileValidationError(
        'Enter your business name (up to 120 characters) for quote headers and PDFs.',
      );
    }
    if (!DomainBounds.isValidEmail(profile.email)) {
      throw const BusinessProfileValidationError(
        'Enter a valid business email address.',
      );
    }
    if (profile.paymentTerms.trim().length > DomainBounds.maxLongTextLength) {
      throw const BusinessProfileValidationError(
        'Payment terms must be 2,000 characters or fewer.',
      );
    }
    if (!DomainBounds.isFiniteInRange(
      profile.defaultTaxPercent,
      min: 0,
      max: 50,
    )) {
      throw const BusinessProfileValidationError(
        'Default tax rate must be between 0% and 50%.',
      );
    }
    if (profile.defaultValidUntilDays < 1 ||
        profile.defaultValidUntilDays > 365) {
      throw const BusinessProfileValidationError(
        'Default quote validity must be between 1 and 365 days.',
      );
    }
    if (!DomainBounds.isFiniteInRange(
      profile.targetMarginPercent,
      min: 5,
      max: 90,
    )) {
      throw const BusinessProfileValidationError(
        'Target margin must be between 5% and 90%.',
      );
    }
  }
}
