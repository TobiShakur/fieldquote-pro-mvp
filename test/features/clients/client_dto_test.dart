import 'package:fieldquote_pro_mvp/features/clients/data/models/client_dto.dart';
import 'package:fieldquote_pro_mvp/features/clients/domain/entities/client_segment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ClientDto round-trips cleanly and falls back safely on unknown segment', () {
    final now = DateTime(2028, 2, 2, 12, 0);
    final fallback = ClientDto.fromMap(
      const {'segment': 'unknown'},
      fallbackNow: now,
    );
    expect(fallback.segment, ClientSegment.residential);
    expect(fallback.createdAt, now);

    final dto = ClientDto(
      id: 'cli-10',
      name: 'Bramwell Electric',
      segment: ClientSegment.commercial,
      contactName: 'Omar Haddad',
      email: 'omar@bramwell.com',
      phone: '(512) 555-0190',
      propertyAddress: '204 Oak Ave',
      notes: 'Main panel behind bay 2.',
      createdAt: now,
    );
    expect(ClientDto.fromMap(dto.toMap()).toEntity(), dto.toEntity());
  });
}
