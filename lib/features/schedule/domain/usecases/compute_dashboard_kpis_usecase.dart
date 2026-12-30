import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/domain_bounds.dart';
import '../../../quotes/domain/entities/quote_entity.dart';
import '../../../quotes/domain/entities/quote_status.dart';
import '../entities/dashboard_kpis_entity.dart';
import '../entities/job_entity.dart';
import '../entities/job_status.dart';

/// Pure Dart KPI and Win Rate calculation using integer-cent summation.
final class ComputeDashboardKpisUseCase {
  const ComputeDashboardKpisUseCase();

  DashboardKpisEntity call({
    required List<QuoteEntity> quotes,
    required List<JobEntity> jobs,
    required DateTime now,
  }) {
    var sentCents = 0;
    var draftCents = 0;
    var sentCount = 0;
    var draftCount = 0;
    var approvedCount = 0;
    var declinedCount = 0;

    for (final quote in quotes) {
      final total = quote.totals.grandTotal;
      final cents = total.isFinite && total >= 0
          ? CurrencyFormatter.toCents(total)
          : 0;
      switch (quote.status) {
        case QuoteStatus.sent:
          sentCents = (sentCents + cents).clamp(0, DomainBounds.maxAccumulatedCents);
          sentCount++;
        case QuoteStatus.draft:
          draftCents = (draftCents + cents).clamp(0, DomainBounds.maxAccumulatedCents);
          draftCount++;
        case QuoteStatus.approved:
          approvedCount++;
        case QuoteStatus.declined:
          declinedCount++;
      }
    }

    final decidedCount = approvedCount + declinedCount;
    final winRate = decidedCount == 0
        ? 0.0
        : ((approvedCount / decidedCount) * 1000).round() / 10.0;

    var jobsTodayCount = 0;
    var jobsTodayCompletedCount = 0;
    for (final job in jobs) {
      if (DateFormatter.isSameDay(job.scheduledStart, now)) {
        jobsTodayCount++;
        if (job.status == JobStatus.completed) {
          jobsTodayCompletedCount++;
        }
      }
    }

    return DashboardKpisEntity(
      openPipeline: CurrencyFormatter.fromCents(sentCents + draftCents),
      sentPipeline: CurrencyFormatter.fromCents(sentCents),
      draftPipeline: CurrencyFormatter.fromCents(draftCents),
      sentCount: sentCount,
      draftCount: draftCount,
      winRatePercent: winRate,
      approvedCount: approvedCount,
      declinedCount: declinedCount,
      jobsTodayCount: jobsTodayCount,
      jobsTodayCompletedCount: jobsTodayCompletedCount,
    );
  }
}
