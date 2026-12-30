import 'dart:async';

import 'package:fieldquote_pro_mvp/core/data/fieldquote_store.dart';
import 'package:fieldquote_pro_mvp/features/catalog/data/repositories/local_catalog_repository.dart';
import 'package:fieldquote_pro_mvp/features/clients/data/repositories/local_clients_repository.dart';
import 'package:fieldquote_pro_mvp/features/clients/domain/entities/client_entity.dart';
import 'package:fieldquote_pro_mvp/features/clients/domain/entities/client_segment.dart';
import 'package:fieldquote_pro_mvp/features/quotes/data/repositories/local_quotes_repository.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_line_item_category.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_line_item_entity.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_status.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/usecases/generate_quote_pdf_usecase.dart';
import 'package:fieldquote_pro_mvp/features/schedule/data/repositories/local_schedule_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pdf_text_extractor.dart';

void main() {
  DateTime fixedClock() => DateTime(2028, 4, 10, 9, 0);

  late FieldQuoteStore store;
  late LocalScheduleRepository scheduleRepo;
  late LocalQuotesRepository quotesRepo;
  late LocalClientsRepository clientsRepo;
  late LocalCatalogRepository catalogRepo;
  late PdfFontBundle fonts;

  setUpAll(() {
    fonts = loadBundledTestPdfFonts();
  });

  setUp(() {
    store = FieldQuoteStore.seeded(clock: fixedClock);
    scheduleRepo = LocalScheduleRepository(store: store);
    quotesRepo = LocalQuotesRepository(store: store);
    clientsRepo = LocalClientsRepository(store: store);
    catalogRepo = LocalCatalogRepository(store: store);
  });

  tearDown(() async {
    await store.dispose();
  });

  test('adding a client immediately increases available client summaries', () async {
    final before = await clientsRepo.fetchClientSummaries();
    await clientsRepo.saveClient(
      ClientEntity(
        id: '',
        name: 'Summit Cold Storage',
        segment: ClientSegment.commercial,
        contactName: 'Alex Rivera',
        email: 'alex@summitcold.com',
        phone: '(512) 555-0199',
        propertyAddress: '500 Industrial Blvd, Austin, TX',
        notes: 'Dock gate 3.',
        createdAt: fixedClock(),
      ),
    );
    final after = await clientsRepo.fetchClientSummaries();
    expect(after.length, before.length + 1);
    expect(after.any((s) => s.client.name == 'Summit Cold Storage'), isTrue);
  });

  test('updating business profile propagates immediately to generated PDF with bundled fonts and zero Helvetica warnings', () async {
    final current = await catalogRepo.fetchProfile();
    expect(current.licenseNumber, 'TX-TACLA-1048291');

    final updated = await catalogRepo.saveProfile(
      current.copyWith(
        companyName: 'Apex Thermal Mechanical',
        licenseNumber: 'TX-TACLA #998811',
      ),
    );
    final quote = await quotesRepo.fetchQuoteById('q-2041');
    final client = await clientsRepo.fetchClientById(quote.clientId);

    final logs = <String>[];
    final pdfWithFonts = await runZoned(
      () => const GenerateQuotePdfUseCase()(
        quote: quote,
        client: client,
        profile: updated,
        fonts: fonts,
        compress: false,
      ),
      zoneSpecification: ZoneSpecification(
        print: (_, _, _, line) => logs.add(line),
      ),
    );
    expect(
      logs.where((l) => l.contains('Helvetica has no Unicode support')),
      isEmpty,
    );
    expect(String.fromCharCodes(pdfWithFonts.bytes.take(5)), '%PDF-');
    final extracted = extractUncompressedPdfText(pdfWithFonts.bytes);
    expect(extracted, contains('Apex Thermal Mechanical'));
    expect(extracted, contains('TX-TACLA #998811'));
  });

  test('creating a draft quote updates open pipeline and client linked count', () async {
    final kpisBefore = await scheduleRepo.fetchKpis();
    final clientsBefore = await clientsRepo.fetchClientSummaries();
    final clientBefore =
        clientsBefore.firstWhere((s) => s.client.id == 'cli-006');

    final draft = await quotesRepo.saveDraft(
      clientId: 'cli-006',
      title: 'Duct sealing repair',
      siteAddress: '1532 Justin Ln',
      items: const <QuoteLineItemEntity>[
        QuoteLineItemEntity(
          id: 'r1',
          category: QuoteLineItemCategory.labor,
          description: 'Technician labor',
          quantity: 2,
          unit: 'hr',
          unitPrice: 150,
          unitCost: 60,
        ),
      ],
      discountPercent: 0,
      taxPercent: 0,
      validUntilDays: 14,
      notes: '',
    );

    final kpisAfter = await scheduleRepo.fetchKpis();
    final clientsAfter = await clientsRepo.fetchClientSummaries();
    final clientAfter =
        clientsAfter.firstWhere((s) => s.client.id == 'cli-006');

    expect(draft.quoteNumber, 'FQ-2049');
    expect(kpisAfter.openPipeline, closeTo(kpisBefore.openPipeline + 300, 0.01));
    expect(clientAfter.linkedQuotesCount, clientBefore.linkedQuotesCount + 1);
  });

  test('approving a sent quote updates client lifetime billed and win rate', () async {
    final kpisBefore = await scheduleRepo.fetchKpis();
    final quote = await quotesRepo.fetchQuoteById('q-2044');
    final clientsBefore = await clientsRepo.fetchClientSummaries();
    final elenaBefore =
        clientsBefore.firstWhere((s) => s.client.id == quote.clientId);

    await quotesRepo.transitionStatus(
      quoteId: 'q-2044',
      target: QuoteStatus.approved,
    );

    final kpisAfter = await scheduleRepo.fetchKpis();
    final clientsAfter = await clientsRepo.fetchClientSummaries();
    final elenaAfter =
        clientsAfter.firstWhere((s) => s.client.id == quote.clientId);

    expect(kpisAfter.openPipeline, lessThan(kpisBefore.openPipeline));
    expect(kpisAfter.approvedCount, kpisBefore.approvedCount + 1);
    expect(kpisAfter.winRatePercent, 80.0); // 4 / (4 + 1)
    expect(
      elenaAfter.lifetimeBilled,
      closeTo(elenaBefore.lifetimeBilled + quote.totals.grandTotal, 0.01),
    );
  });

  test('scheduling a job from approved quote links jobId and persists job', () async {
    final jobsBefore = await scheduleRepo.fetchJobs();
    final job = await quotesRepo.scheduleJobFromQuote(
      quoteId: 'q-2043',
      preferredStart: fixedClock(),
    );
    final quoteAfter = await quotesRepo.fetchQuoteById('q-2043');
    final jobsAfter = await scheduleRepo.fetchJobs();
    final kpisAfter = await scheduleRepo.fetchKpis();

    expect(quoteAfter.scheduledJobId, job.id);
    expect(jobsAfter.length, jobsBefore.length + 1);
    expect(kpisAfter.jobsTodayCount, 4);
  });
}
