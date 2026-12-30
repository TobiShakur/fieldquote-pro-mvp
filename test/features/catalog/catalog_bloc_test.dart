import 'package:bloc_test/bloc_test.dart';
import 'package:fieldquote_pro_mvp/core/data/fieldquote_store.dart';
import 'package:fieldquote_pro_mvp/features/catalog/data/repositories/local_catalog_repository.dart';
import 'package:fieldquote_pro_mvp/features/catalog/domain/entities/catalog_item_entity.dart';
import 'package:fieldquote_pro_mvp/features/catalog/domain/errors/catalog_error.dart';
import 'package:fieldquote_pro_mvp/features/catalog/presentation/bloc/catalog_actions.dart';
import 'package:fieldquote_pro_mvp/features/catalog/presentation/bloc/catalog_bloc.dart';
import 'package:fieldquote_pro_mvp/features/catalog/presentation/bloc/catalog_state.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_line_item_category.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FieldQuoteStore store;

  setUp(() {
    store = FieldQuoteStore.seeded(clock: () => DateTime(2028, 6, 1, 9, 0));
  });

  tearDown(() async {
    await store.dispose();
  });

  blocTest<CatalogBloc, CatalogState>(
    'saving profile persists feedback and duplicate SKU emits CatalogDuplicateSkuError',
    build: () => CatalogBloc(repository: LocalCatalogRepository(store: store)),
    act: (bloc) => bloc
      ..add(const LoadCatalogAction())
      ..add(
        const SaveCatalogItemAction(
          CatalogItemEntity(
            id: '',
            sku: 'lab-010',
            name: 'Duplicate Labor',
            category: QuoteLineItemCategory.labor,
            unit: 'hr',
            unitPrice: 120,
            unitCost: 50,
          ),
        ),
      ),
    verify: (bloc) {
      expect(bloc.state.items.length, 12);
      expect(bloc.state.error, isA<CatalogDuplicateSkuError>());
    },
  );
}
