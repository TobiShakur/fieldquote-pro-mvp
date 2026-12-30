import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'client_segment.dart';

/// Residential or commercial client account stored in FieldQuote.
@immutable
final class ClientEntity extends Equatable {
  const ClientEntity({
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

  final String id;
  final String name;
  final ClientSegment segment;
  final String contactName;
  final String email;
  final String phone;
  final String propertyAddress;
  final String notes;
  final DateTime createdAt;

  String get initials {
    final words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return 'CL';
    if (words.length == 1) {
      final word = words.first;
      return word.length >= 2
          ? word.substring(0, 2).toUpperCase()
          : word.toUpperCase();
    }
    return '${words[0][0]}${words[1][0]}'.toUpperCase();
  }

  ClientEntity copyWith({
    String? id,
    String? name,
    ClientSegment? segment,
    String? contactName,
    String? email,
    String? phone,
    String? propertyAddress,
    String? notes,
    DateTime? createdAt,
  }) {
    return ClientEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      segment: segment ?? this.segment,
      contactName: contactName ?? this.contactName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      propertyAddress: propertyAddress ?? this.propertyAddress,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    segment,
    contactName,
    email,
    phone,
    propertyAddress,
    notes,
    createdAt,
  ];
}
