import 'package:fieldquote_pro_mvp/core/data/fieldquote_seed_data.dart';
import 'package:fieldquote_pro_mvp/features/quotes/data/models/quote_dto.dart';
import 'package:fieldquote_pro_mvp/features/schedule/domain/entities/job_entity.dart';
import 'package:fieldquote_pro_mvp/features/schedule/domain/entities/job_status.dart';
import 'package:fieldquote_pro_mvp/features/schedule/domain/errors/schedule_error.dart';
import 'package:fieldquote_pro_mvp/features/schedule/domain/usecases/compute_dashboard_kpis_usecase.dart';
import 'package:fieldquote_pro_mvp/features/schedule/domain/usecases/transition_job_status_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const computeKpis = ComputeDashboardKpisUseCase();
  const transitionJob = TransitionJobStatusUseCase();

  test('seeded KPIs compute 75% win rate and 3 jobs today relative to clock', () {
    DateTime clock() => DateTime(2030, 6, 15, 10, 0);
    final seed = FieldQuoteSeedData.build(clock);
    final quotes = seed.quotes.values.map((q) => q.toEntity()).toList();
    final jobs = seed.jobs.values.map((j) => j.toEntity()).toList();

    final kpis = computeKpis(quotes: quotes, jobs: jobs, now: clock());

    expect(kpis.approvedCount, 3);
    expect(kpis.declinedCount, 1);
    expect(kpis.winRatePercent, 75.0);
    expect(kpis.jobsTodayCount, 3);
    expect(kpis.jobsTodayCompletedCount, 1);
    expect(kpis.sentCount, 2);
    expect(kpis.draftCount, 2);
    expect(kpis.openPipeline, greaterThan(0));
  });

  test('win rate returns 0.0 safely when zero quotes decided', () {
    final kpis = computeKpis(
      quotes: const [],
      jobs: const [],
      now: DateTime(2030, 6, 15),
    );
    expect(kpis.winRatePercent, 0.0);
    expect(kpis.openPipeline, 0.0);
    expect(kpis.jobsTodayCount, 0);
  });

  test('tomorrow jobs are excluded from jobsTodayCount', () {
    final now = DateTime(2030, 6, 15, 9, 0);
    final tomorrowJob = JobEntity(
      id: 'j1',
      clientId: 'c1',
      clientName: 'Client',
      title: 'Checkup',
      serviceAddress: '123 Main St',
      scheduledStart: DateTime(2030, 6, 16, 9, 0),
      durationMinutes: 60,
      status: JobStatus.scheduled,
      siteNotes: '',
      checklist: const [],
    );
    final kpis = computeKpis(quotes: const [], jobs: [tomorrowJob], now: now);
    expect(kpis.jobsTodayCount, 0);
  });

  test('allows sequential scheduled -> inProgress -> completed transitions', () {
    expect(
      transitionJob(
        current: JobStatus.scheduled,
        target: JobStatus.inProgress,
      ),
      JobStatus.inProgress,
    );
    expect(
      transitionJob(
        current: JobStatus.inProgress,
        target: JobStatus.completed,
      ),
      JobStatus.completed,
    );
  });

  test('rejects skipping scheduled -> completed and regressing completed -> inProgress', () {
    expect(
      () => transitionJob(
        current: JobStatus.scheduled,
        target: JobStatus.completed,
      ),
      throwsA(isA<ScheduleInvalidTransitionError>()),
    );
    expect(
      () => transitionJob(
        current: JobStatus.completed,
        target: JobStatus.inProgress,
      ),
      throwsA(isA<ScheduleInvalidTransitionError>()),
    );
  });

  test('seed dates are strictly relative to injected clock year', () {
    final futureYear = 2031;
    final seed = FieldQuoteSeedData.build(() => DateTime(futureYear, 9, 20, 8, 0));
    final firstQuote = QuoteDto.fromMap(seed.quotes.values.first.toMap());
    expect(firstQuote.issuedAt.year, futureYear);
    expect(seed.jobs['job-001']!.scheduledStart.year, futureYear);
    expect(seed.jobs['job-001']!.scheduledStart.month, 9);
    expect(seed.jobs['job-001']!.scheduledStart.day, 20);
  });
}
