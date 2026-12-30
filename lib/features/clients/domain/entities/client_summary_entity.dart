import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'client_entity.dart';

/// Client paired with live-computed billing and linked record counts.
@immutable
final class ClientSummaryEntity extends Equatable {
  const ClientSummaryEntity({
    required this.client,
    required this.lifetimeBilled,
    required this.linkedQuotesCount,
    required this.linkedJobsCount,
  });

  final ClientEntity client;
  final double lifetimeBilled;
  final int linkedQuotesCount;
  final int linkedJobsCount;

  @override
  List<Object?> get props => <Object?>[
    client,
    lifetimeBilled,
    linkedQuotesCount,
    linkedJobsCount,
  ];
}
