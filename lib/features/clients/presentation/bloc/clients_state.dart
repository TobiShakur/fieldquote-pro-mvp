import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../quotes/domain/entities/quote_entity.dart';
import '../../../schedule/domain/entities/job_entity.dart';
import '../../domain/entities/client_entity.dart';
import '../../domain/entities/client_segment.dart';
import '../../domain/entities/client_summary_entity.dart';
import '../../domain/errors/clients_error.dart';

const Object _unset = Object();

/// Linked quotes and jobs displayed in the Client Detail sheet.
@immutable
final class ClientHistorySnapshot extends Equatable {
  const ClientHistorySnapshot({
    required this.clientId,
    required this.quotes,
    required this.jobs,
  });

  final String clientId;
  final List<QuoteEntity> quotes;
  final List<JobEntity> jobs;

  @override
  List<Object?> get props => <Object?>[clientId, quotes, jobs];
}

/// Immutable state emitted by [ClientsBloc].
@immutable
final class ClientsState extends Equatable {
  const ClientsState({
    this.clients = const <ClientSummaryEntity>[],
    this.searchQuery = '',
    this.activeSegment,
    this.isLoading = false,
    this.isSaving = false,
    this.lastSavedClient,
    this.selectedHistory,
    this.feedbackMessage,
    this.error,
  });

  final List<ClientSummaryEntity> clients;
  final String searchQuery;
  final ClientSegment? activeSegment;
  final bool isLoading;
  final bool isSaving;
  final ClientEntity? lastSavedClient;
  final ClientHistorySnapshot? selectedHistory;
  final String? feedbackMessage;
  final ClientsError? error;

  List<ClientSummaryEntity> get filteredClients {
    final normalized = searchQuery.trim().toLowerCase();
    return clients
        .where((summary) {
          final client = summary.client;
          final matchesSegment =
              activeSegment == null || client.segment == activeSegment;
          final matchesSearch = normalized.isEmpty ||
              client.name.toLowerCase().contains(normalized) ||
              client.contactName.toLowerCase().contains(normalized) ||
              client.email.toLowerCase().contains(normalized) ||
              client.phone.toLowerCase().contains(normalized) ||
              client.propertyAddress.toLowerCase().contains(normalized);
          return matchesSegment && matchesSearch;
        })
        .toList(growable: false);
  }

  ClientsState copyWith({
    List<ClientSummaryEntity>? clients,
    String? searchQuery,
    Object? activeSegment = _unset,
    bool? isLoading,
    bool? isSaving,
    Object? lastSavedClient = _unset,
    Object? selectedHistory = _unset,
    Object? feedbackMessage = _unset,
    Object? error = _unset,
  }) {
    return ClientsState(
      clients: clients ?? this.clients,
      searchQuery: searchQuery ?? this.searchQuery,
      activeSegment: identical(activeSegment, _unset)
          ? this.activeSegment
          : activeSegment as ClientSegment?,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      lastSavedClient: identical(lastSavedClient, _unset)
          ? this.lastSavedClient
          : lastSavedClient as ClientEntity?,
      selectedHistory: identical(selectedHistory, _unset)
          ? this.selectedHistory
          : selectedHistory as ClientHistorySnapshot?,
      feedbackMessage: identical(feedbackMessage, _unset)
          ? this.feedbackMessage
          : feedbackMessage as String?,
      error: identical(error, _unset) ? this.error : error as ClientsError?,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    clients,
    searchQuery,
    activeSegment,
    isLoading,
    isSaving,
    lastSavedClient,
    selectedHistory,
    feedbackMessage,
    error,
  ];
}
