import 'dart:async';

import '../../features/catalog/data/models/business_profile_dto.dart';
import '../../features/catalog/data/models/catalog_item_dto.dart';
import '../../features/clients/data/models/client_dto.dart';
import '../../features/quotes/data/models/quote_dto.dart';
import '../../features/schedule/data/models/job_dto.dart';
import 'data_change_event.dart';
import 'fieldquote_seed_data.dart';

/// Shared in-memory reactive store providing single-source-of-truth state
/// across all four feature repositories without BLoC-to-BLoC coupling.
final class FieldQuoteStore {
  FieldQuoteStore({
    DateTime Function()? clock,
    FieldQuoteSeedBundle? seed,
  }) : _clock = clock ?? DateTime.now {
    final bundle = seed ?? FieldQuoteSeedData.build(_clock);
    _profile = bundle.profile;
    _clients = Map<String, ClientDto>.of(bundle.clients);
    _catalogItems = Map<String, CatalogItemDto>.of(bundle.catalogItems);
    _quotes = Map<String, QuoteDto>.of(bundle.quotes);
    _jobs = Map<String, JobDto>.of(bundle.jobs);
    _nextQuoteSequence = bundle.nextQuoteSequence;
  }

  factory FieldQuoteStore.seeded({DateTime Function()? clock}) =>
      FieldQuoteStore(clock: clock);

  final DateTime Function() _clock;
  final StreamController<DataChangeEvent> _changesController =
      StreamController<DataChangeEvent>.broadcast();

  late BusinessProfileDto _profile;
  late final Map<String, ClientDto> _clients;
  late final Map<String, CatalogItemDto> _catalogItems;
  late final Map<String, QuoteDto> _quotes;
  late final Map<String, JobDto> _jobs;
  late int _nextQuoteSequence;
  int _idCounter = 100;

  DateTime now() => _clock();

  Stream<DataChangeEvent> get changes => _changesController.stream;

  String allocateId(String prefix) {
    _idCounter++;
    return '$prefix-$_idCounter';
  }

  String allocateQuoteNumber() {
    final number = _nextQuoteSequence;
    _nextQuoteSequence++;
    return 'FQ-$number';
  }

  // Profile accessors
  BusinessProfileDto get profile => _profile;

  void putProfile(BusinessProfileDto profile) {
    _profile = profile;
    _emit(DataChangeEvent.profile);
  }

  // Client accessors
  List<ClientDto> get clients => _clients.values.toList(growable: false);

  ClientDto? clientById(String id) => _clients[id];

  void putClient(ClientDto client) {
    _clients[client.id] = client;
    var quotesChanged = false;
    var jobsChanged = false;
    // Keep snapshot client names aligned across existing quotes and jobs.
    for (final entry in _quotes.entries.toList()) {
      if (entry.value.clientId == client.id &&
          entry.value.clientName != client.name) {
        final q = entry.value;
        _quotes[entry.key] = QuoteDto(
          id: q.id,
          quoteNumber: q.quoteNumber,
          clientId: q.clientId,
          clientName: client.name,
          title: q.title,
          siteAddress: q.siteAddress,
          status: q.status,
          items: q.items,
          discountPercent: q.discountPercent,
          taxPercent: q.taxPercent,
          validUntilDays: q.validUntilDays,
          issuedAt: q.issuedAt,
          updatedAt: q.updatedAt,
          notes: q.notes,
          scheduledJobId: q.scheduledJobId,
        );
        quotesChanged = true;
      }
    }
    for (final entry in _jobs.entries.toList()) {
      if (entry.value.clientId == client.id &&
          entry.value.clientName != client.name) {
        final j = entry.value;
        _jobs[entry.key] = JobDto(
          id: j.id,
          quoteId: j.quoteId,
          quoteNumber: j.quoteNumber,
          clientId: j.clientId,
          clientName: client.name,
          title: j.title,
          serviceAddress: j.serviceAddress,
          scheduledStart: j.scheduledStart,
          durationMinutes: j.durationMinutes,
          status: j.status,
          siteNotes: j.siteNotes,
          checklist: j.checklist,
        );
        jobsChanged = true;
      }
    }
    _emit(DataChangeEvent.clients);
    if (quotesChanged) {
      _emit(DataChangeEvent.quotes);
    }
    if (jobsChanged) {
      _emit(DataChangeEvent.jobs);
    }
  }

  // Catalog accessors
  List<CatalogItemDto> get catalogItems =>
      _catalogItems.values.toList(growable: false);

  CatalogItemDto? catalogItemById(String id) => _catalogItems[id];

  void putCatalogItem(CatalogItemDto item) {
    _catalogItems[item.id] = item;
    _emit(DataChangeEvent.catalog);
  }

  bool removeCatalogItem(String id) {
    final removed = _catalogItems.remove(id) != null;
    if (removed) {
      _emit(DataChangeEvent.catalog);
    }
    return removed;
  }

  // Quote accessors
  List<QuoteDto> get quotes => _quotes.values.toList(growable: false);

  QuoteDto? quoteById(String id) => _quotes[id];

  void putQuote(QuoteDto quote) {
    _quotes[quote.id] = quote;
    _emit(DataChangeEvent.quotes);
  }

  bool removeQuote(String id) {
    final removed = _quotes.remove(id) != null;
    if (removed) {
      _emit(DataChangeEvent.quotes);
    }
    return removed;
  }

  // Job accessors
  List<JobDto> get jobs => _jobs.values.toList(growable: false);

  JobDto? jobById(String id) => _jobs[id];

  void putJob(JobDto job) {
    _jobs[job.id] = job;
    _emit(DataChangeEvent.jobs);
  }

  void _emit(DataChangeEvent event) {
    if (!_changesController.isClosed) {
      _changesController.add(event);
    }
  }

  Future<void> dispose() => _changesController.close();
}
