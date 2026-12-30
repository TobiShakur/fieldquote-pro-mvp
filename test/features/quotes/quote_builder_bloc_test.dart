import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:fieldquote_pro_mvp/core/data/fieldquote_store.dart';
import 'package:fieldquote_pro_mvp/features/catalog/data/repositories/local_catalog_repository.dart';
import 'package:fieldquote_pro_mvp/features/catalog/domain/entities/catalog_item_entity.dart';
import 'package:fieldquote_pro_mvp/features/clients/data/repositories/local_clients_repository.dart';
import 'package:fieldquote_pro_mvp/features/quotes/data/repositories/local_quotes_repository.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_entity.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_line_item_category.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_line_item_entity.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/errors/quotes_error.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/repositories/quotes_repository.dart';
import 'package:fieldquote_pro_mvp/features/quotes/presentation/bloc/quote_builder_actions.dart';
import 'package:fieldquote_pro_mvp/features/quotes/presentation/bloc/quote_builder_bloc.dart';
import 'package:fieldquote_pro_mvp/features/quotes/presentation/bloc/quote_builder_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockQuotesRepo extends Mock implements QuotesRepository {}

void main() {
  late FieldQuoteStore store;

  setUp(() {
    store = FieldQuoteStore.seeded(clock: () => DateTime(2028, 6, 1, 9, 0));
  });

  tearDown(() async {
    await store.dispose();
  });

  blocTest<QuoteBuilderBloc, QuoteBuilderState>(
    'inserting a CatalogItemEntity snapshots values and updates live margin math',
    build: () => QuoteBuilderBloc(
      quotesRepository: LocalQuotesRepository(store: store),
      clientsRepository: LocalClientsRepository(store: store),
      catalogRepository: LocalCatalogRepository(store: store),
    ),
    act: (bloc) async {
      bloc.add(const InitQuoteBuilderAction());
      await Future<void>.delayed(Duration.zero);
      bloc.add(
        const InsertCatalogItemAction(
          CatalogItemEntity(
            id: 'cat-x',
            sku: 'LAB-900',
            name: 'Diagnostic Test',
            category: QuoteLineItemCategory.labor,
            unit: 'hr',
            unitPrice: 200,
            unitCost: 100,
          ),
        ),
      );
    },
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(bloc.state.isInitialized, isTrue);
      expect(bloc.state.items.length, 1);
      expect(bloc.state.items.first.sourceSku, 'LAB-900');
      expect(bloc.state.totals.subtotal, 200.0);
      expect(bloc.state.totals.internalCostTotal, 100.0);
      expect(bloc.state.totals.grossMarginPercent, 50.0);
    },
  );

  blocTest<QuoteBuilderBloc, QuoteBuilderState>(
    'submitting a draft with zero line items emits QuoteEmptyItemsError',
    build: () => QuoteBuilderBloc(
      quotesRepository: LocalQuotesRepository(store: store),
      clientsRepository: LocalClientsRepository(store: store),
      catalogRepository: LocalCatalogRepository(store: store),
    ),
    seed: () => const QuoteBuilderState(
      selectedClientId: 'cli-001',
      title: 'Test scope',
      items: [],
    ),
    act: (bloc) => bloc.add(const SubmitQuoteDraftAction()),
    verify: (bloc) {
      expect(bloc.state.error, isA<QuoteEmptyItemsError>());
      expect(bloc.state.showErrorDialog, isTrue);
    },
  );

  test('double-submit guard invokes saveDraft exactly once while save is in flight', () async {
    final mockRepo = _MockQuotesRepo();
    final completer = Completer<QuoteEntity>();
    final saved = store.quoteById('q-2048')!.toEntity();
    var saveCalls = 0;
    when(
      () => mockRepo.saveDraft(
        existingId: any(named: 'existingId'),
        clientId: any(named: 'clientId'),
        title: any(named: 'title'),
        siteAddress: any(named: 'siteAddress'),
        items: any(named: 'items'),
        discountPercent: any(named: 'discountPercent'),
        taxPercent: any(named: 'taxPercent'),
        validUntilDays: any(named: 'validUntilDays'),
        notes: any(named: 'notes'),
      ),
    ).thenAnswer((_) async {
      saveCalls++;
      await completer.future;
      return saved;
    });

    final bloc = QuoteBuilderBloc(
      quotesRepository: mockRepo,
      clientsRepository: LocalClientsRepository(store: store),
      catalogRepository: LocalCatalogRepository(store: store),
      subscribeToChanges: false,
    );
    addTearDown(bloc.close);

    bloc.emit(
      const QuoteBuilderState(
        isInitialized: true,
        selectedClientId: 'cli-001',
        title: 'Concurrent draft test',
        items: <QuoteLineItemEntity>[
          QuoteLineItemEntity(
            id: 'r1',
            category: QuoteLineItemCategory.labor,
            description: 'Tech labor',
            quantity: 1,
            unit: 'hr',
            unitPrice: 150,
            unitCost: 60,
          ),
        ],
      ),
    );
    bloc.add(const SubmitQuoteDraftAction());
    bloc.add(const SubmitQuoteDraftAction());
    await Future<void>.delayed(const Duration(milliseconds: 20));
    completer.complete(saved);
    await Future<void>.delayed(const Duration(milliseconds: 40));

    expect(saveCalls, 1);
    expect(bloc.state.isSavedSuccess, isTrue);
    expect(bloc.state.isSaving, isFalse);
  });

  blocTest<QuoteBuilderBloc, QuoteBuilderState>(
    'invalid discount (120) emits QuoteInvalidDiscountError instead of silently swallowing',
    build: () => QuoteBuilderBloc(
      quotesRepository: LocalQuotesRepository(store: store),
      clientsRepository: LocalClientsRepository(store: store),
      catalogRepository: LocalCatalogRepository(store: store),
    ),
    seed: () => const QuoteBuilderState(
      isInitialized: true,
      selectedClientId: 'cli-001',
      title: 'Discount check',
      items: <QuoteLineItemEntity>[
        QuoteLineItemEntity(
          id: 'r1',
          category: QuoteLineItemCategory.labor,
          description: 'Labor',
          quantity: 1,
          unit: 'hr',
          unitPrice: 150,
          unitCost: 60,
        ),
      ],
    ),
    act: (bloc) => bloc
      ..add(const UpdateBuilderMetaAction(discountPercent: 120))
      ..add(const SubmitQuoteDraftAction()),
    verify: (bloc) {
      expect(bloc.state.discountPercent, 120);
      expect(bloc.state.error, isA<QuoteInvalidDiscountError>());
      expect(bloc.state.isSavedSuccess, isFalse);
    },
  );
}
