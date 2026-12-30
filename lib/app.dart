import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/data/fieldquote_store.dart';
import 'core/platform/pdf_downloader.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_shell_screen.dart';
import 'core/widgets/desktop_showcase_wrapper.dart';
import 'features/catalog/data/repositories/local_catalog_repository.dart';
import 'features/catalog/domain/repositories/catalog_repository.dart';
import 'features/catalog/presentation/bloc/catalog_actions.dart';
import 'features/catalog/presentation/bloc/catalog_bloc.dart';
import 'features/clients/data/repositories/local_clients_repository.dart';
import 'features/clients/domain/repositories/clients_repository.dart';
import 'features/clients/presentation/bloc/clients_actions.dart';
import 'features/clients/presentation/bloc/clients_bloc.dart';
import 'features/quotes/data/repositories/local_quotes_repository.dart';
import 'features/quotes/domain/repositories/quotes_repository.dart';
import 'features/quotes/domain/usecases/generate_quote_pdf_usecase.dart';
import 'features/quotes/presentation/bloc/quotes_actions.dart';
import 'features/quotes/presentation/bloc/quotes_bloc.dart';
import 'features/schedule/data/repositories/local_schedule_repository.dart';
import 'features/schedule/domain/repositories/schedule_repository.dart';
import 'features/schedule/presentation/bloc/schedule_actions.dart';
import 'features/schedule/presentation/bloc/schedule_bloc.dart';

/// Root FieldQuote widget configuring DI repositories, cached PDF font loader,
/// BLoCs, theme, and desktop showcase shell.
class FieldQuoteApp extends StatefulWidget {
  const FieldQuoteApp({
    super.key,
    required this.store,
    this.ownsStore = false,
    this.pdfDownloader = const PlatformPdfDownloader(),
    this.pdfFontLoader,
    this.clock,
  });

  final FieldQuoteStore store;
  final bool ownsStore;
  final PdfDownloader pdfDownloader;
  final PdfFontLoader? pdfFontLoader;
  final DateTime Function()? clock;

  @override
  State<FieldQuoteApp> createState() => _FieldQuoteAppState();
}

class _FieldQuoteAppState extends State<FieldQuoteApp> {
  late final ScheduleRepository _scheduleRepo;
  late final QuotesRepository _quotesRepo;
  late final ClientsRepository _clientsRepo;
  late final CatalogRepository _catalogRepo;
  PdfFontBundle? _cachedPdfFonts;
  Future<PdfFontBundle?>? _pendingPdfFonts;

  @override
  void initState() {
    super.initState();
    _scheduleRepo = LocalScheduleRepository(store: widget.store);
    _quotesRepo = LocalQuotesRepository(store: widget.store);
    _clientsRepo = LocalClientsRepository(store: widget.store);
    _catalogRepo = LocalCatalogRepository(store: widget.store);
  }

  Future<PdfFontBundle?> _loadBundledPdfFonts() {
    if (_cachedPdfFonts != null) {
      return Future<PdfFontBundle?>.value(_cachedPdfFonts);
    }
    return _pendingPdfFonts ??= _fetchBundledPdfFonts();
  }

  Future<PdfFontBundle?> _fetchBundledPdfFonts() async {
    try {
      final results = await Future.wait<ByteData>(<Future<ByteData>>[
        rootBundle.load('assets/fonts/Inter-Regular.ttf'),
        rootBundle.load('assets/fonts/Inter-SemiBold.ttf'),
        rootBundle.load('assets/fonts/JetBrainsMono-Regular.ttf'),
      ]);
      final bundle = PdfFontBundle(
        regular: results[0].buffer.asUint8List(
          results[0].offsetInBytes,
          results[0].lengthInBytes,
        ),
        semiBold: results[1].buffer.asUint8List(
          results[1].offsetInBytes,
          results[1].lengthInBytes,
        ),
        mono: results[2].buffer.asUint8List(
          results[2].offsetInBytes,
          results[2].lengthInBytes,
        ),
      );
      _cachedPdfFonts = bundle;
      return bundle;
    } on Object {
      _pendingPdfFonts = null;
      return null;
    }
  }

  @override
  void dispose() {
    if (widget.ownsStore) {
      unawaited(widget.store.dispose());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ScheduleRepository>.value(value: _scheduleRepo),
        RepositoryProvider<QuotesRepository>.value(value: _quotesRepo),
        RepositoryProvider<ClientsRepository>.value(value: _clientsRepo),
        RepositoryProvider<CatalogRepository>.value(value: _catalogRepo),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ScheduleBloc>(
            create: (_) => ScheduleBloc(repository: _scheduleRepo)
              ..add(const LoadScheduleAction()),
          ),
          BlocProvider<QuotesBloc>(
            create: (_) => QuotesBloc(
              quotesRepository: _quotesRepo,
              clientsRepository: _clientsRepo,
              catalogRepository: _catalogRepo,
              pdfDownloader: widget.pdfDownloader,
              loadFonts: widget.pdfFontLoader ?? _loadBundledPdfFonts,
            )..add(const LoadQuotesAction()),
          ),
          BlocProvider<ClientsBloc>(
            create: (_) => ClientsBloc(repository: _clientsRepo)
              ..add(const LoadClientsAction()),
          ),
          BlocProvider<CatalogBloc>(
            create: (_) => CatalogBloc(repository: _catalogRepo)
              ..add(const LoadCatalogAction()),
          ),
        ],
        child: MaterialApp(
          title: 'FieldQuote — Service CRM & PDF Quotes',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          builder: (context, child) => DesktopShowcaseWrapper(
            child: child ?? const SizedBox.shrink(),
          ),
          home: AppShellScreen(clock: widget.clock ?? widget.store.now),
        ),
      ),
    );
  }
}
