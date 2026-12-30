import 'package:fieldquote_pro_mvp/features/clients/domain/entities/client_entity.dart';
import 'package:fieldquote_pro_mvp/features/clients/domain/entities/client_segment.dart';
import 'package:fieldquote_pro_mvp/features/clients/domain/errors/clients_error.dart';
import 'package:fieldquote_pro_mvp/features/clients/domain/usecases/validate_client_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const validator = ValidateClientUseCase();
  final now = DateTime(2028, 1, 1);

  ClientEntity makeClient({
    String id = 'c-new',
    String name = 'Summit HVAC',
    String email = 'ops@summit.com',
    String phone = '(512) 555-0100',
    String address = '100 Main St',
  }) => ClientEntity(
    id: id,
    name: name,
    segment: ClientSegment.commercial,
    contactName: 'Sam',
    email: email,
    phone: phone,
    propertyAddress: address,
    notes: '',
    createdAt: now,
  );

  test('accepts valid client and allows keeping own email during edit', () {
    final existing = [makeClient(id: 'c-1', email: 'ops@summit.com')];
    expect(
      () => validator(
        candidate: makeClient(id: 'c-1', email: 'OPS@summit.com'),
        existingClients: existing,
        editingClientId: 'c-1',
      ),
      returnsNormally,
    );
  });

  test('rejects blank required fields and malformed email', () {
    expect(
      () => validator(candidate: makeClient(name: ' '), existingClients: const []),
      throwsA(isA<ClientValidationError>()),
    );
    expect(
      () => validator(candidate: makeClient(email: 'invalid-email'), existingClients: const []),
      throwsA(isA<ClientValidationError>()),
    );
    expect(
      () => validator(candidate: makeClient(phone: ''), existingClients: const []),
      throwsA(isA<ClientValidationError>()),
    );
    expect(
      () => validator(candidate: makeClient(address: ''), existingClients: const []),
      throwsA(isA<ClientValidationError>()),
    );
  });

  test('rejects case-insensitive duplicate email for different client', () {
    final existing = [makeClient(id: 'c-1', email: 'ops@summit.com')];
    expect(
      () => validator(
        candidate: makeClient(id: 'c-2', email: 'OPS@SUMMIT.COM'),
        existingClients: existing,
      ),
      throwsA(isA<ClientDuplicateEmailError>()),
    );
  });
}
