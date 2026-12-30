import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../domain/entities/client_entity.dart';
import '../../domain/entities/client_segment.dart';

/// Actions accepted by [ClientsBloc].
@immutable
sealed class ClientsAction extends Equatable {
  const ClientsAction();

  @override
  List<Object?> get props => const <Object?>[];
}

final class LoadClientsAction extends ClientsAction {
  const LoadClientsAction();
}

final class UpdateClientSearchAction extends ClientsAction {
  const UpdateClientSearchAction(this.query);
  final String query;

  @override
  List<Object?> get props => <Object?>[query];
}

final class SelectClientSegmentAction extends ClientsAction {
  const SelectClientSegmentAction(this.segment);
  final ClientSegment? segment;

  @override
  List<Object?> get props => <Object?>[segment];
}

final class SaveClientAction extends ClientsAction {
  const SaveClientAction(this.client);
  final ClientEntity client;

  @override
  List<Object?> get props => <Object?>[client];
}

final class LoadClientHistoryAction extends ClientsAction {
  const LoadClientHistoryAction(this.clientId);
  final String clientId;

  @override
  List<Object?> get props => <Object?>[clientId];
}

final class ClearClientsErrorAction extends ClientsAction {
  const ClearClientsErrorAction();
}

final class ClearClientsToastAction extends ClientsAction {
  const ClearClientsToastAction();
}

final class ClearLastSavedClientAction extends ClientsAction {
  const ClearLastSavedClientAction();
}

final class ClientsExternalChangeAction extends ClientsAction {
  const ClientsExternalChangeAction();
}
