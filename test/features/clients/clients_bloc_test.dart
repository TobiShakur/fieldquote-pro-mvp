import 'package:bloc_test/bloc_test.dart';
import 'package:fieldquote_pro_mvp/core/data/fieldquote_store.dart';
import 'package:fieldquote_pro_mvp/features/clients/data/repositories/local_clients_repository.dart';
import 'package:fieldquote_pro_mvp/features/clients/domain/entities/client_entity.dart';
import 'package:fieldquote_pro_mvp/features/clients/domain/entities/client_segment.dart';
import 'package:fieldquote_pro_mvp/features/clients/domain/errors/clients_error.dart';
import 'package:fieldquote_pro_mvp/features/clients/presentation/bloc/clients_actions.dart';
import 'package:fieldquote_pro_mvp/features/clients/presentation/bloc/clients_bloc.dart';
import 'package:fieldquote_pro_mvp/features/clients/presentation/bloc/clients_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FieldQuoteStore store;

  setUp(() {
    store = FieldQuoteStore.seeded(clock: () => DateTime(2028, 6, 1, 9, 0));
  });

  tearDown(() async {
    await store.dispose();
  });

  blocTest<ClientsBloc, ClientsState>(
    'search + segment filter narrows directory and duplicate email emits error',
    build: () => ClientsBloc(repository: LocalClientsRepository(store: store)),
    act: (bloc) => bloc
      ..add(const LoadClientsAction())
      ..add(const SelectClientSegmentAction(ClientSegment.commercial))
      ..add(const UpdateClientSearchAction('Harborview'))
      ..add(
        SaveClientAction(
          ClientEntity(
            id: '',
            name: 'Duplicate Bistro',
            segment: ClientSegment.commercial,
            contactName: 'Test',
            email: 'FACILITIES@HARBORVIEWBISTRO.COM',
            phone: '(512) 555-0192',
            propertyAddress: '410 Pier Rd',
            notes: '',
            createdAt: DateTime(2028, 6, 1),
          ),
        ),
      ),
    verify: (bloc) {
      expect(bloc.state.filteredClients.length, 1);
      expect(
        bloc.state.filteredClients.first.client.name,
        'Harborview Bistro LLC',
      );
      expect(bloc.state.error, isA<ClientDuplicateEmailError>());
    },
  );

  blocTest<ClientsBloc, ClientsState>(
    'ClearLastSavedClientAction clears only lastSavedClient and preserves feedbackMessage',
    build: () => ClientsBloc(
      repository: LocalClientsRepository(store: store),
      subscribeToChanges: false,
    ),
    seed: () => ClientsState(
      lastSavedClient: store.clientById('cli-001')!.toEntity(),
      feedbackMessage: 'Saved Harborview Bistro LLC.',
    ),
    act: (bloc) => bloc
      ..add(const ClearLastSavedClientAction()),
    verify: (bloc) {
      expect(bloc.state.lastSavedClient, isNull);
      expect(bloc.state.feedbackMessage, 'Saved Harborview Bistro LLC.');
    },
  );
}
