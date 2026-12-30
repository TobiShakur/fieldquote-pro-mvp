import 'dart:typed_data';

import 'package:fieldquote_pro_mvp/core/data/fieldquote_store.dart';
import 'package:fieldquote_pro_mvp/core/platform/pdf_downloader.dart';
import 'package:fieldquote_pro_mvp/core/theme/app_theme.dart';
import 'package:fieldquote_pro_mvp/features/catalog/data/repositories/local_catalog_repository.dart';
import 'package:fieldquote_pro_mvp/features/clients/data/repositories/local_clients_repository.dart';
import 'package:fieldquote_pro_mvp/features/quotes/data/repositories/local_quotes_repository.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/pdf_document_result.dart';
import 'package:fieldquote_pro_mvp/features/quotes/presentation/bloc/quotes_bloc.dart';
import 'package:fieldquote_pro_mvp/features/quotes/presentation/widgets/quote_document_preview_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('QuoteDocumentPreviewSheet renders customer paper and hides internal margin/cost', (tester) async {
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

    final quote = await quotesRepo.fetchQuoteById('q-2041');
    final client = await clientsRepo.fetchClientById(quote.clientId);
    final profile = await catalogRepo.fetchProfile();
    final pdf = PdfDocumentResult(
      bytes: Uint8List.fromList(<int>[0x25, 0x50, 0x44, 0x46, 0x2D]),
      fileName: 'FieldQuote_FQ-2041_Harborview.pdf',
      pageCount: 1,
    );

    await tester.pumpWidget(
      BlocProvider<QuotesBloc>(
        create: (_) => QuotesBloc(
          quotesRepository: quotesRepo,
          clientsRepository: clientsRepo,
          catalogRepository: catalogRepo,
          pdfDownloader: const PlatformPdfDownloader(),
        ),
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: QuoteDocumentPreviewSheet(
              quote: quote,
              client: client,
              profile: profile,
              pdf: pdf,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(profile.companyName), findsOneWidget);
    expect(find.text(profile.licenseNumber), findsOneWidget);
    expect(find.text('Download PDF'), findsOneWidget);
    expect(find.text('Copy summary'), findsOneWidget);

    // Confidentiality gate: zero internal cost/margin strings in customer preview
    expect(find.textContaining('Margin'), findsNothing);
    expect(find.textContaining('Internal cost'), findsNothing);
    expect(find.textContaining('Gross profit'), findsNothing);
    expect(find.textContaining('3,280.00'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
