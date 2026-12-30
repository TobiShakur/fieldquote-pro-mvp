import 'package:fieldquote_pro_mvp/core/data/fieldquote_store.dart';
import 'package:fieldquote_pro_mvp/core/platform/pdf_downloader.dart';
import 'package:fieldquote_pro_mvp/core/theme/app_theme.dart';
import 'package:fieldquote_pro_mvp/features/catalog/data/repositories/local_catalog_repository.dart';
import 'package:fieldquote_pro_mvp/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:fieldquote_pro_mvp/features/clients/data/repositories/local_clients_repository.dart';
import 'package:fieldquote_pro_mvp/features/clients/domain/errors/clients_error.dart';
import 'package:fieldquote_pro_mvp/features/clients/domain/repositories/clients_repository.dart';
import 'package:fieldquote_pro_mvp/features/clients/presentation/bloc/clients_actions.dart';
import 'package:fieldquote_pro_mvp/features/clients/presentation/bloc/clients_bloc.dart';
import 'package:fieldquote_pro_mvp/features/clients/presentation/screens/clients_screen.dart';
import 'package:fieldquote_pro_mvp/features/clients/presentation/widgets/client_form_sheet.dart';
import 'package:fieldquote_pro_mvp/features/quotes/data/repositories/local_quotes_repository.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/errors/quotes_error.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/repositories/quotes_repository.dart';
import 'package:fieldquote_pro_mvp/features/quotes/presentation/bloc/quote_builder_actions.dart';
import 'package:fieldquote_pro_mvp/features/quotes/presentation/bloc/quote_builder_bloc.dart';
import 'package:fieldquote_pro_mvp/features/quotes/presentation/bloc/quotes_bloc.dart';
import 'package:fieldquote_pro_mvp/features/quotes/presentation/screens/quote_builder_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'QuoteBuilderScreen emits QuoteInvalidDiscountError when discount is 120 and blocks save',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final store = FieldQuoteStore.seeded(
        clock: () => DateTime(2028, 6, 15, 10, 0),
      );
      addTearDown(store.dispose);

      final quotesRepo = LocalQuotesRepository(store: store);
      final clientsRepo = LocalClientsRepository(store: store);
      final catalogRepo = LocalCatalogRepository(store: store);
      final builderBloc = QuoteBuilderBloc(
        quotesRepository: quotesRepo,
        clientsRepository: clientsRepo,
        catalogRepository: catalogRepo,
      )..add(
          InitQuoteBuilderAction(
            editingDraft: store.quoteById('q-2048')!.toEntity(),
          ),
        );
      addTearDown(builderBloc.close);

      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<QuotesRepository>.value(value: quotesRepo),
            RepositoryProvider<ClientsRepository>.value(value: clientsRepo),
            RepositoryProvider<CatalogRepository>.value(value: catalogRepo),
          ],
          child: MultiBlocProvider(
            providers: [
              BlocProvider<ClientsBloc>(
                create: (_) => ClientsBloc(repository: clientsRepo),
              ),
              BlocProvider<QuotesBloc>(
                create: (_) => QuotesBloc(
                  quotesRepository: quotesRepo,
                  clientsRepository: clientsRepo,
                  catalogRepository: catalogRepo,
                  pdfDownloader: const PlatformPdfDownloader(),
                ),
              ),
              BlocProvider<QuoteBuilderBloc>.value(value: builderBloc),
            ],
            child: MaterialApp(
              theme: AppTheme.light(),
              home: const Scaffold(body: QuoteBuilderScreen()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final discountField = find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.hintText == '0',
      );
      await tester.ensureVisible(discountField);
      await tester.enterText(discountField, '120');
      await tester.pumpAndSettle();

      expect(builderBloc.state.discountPercent, 120);
      expect(builderBloc.state.error, isA<QuoteInvalidDiscountError>());
      expect(find.text('0–100%'), findsOneWidget);

      await tester.tap(find.text('Save draft'));
      await tester.pumpAndSettle();

      expect(find.text('Invalid discount'), findsOneWidget);
      expect(builderBloc.state.isSavedSuccess, isFalse);
    },
  );

  testWidgets(
    'ClientsScreen suppresses duplicate error dialog when ClientFormSheet is open',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final store = FieldQuoteStore.seeded(
        clock: () => DateTime(2028, 6, 15, 10, 0),
      );
      addTearDown(store.dispose);
      final clientsRepo = LocalClientsRepository(store: store);

      await tester.pumpWidget(
        BlocProvider<ClientsBloc>(
          create: (_) =>
              ClientsBloc(repository: clientsRepo)..add(const LoadClientsAction()),
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: ClientsScreen(
                onNewQuoteForClient: (_) {},
                onOpenQuotePreview: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open ClientFormSheet modal
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.byType(ClientFormSheet), findsOneWidget);

      // Submit blank client to trigger ClientValidationError
      await tester.tap(find.text('Save client'));
      await tester.pumpAndSettle();

      // Exactly ONE AlertDialog should exist (not two stacked dialogs)
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(
        tester.widget<AlertDialog>(find.byType(AlertDialog)).title,
        isNotNull,
      );
      expect(
        tester.element(find.byType(ClientsScreen)).read<ClientsBloc>().state.error,
        isA<ClientValidationError>(),
      );
    },
  );
}
