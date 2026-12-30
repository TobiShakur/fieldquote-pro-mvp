import 'dart:async';

import 'package:fieldquote_pro_mvp/core/data/fieldquote_seed_data.dart';
import 'package:fieldquote_pro_mvp/core/utils/currency_formatter.dart';
import 'package:fieldquote_pro_mvp/core/utils/filename_sanitizer.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_entity.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_line_item_category.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_line_item_entity.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_status.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/entities/quote_totals_entity.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/errors/quotes_error.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/usecases/calculate_quote_totals_usecase.dart';
import 'package:fieldquote_pro_mvp/features/quotes/domain/usecases/generate_quote_pdf_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pdf_text_extractor.dart';

Future<({T value, List<String> logs})> _capturePrints<T>(
  Future<T> Function() action,
) async {
  final logs = <String>[];
  final value = await runZoned<Future<T>>(
    action,
    zoneSpecification: ZoneSpecification(
      print: (_, _, _, line) => logs.add(line),
    ),
  );
  return (value: value, logs: logs);
}

void main() {
  const generator = GenerateQuotePdfUseCase();
  late PdfFontBundle fonts;
  DateTime fixedClock() => DateTime(2028, 7, 1, 9, 0);

  setUpAll(() {
    fonts = loadBundledTestPdfFonts();
  });

  test('generates real binary %PDF- bytes with bundled TTF fonts and zero Helvetica warnings', () async {
    final seed = FieldQuoteSeedData.build(fixedClock);
    final quote = seed.quotes['q-2041']!.toEntity();
    final client = seed.clients[quote.clientId]!.toEntity();
    final profile = seed.profile.toEntity();

    final run = await _capturePrints(
      () => generator(
        quote: quote,
        client: client,
        profile: profile,
        fonts: fonts,
      ),
    );
    final result = run.value;

    expect(
      run.logs.where((l) => l.contains('Helvetica has no Unicode support')),
      isEmpty,
    );
    expect(result.bytes.length, greaterThan(1500));
    expect(String.fromCharCodes(result.bytes.take(5)), '%PDF-');
    final tail = String.fromCharCodes(
      result.bytes.skip(result.bytes.length - 32),
    );
    expect(tail, contains('%%EOF'));
    expect(result.pageCount, greaterThanOrEqualTo(1));
    expect(result.fileName, contains('FQ-2041'));
  });

  test('renders Unicode names (José García — 50°F) cleanly with bundled TTFs and zero Helvetica warnings', () async {
    final seed = FieldQuoteSeedData.build(fixedClock);
    final baseQuote = seed.quotes['q-2041']!.toEntity();
    final unicodeClient = seed.clients[baseQuote.clientId]!.toEntity().copyWith(
      name: 'José García Mechanical',
      contactName: 'José García',
    );
    const items = <QuoteLineItemEntity>[
      QuoteLineItemEntity(
        id: 'u1',
        category: QuoteLineItemCategory.labor,
        description: 'Sensor calibration — 50°F supply target',
        quantity: 2,
        unit: 'hr',
        unitPrice: 165.00,
        unitCost: 64.00,
      ),
    ];
    final unicodeQuote = QuoteEntity(
      id: baseQuote.id,
      quoteNumber: baseQuote.quoteNumber,
      clientId: unicodeClient.id,
      clientName: unicodeClient.name,
      title: 'Cold room calibration — 50°F',
      siteAddress: baseQuote.siteAddress,
      status: baseQuote.status,
      items: items,
      discountPercent: 0,
      taxPercent: 8.25,
      validUntilDays: 14,
      issuedAt: baseQuote.issuedAt,
      updatedAt: baseQuote.updatedAt,
      notes: 'Prepared for José García — maintain 50°F delta.',
      totals: const CalculateQuoteTotalsUseCase()(
        items: items,
        discountPercent: 0,
        taxPercent: 8.25,
      ),
    );
    final profile = seed.profile.toEntity();

    final run = await _capturePrints(
      () => generator(
        quote: unicodeQuote,
        client: unicodeClient,
        profile: profile,
        fonts: fonts,
        compress: false,
      ),
    );

    expect(
      run.logs.where((l) => l.contains('Helvetica has no Unicode support')),
      isEmpty,
    );
    expect(String.fromCharCodes(run.value.bytes.take(5)), '%PDF-');
    final text = extractUncompressedPdfText(run.value.bytes);
    expect(text, contains('José'));
    expect(text, contains('García'));
    expect(text, contains('50°F'));
  });

  test('uncompressed TTF PDF body contains company, TX license, quote, client, total, terms', () async {
    final seed = FieldQuoteSeedData.build(fixedClock);
    final quote = seed.quotes['q-2041']!.toEntity();
    final client = seed.clients[quote.clientId]!.toEntity();
    final profile = seed.profile.toEntity();

    final run = await _capturePrints(
      () => generator(
        quote: quote,
        client: client,
        profile: profile,
        fonts: fonts,
        compress: false,
      ),
    );
    expect(
      run.logs.where((l) => l.contains('Helvetica has no Unicode support')),
      isEmpty,
    );
    final text = extractUncompressedPdfText(run.value.bytes);

    expect(profile.licenseNumber, 'TX-TACLA-1048291');
    expect(text, contains(profile.companyName));
    expect(text, contains('TX-TACLA-1048291'));
    expect(text, contains(quote.quoteNumber));
    expect(text, contains(client.name));
    expect(text, contains(CurrencyFormatter.formatUsd(quote.totals.grandTotal)));
    expect(text, contains('Net 15 upon completion'));
  });

  test('CONFIDENTIALITY: uncompressed TTF PDF stream never leaks internal cost or margin', () async {
    final seed = FieldQuoteSeedData.build(fixedClock);
    final quote = seed.quotes['q-2041']!.toEntity();
    final client = seed.clients[quote.clientId]!.toEntity();
    final profile = seed.profile.toEntity();

    final run = await _capturePrints(
      () => generator(
        quote: quote,
        client: client,
        profile: profile,
        fonts: fonts,
        compress: false,
      ),
    );
    expect(
      run.logs.where((l) => l.contains('Helvetica has no Unicode support')),
      isEmpty,
    );
    final text = extractUncompressedPdfText(run.value.bytes);

    expect(text, isNot(contains('3,280.00')));
    expect(text, isNot(contains(CurrencyFormatter.formatUsd(quote.totals.internalCostTotal))));
    expect(text, isNot(contains(CurrencyFormatter.formatUsd(quote.totals.grossProfit))));
    expect(text, isNot(contains('${quote.totals.grossMarginPercent}%')));
    expect(text.toLowerCase(), isNot(contains('internal cost')));
    expect(text.toLowerCase(), isNot(contains('gross margin')));
    expect(text.toLowerCase(), isNot(contains('gross profit')));
  });

  test('large 30-row quote spans at least 2 PDF pages with zero Helvetica warnings', () async {
    final seed = FieldQuoteSeedData.build(fixedClock);
    final client = seed.clients['cli-001']!.toEntity();
    final profile = seed.profile.toEntity();
    final items = List<QuoteLineItemEntity>.generate(
      30,
      (i) => QuoteLineItemEntity(
        id: 'row-$i',
        category: QuoteLineItemCategory.material,
        description: 'Commercial HVAC damper assembly part ${i + 1}',
        quantity: 2,
        unit: 'ea',
        unitPrice: 125.00,
        unitCost: 65.00,
      ),
    );
    final totals = const CalculateQuoteTotalsUseCase()(
      items: items,
      discountPercent: 0,
      taxPercent: 8.25,
    );
    final bigQuote = QuoteEntity(
      id: 'q-big',
      quoteNumber: 'FQ-3000',
      clientId: client.id,
      clientName: client.name,
      title: 'Multi-floor damper retrofit',
      siteAddress: client.propertyAddress,
      status: QuoteStatus.draft,
      items: items,
      discountPercent: 0,
      taxPercent: 8.25,
      validUntilDays: 14,
      issuedAt: fixedClock(),
      updatedAt: fixedClock(),
      notes: 'Phased night shift installation.',
      totals: totals,
    );

    final run = await _capturePrints(
      () => generator(
        quote: bigQuote,
        client: client,
        profile: profile,
        fonts: fonts,
      ),
    );
    expect(
      run.logs.where((l) => l.contains('Helvetica has no Unicode support')),
      isEmpty,
    );
    expect(run.value.pageCount, greaterThanOrEqualTo(2));
  });

  test('empty line items throws QuoteEmptyItemsError', () async {
    final seed = FieldQuoteSeedData.build(fixedClock);
    final client = seed.clients['cli-001']!.toEntity();
    final profile = seed.profile.toEntity();
    final emptyQuote = QuoteEntity(
      id: 'q-empty',
      quoteNumber: 'FQ-9999',
      clientId: client.id,
      clientName: client.name,
      title: 'Empty quote',
      siteAddress: client.propertyAddress,
      status: QuoteStatus.draft,
      items: const [],
      discountPercent: 0,
      taxPercent: 8.25,
      validUntilDays: 14,
      issuedAt: fixedClock(),
      updatedAt: fixedClock(),
      notes: '',
      totals: QuoteTotalsEntity.zero,
    );

    expect(
      () => generator(quote: emptyQuote, client: client, profile: profile),
      throwsA(isA<QuoteEmptyItemsError>()),
    );
  });

  test('sanitizeQuotePdfFilename and sanitizePdfDownloadFilename strip unsafe characters', () {
    final name = sanitizeQuotePdfFilename('FQ/2041:*?', 'A\\B: <LLC> | "West"');
    expect(name, 'FieldQuote_FQ_2041_A_B_LLC_West.pdf');
    expect(name, isNot(contains('/')));
    expect(name, isNot(contains('\\')));
    expect(name, isNot(contains(':')));
    expect(name, isNot(contains('*')));
    expect(name, isNot(contains('?')));

    final downloadName = sanitizePdfDownloadFilename('../evil/path:quote');
    expect(downloadName, endsWith('.pdf'));
    expect(downloadName, isNot(contains('/')));
    expect(downloadName, isNot(contains('..')));
  });

  test('sanitizePdfText strips C1 controls, zero-width chars, and bidi overrides', () {
    const raw = 'Safe\x80\x9F\u200B\u200F\u202A\u202E\u2066\u2069\uFEFF Text';
    expect(sanitizePdfText(raw), 'Safe Text');
  });
}
