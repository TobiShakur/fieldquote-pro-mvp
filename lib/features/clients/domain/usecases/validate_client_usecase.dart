import '../../../../core/utils/domain_bounds.dart';
import '../entities/client_entity.dart';
import '../errors/clients_error.dart';

/// Validates client fields and case-insensitive email uniqueness.
final class ValidateClientUseCase {
  const ValidateClientUseCase();

  void call({
    required ClientEntity candidate,
    required List<ClientEntity> existingClients,
    String? editingClientId,
  }) {
    final name = candidate.name.trim();
    final email = candidate.email.trim();
    final phone = candidate.phone.trim();
    final address = candidate.propertyAddress.trim();

    if (name.isEmpty || name.length > DomainBounds.maxShortTextLength) {
      throw const ClientValidationError(
        'Enter a client or company name (up to 120 characters) before saving.',
      );
    }
    if (!DomainBounds.isValidEmail(email)) {
      throw const ClientValidationError(
        'Enter a valid email address for this client.',
      );
    }
    if (phone.isEmpty || phone.length > DomainBounds.maxShortTextLength) {
      throw const ClientValidationError(
        'Enter a phone number so technicians can reach the site contact.',
      );
    }
    if (address.isEmpty || address.length > DomainBounds.maxShortTextLength * 2) {
      throw const ClientValidationError(
        'Enter a primary property or service address.',
      );
    }
    if (candidate.notes.trim().length > DomainBounds.maxLongTextLength) {
      throw const ClientValidationError(
        'Site notes must be 2,000 characters or fewer.',
      );
    }

    final normalizedEmail = email.toLowerCase();
    final hasDuplicate = existingClients.any(
      (existing) =>
          existing.id != editingClientId &&
          existing.email.trim().toLowerCase() == normalizedEmail,
    );
    if (hasDuplicate) {
      throw ClientDuplicateEmailError(email);
    }
  }
}
