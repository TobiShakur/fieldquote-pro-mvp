import '../../../../core/errors/fieldquote_error.dart';

/// Typed errors emitted by the clients CRM domain and repository.
sealed class ClientsError implements FieldQuoteError {
  const ClientsError();
}

final class ClientValidationError extends ClientsError {
  const ClientValidationError(this.message);

  final String message;

  @override
  String get dialogTitle => 'Check client details';

  @override
  String get dialogText => message;
}

final class ClientDuplicateEmailError extends ClientsError {
  const ClientDuplicateEmailError(this.email);

  final String email;

  @override
  String get dialogTitle => 'Duplicate email';

  @override
  String get dialogText =>
      'A client with $email already exists in your directory.';
}

final class ClientNotFoundError extends ClientsError {
  const ClientNotFoundError(this.clientId);

  final String clientId;

  @override
  String get dialogTitle => 'Client not found';

  @override
  String get dialogText => 'This client record could not be located.';
}

final class ClientsUnexpectedError extends ClientsError {
  const ClientsUnexpectedError(this.detail);

  final String detail;

  @override
  String get dialogTitle => 'Directory error';

  @override
  String get dialogText => 'Could not update client records. Please try again.';
}
