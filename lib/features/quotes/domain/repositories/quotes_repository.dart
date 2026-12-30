import '../../../schedule/domain/entities/job_entity.dart';
import '../entities/quote_entity.dart';
import '../entities/quote_line_item_entity.dart';
import '../entities/quote_status.dart';

/// Abstract contract for managing quotes, lifecycle transitions, and scheduling.
abstract interface class QuotesRepository {
  Future<List<QuoteEntity>> fetchQuotes({QuoteStatus? status});
  Future<QuoteEntity> fetchQuoteById(String quoteId);
  Future<QuoteEntity> saveDraft({
    String? existingId,
    required String clientId,
    required String title,
    required String siteAddress,
    required List<QuoteLineItemEntity> items,
    required double discountPercent,
    required double taxPercent,
    required int validUntilDays,
    required String notes,
  });
  Future<QuoteEntity> transitionStatus({
    required String quoteId,
    required QuoteStatus target,
  });
  Future<JobEntity> scheduleJobFromQuote({
    required String quoteId,
    DateTime? preferredStart,
  });
  Future<void> deleteDraft(String quoteId);
  Stream<void> watchChanges();
}
