import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../domain/errors/clients_error.dart';
import '../../domain/repositories/clients_repository.dart';
import 'clients_actions.dart';
import 'clients_state.dart';

/// Pure-Dart BLoC driving the CRM client directory, search, and edits.
final class ClientsBloc extends Bloc<ClientsAction, ClientsState> {
  ClientsBloc({
    required this._repository,
    bool subscribeToChanges = true,
  }) : super(const ClientsState()) {
    on<LoadClientsAction>(_onLoadClients);
    on<ClientsExternalChangeAction>(_onExternalChange);
    on<UpdateClientSearchAction>(_onSearch);
    on<SelectClientSegmentAction>(_onFilterSegment);
    on<SaveClientAction>(_onSaveClient);
    on<LoadClientHistoryAction>(_onLoadHistory);
    on<ClearClientsErrorAction>(_onClearError);
    on<ClearClientsToastAction>(_onClearToast);
    on<ClearLastSavedClientAction>(_onClearLastSavedClient);

    if (subscribeToChanges) {
      _changesSub = _repository.watchChanges().listen((_) {
        if (!isClosed) {
          add(const ClientsExternalChangeAction());
        }
      });
    }
  }

  final ClientsRepository _repository;
  StreamSubscription<void>? _changesSub;

  Future<void> _onLoadClients(
    LoadClientsAction event,
    Emitter<ClientsState> emit,
  ) async {
    if (state.clients.isEmpty) {
      emit(state.copyWith(isLoading: true, error: null));
    }
    try {
      final summaries = await _repository.fetchClientSummaries();
      emit(state.copyWith(clients: summaries, isLoading: false, error: null));
    } on ClientsError catch (error) {
      emit(state.copyWith(isLoading: false, error: error));
    } on Object {
      emit(
        state.copyWith(
          isLoading: false,
          error: const ClientsUnexpectedError('load_failed'),
        ),
      );
    }
  }

  Future<void> _onExternalChange(
    ClientsExternalChangeAction event,
    Emitter<ClientsState> emit,
  ) async {
    try {
      final summaries = await _repository.fetchClientSummaries();
      final historyClientId = state.selectedHistory?.clientId;
      ClientHistorySnapshot? updatedHistory = state.selectedHistory;
      if (historyClientId != null) {
        final history = await _repository.fetchClientHistory(historyClientId);
        updatedHistory = ClientHistorySnapshot(
          clientId: historyClientId,
          quotes: history.quotes,
          jobs: history.jobs,
        );
      }
      emit(
        state.copyWith(
          clients: summaries,
          selectedHistory: updatedHistory,
          isLoading: false,
        ),
      );
    } on ClientsError catch (error) {
      emit(state.copyWith(error: error));
    } on Object {
      emit(
        state.copyWith(error: const ClientsUnexpectedError('refresh_failed')),
      );
    }
  }

  void _onSearch(
    UpdateClientSearchAction event,
    Emitter<ClientsState> emit,
  ) {
    emit(state.copyWith(searchQuery: event.query));
  }

  void _onFilterSegment(
    SelectClientSegmentAction event,
    Emitter<ClientsState> emit,
  ) {
    emit(state.copyWith(activeSegment: event.segment));
  }

  Future<void> _onSaveClient(
    SaveClientAction event,
    Emitter<ClientsState> emit,
  ) async {
    if (state.isSaving) return;
    emit(state.copyWith(isSaving: true, lastSavedClient: null, error: null));
    try {
      final saved = await _repository.saveClient(event.client);
      final summaries = await _repository.fetchClientSummaries();
      emit(
        state.copyWith(
          clients: summaries,
          isSaving: false,
          lastSavedClient: saved,
          feedbackMessage: 'Saved ${saved.name}.',
          error: null,
        ),
      );
    } on ClientsError catch (error) {
      emit(state.copyWith(isSaving: false, error: error));
    } on Object {
      emit(
        state.copyWith(
          isSaving: false,
          error: const ClientsUnexpectedError('save_failed'),
        ),
      );
    }
  }

  Future<void> _onLoadHistory(
    LoadClientHistoryAction event,
    Emitter<ClientsState> emit,
  ) async {
    try {
      final history = await _repository.fetchClientHistory(event.clientId);
      emit(
        state.copyWith(
          selectedHistory: ClientHistorySnapshot(
            clientId: event.clientId,
            quotes: history.quotes,
            jobs: history.jobs,
          ),
          error: null,
        ),
      );
    } on ClientsError catch (error) {
      emit(state.copyWith(error: error));
    } on Object {
      emit(
        state.copyWith(error: const ClientsUnexpectedError('history_failed')),
      );
    }
  }

  void _onClearError(
    ClearClientsErrorAction event,
    Emitter<ClientsState> emit,
  ) {
    emit(state.copyWith(error: null));
  }

  void _onClearToast(
    ClearClientsToastAction event,
    Emitter<ClientsState> emit,
  ) {
    emit(state.copyWith(feedbackMessage: null));
  }

  void _onClearLastSavedClient(
    ClearLastSavedClientAction event,
    Emitter<ClientsState> emit,
  ) {
    emit(state.copyWith(lastSavedClient: null));
  }

  @override
  Future<void> close() async {
    await _changesSub?.cancel();
    return super.close();
  }
}
