import 'dart:async';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:fieldquote_pro_mvp/core/data/fieldquote_seed_data.dart';
import 'package:fieldquote_pro_mvp/core/platform/pdf_downloader.dart';
import 'package:fieldquote_pro_mvp/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:fieldquote_pro_mvp/features/clients/domain/repositories/clients_repository.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/pdf_document_result.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_status.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/errors/quotes_error.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/repositories/quotes_repository.dart';
import 'package:fieldquote_pro_mvp/features/quotes/presentation/bloc/quotes_actions.dart';
import 'package:fieldquote_pro_mvp/features/quotes/presentation/bloc/quotes_bloc.dart';
import 'package:fieldquote_pro_mvp/features/quotes/presentation/bloc/quotes_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/pdf_text_extractor.dart';

class _MockQuotesRepo extends Mock implements QuotesRepository {}

class _MockClientsRepo extends Mock implements ClientsRepository {}

class _MockCatalogRepo extends Mock implements CatalogRepository {}

class _MockPdfDownloader extends Mock implements PdfDownloader {}

void main() {
  late _MockQuotesRepo quotesRepo;
  late _MockClientsRepo clientsRepo;
  late _MockCatalogRepo catalogRepo;
  late _MockPdfDownloader downloader;
  late FieldQuoteSeedBundle seed;

  setUpAll(() {
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(QuoteStatus.sent);
  });

  setUp(() {
    seed = FieldQuoteSeedData.build(() => DateTime(2028, 6, 1, 9, 0));
    quotesRepo = _MockQuotesRepo();
    clientsRepo = _MockClientsRepo();
    catalogRepo = _MockCatalogRepo();
    downloader = _MockPdfDownloader();
    when(() => quotesRepo.watchChanges())
        .thenAnswer((_) => const Stream<void>.empty());
  });

  blocTest<QuotesBloc, QuotesState>(
    'SelectQuoteStatusFilterAction filters visible quotes to Sent only',
    build: () => QuotesBloc(
      quotesRepository: quotesRepo,
      clientsRepository: clientsRepo,
      catalogRepository: catalogRepo,
      pdfDownloader: downloader,
    ),
    seed: () => QuotesState(
      quotes: seed.quotes.values.map((q) => q.toEntity()).toList(),
    ),
    act: (bloc) =>
        bloc.add(const SelectQuoteStatusFilterAction(QuoteStatus.sent)),
    verify: (bloc) {
      expect(bloc.state.filteredQuotes.isNotEmpty, isTrue);
      expect(
        bloc.state.filteredQuotes.every((q) => q.status == QuoteStatus.sent),
        isTrue,
      );
    },
  );

  test('OpenQuotePdfPreviewAction invokes font loader once and emits real %PDF- preview artifact', () async {
    final quote = seed.quotes['q-2041']!.toEntity();
    final client = seed.clients[quote.clientId]!.toEntity();
    final profile = seed.profile.toEntity();
    when(() => quotesRepo.fetchQuoteById('q-2041'))
        .thenAnswer((_) async => quote);
    when(() => clientsRepo.fetchClientById(quote.clientId))
        .thenAnswer((_) async => client);
    when(() => catalogRepo.fetchProfile()).thenAnswer((_) async => profile);
    var fontLoaderCalls = 0;
    final bloc = QuotesBloc(
      quotesRepository: quotesRepo,
      clientsRepository: clientsRepo,
      catalogRepository: catalogRepo,
      pdfDownloader: downloader,
      loadFonts: () async {
        fontLoaderCalls++;
        return loadBundledTestPdfFonts();
      },
    );
    addTearDown(bloc.close);

    bloc.add(const OpenQuotePdfPreviewAction('q-2041'));
    await bloc.stream.firstWhere((s) => s.previewPdf != null);

    final pdf = bloc.state.previewPdf;
    expect(fontLoaderCalls, 1);
    expect(pdf, isNotNull);
    expect(String.fromCharCodes(pdf!.bytes.take(5)), '%PDF-');
    expect(bloc.state.isGeneratingPdf, isFalse);
  });

  blocTest<QuotesBloc, QuotesState>(
    'DownloadActiveQuotePdfAction invokes PdfDownloader and emits feedback toast',
    build: () {
      when(
        () => downloader.download(
          bytes: any(named: 'bytes'),
          fileName: any(named: 'fileName'),
        ),
      ).thenAnswer(
        (_) async => const PdfDownloadSuccess('FieldQuote_FQ-2041.pdf'),
      );
      return QuotesBloc(
        quotesRepository: quotesRepo,
        clientsRepository: clientsRepo,
        catalogRepository: catalogRepo,
        pdfDownloader: downloader,
      );
    },
    seed: () => QuotesState(
      previewPdf: PdfDocumentResult(
        bytes: Uint8List.fromList(<int>[0x25, 0x50, 0x44, 0x46, 0x2D]),
        fileName: 'FieldQuote_FQ-2041.pdf',
        pageCount: 1,
      ),
    ),
    act: (bloc) => bloc.add(const DownloadActiveQuotePdfAction()),
    verify: (bloc) {
      verify(
        () => downloader.download(
          bytes: any(named: 'bytes'),
          fileName: 'FieldQuote_FQ-2041.pdf',
        ),
      ).called(1);
      expect(bloc.state.feedbackMessage, contains('FieldQuote_FQ-2041.pdf'));
    },
  );

  blocTest<QuotesBloc, QuotesState>(
    'DownloadActiveQuotePdfAction catches unexpected exception and emits PdfDownloadError',
    build: () {
      when(
        () => downloader.download(
          bytes: any(named: 'bytes'),
          fileName: any(named: 'fileName'),
        ),
      ).thenThrow(StateError('blob blocked'));
      return QuotesBloc(
        quotesRepository: quotesRepo,
        clientsRepository: clientsRepo,
        catalogRepository: catalogRepo,
        pdfDownloader: downloader,
      );
    },
    seed: () => QuotesState(
      previewPdf: PdfDocumentResult(
        bytes: Uint8List.fromList(<int>[0x25, 0x50, 0x44, 0x46, 0x2D]),
        fileName: 'FieldQuote_FQ-2041.pdf',
        pageCount: 1,
      ),
    ),
    act: (bloc) => bloc.add(const DownloadActiveQuotePdfAction()),
    verify: (bloc) {
      expect(bloc.state.isDownloadingPdf, isFalse);
      expect(bloc.state.error, isA<PdfDownloadError>());
    },
  );

  blocTest<QuotesBloc, QuotesState>(
    'concurrent double-submit guards prevent duplicate transitionStatus calls',
    build: () {
      final completer = Completer<void>();
      final quote = seed.quotes['q-2048']!.toEntity();
      when(
        () => quotesRepo.transitionStatus(
          quoteId: 'q-2048',
          target: QuoteStatus.sent,
        ),
      ).thenAnswer((_) async {
        await completer.future;
        return quote;
      });
      when(() => quotesRepo.fetchQuotes()).thenAnswer((_) async => [quote]);
      Future<void>.delayed(const Duration(milliseconds: 20), completer.complete);
      return QuotesBloc(
        quotesRepository: quotesRepo,
        clientsRepository: clientsRepo,
        catalogRepository: catalogRepo,
        pdfDownloader: downloader,
      );
    },
    act: (bloc) => bloc
      ..add(
        const TransitionQuoteStatusAction(
          quoteId: 'q-2048',
          target: QuoteStatus.sent,
        ),
      )
      ..add(
        const TransitionQuoteStatusAction(
          quoteId: 'q-2048',
          target: QuoteStatus.sent,
        ),
      ),
    wait: const Duration(milliseconds: 50),
    verify: (_) {
      verify(
        () => quotesRepo.transitionStatus(
          quoteId: 'q-2048',
          target: QuoteStatus.sent,
        ),
      ).called(1);
    },
  );
}
