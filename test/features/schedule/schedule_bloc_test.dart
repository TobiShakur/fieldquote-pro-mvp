import 'package:bloc_test/bloc_test.dart';
import 'package:fieldquote_pro_mvp/features/schedule/domain/entities/dashboard_kpis_entity.dart';
import 'package:fieldquote_pro_mvp/features/schedule/domain/entities/job_entity.dart';
import 'package:fieldquote_pro_mvp/features/schedule/domain/entities/job_status.dart';
import 'package:fieldquote_pro_mvp/features/schedule/domain/errors/schedule_error.dart';
import 'package:fieldquote_pro_mvp/features/schedule/domain/repositories/schedule_repository.dart';
import 'package:fieldquote_pro_mvp/features/schedule/presentation/bloc/schedule_actions.dart';
import 'package:fieldquote_pro_mvp/features/schedule/presentation/bloc/schedule_bloc.dart';
import 'package:fieldquote_pro_mvp/features/schedule/presentation/bloc/schedule_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockScheduleRepository extends Mock implements ScheduleRepository {}

void main() {
  late _MockScheduleRepository repo;
  final now = DateTime(2028, 6, 1, 9, 0);

  final sampleJob = JobEntity(
    id: 'job-1',
    clientId: 'cli-1',
    clientName: 'Harborview',
    title: 'Site inspection',
    serviceAddress: '410 Pier Rd',
    scheduledStart: now,
    durationMinutes: 90,
    status: JobStatus.inProgress,
    siteNotes: 'Key at host desk.',
    checklist: const [],
  );

  const sampleKpis = DashboardKpisEntity(
    openPipeline: 5000,
    sentPipeline: 4000,
    draftPipeline: 1000,
    sentCount: 1,
    draftCount: 1,
    winRatePercent: 75,
    approvedCount: 3,
    declinedCount: 1,
    jobsTodayCount: 1,
    jobsTodayCompletedCount: 0,
  );

  setUp(() {
    repo = _MockScheduleRepository();
    when(() => repo.watchChanges()).thenAnswer((_) => const Stream<void>.empty());
  });

  blocTest<ScheduleBloc, ScheduleState>(
    'emits loading then jobs + KPIs keeping active job collapsed by default',
    build: () {
      when(() => repo.fetchJobs()).thenAnswer((_) async => [sampleJob]);
      when(() => repo.fetchKpis()).thenAnswer((_) async => sampleKpis);
      return ScheduleBloc(repository: repo);
    },
    act: (bloc) => bloc.add(const LoadScheduleAction()),
    expect: () => [
      const ScheduleState(isLoading: true),
      ScheduleState(
        jobs: [sampleJob],
        kpis: sampleKpis,
        expandedJobIds: const <String>{},
      ),
    ],
  );

  blocTest<ScheduleBloc, ScheduleState>(
    'ProgressJobStatusAction updates status and refreshes KPIs',
    build: () {
      final done = sampleJob.copyWith(status: JobStatus.completed);
      when(
        () => repo.transitionJobStatus(
          jobId: 'job-1',
          nextStatus: JobStatus.completed,
        ),
      ).thenAnswer((_) async => done);
      when(() => repo.fetchKpis()).thenAnswer(
        (_) async => const DashboardKpisEntity(
          openPipeline: 5000,
          sentPipeline: 4000,
          draftPipeline: 1000,
          sentCount: 1,
          draftCount: 1,
          winRatePercent: 75,
          approvedCount: 3,
          declinedCount: 1,
          jobsTodayCount: 1,
          jobsTodayCompletedCount: 1,
        ),
      );
      return ScheduleBloc(repository: repo);
    },
    seed: () => ScheduleState(jobs: [sampleJob], kpis: sampleKpis),
    act: (bloc) => bloc.add(
      const ProgressJobStatusAction(
        jobId: 'job-1',
        nextStatus: JobStatus.completed,
      ),
    ),
    verify: (bloc) {
      expect(bloc.state.jobs.first.status, JobStatus.completed);
      expect(bloc.state.kpis?.jobsTodayCompletedCount, 1);
      expect(bloc.state.updatingJobId, isNull);
    },
  );

  blocTest<ScheduleBloc, ScheduleState>(
    'emits ScheduleInvalidTransitionError when repository rejects jump',
    build: () {
      when(
        () => repo.transitionJobStatus(
          jobId: 'job-1',
          nextStatus: JobStatus.scheduled,
        ),
      ).thenThrow(
        const ScheduleInvalidTransitionError(
          from: JobStatus.inProgress,
          to: JobStatus.scheduled,
        ),
      );
      return ScheduleBloc(repository: repo);
    },
    seed: () => ScheduleState(jobs: [sampleJob], kpis: sampleKpis),
    act: (bloc) => bloc.add(
      const ProgressJobStatusAction(
        jobId: 'job-1',
        nextStatus: JobStatus.scheduled,
      ),
    ),
    verify: (bloc) {
      expect(bloc.state.error, isA<ScheduleInvalidTransitionError>());
    },
  );
}
