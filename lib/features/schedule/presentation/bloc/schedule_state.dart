import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/dashboard_kpis_entity.dart';
import '../../domain/entities/job_entity.dart';
import '../../domain/entities/job_status.dart';
import '../../domain/errors/schedule_error.dart';

const Object _unset = Object();

/// Immutable state emitted by [ScheduleBloc].
@immutable
final class ScheduleState extends Equatable {
  const ScheduleState({
    this.jobs = const <JobEntity>[],
    this.kpis,
    this.expandedJobIds = const <String>{},
    this.isLoading = false,
    this.updatingJobId,
    this.error,
  });

  final List<JobEntity> jobs;
  final DashboardKpisEntity? kpis;
  final Set<String> expandedJobIds;
  final bool isLoading;
  final String? updatingJobId;
  final ScheduleError? error;

  List<JobEntity> todayJobs(DateTime now) => jobs
      .where(
        (job) =>
            DateFormatter.isSameDay(job.scheduledStart, now) &&
            job.status != JobStatus.completed,
      )
      .toList(growable: false);

  List<JobEntity> todayAllJobs(DateTime now) => jobs
      .where((job) => DateFormatter.isSameDay(job.scheduledStart, now))
      .toList(growable: false);

  List<JobEntity> upcomingJobs(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return jobs
        .where((job) {
          final day = DateTime(
            job.scheduledStart.year,
            job.scheduledStart.month,
            job.scheduledStart.day,
          );
          return day.isAfter(today);
        })
        .toList(growable: false);
  }

  List<JobEntity> completedJobs() => jobs
      .where((job) => job.status == JobStatus.completed)
      .toList(growable: false);

  ScheduleState copyWith({
    List<JobEntity>? jobs,
    Object? kpis = _unset,
    Set<String>? expandedJobIds,
    bool? isLoading,
    Object? updatingJobId = _unset,
    Object? error = _unset,
  }) {
    return ScheduleState(
      jobs: jobs ?? this.jobs,
      kpis: identical(kpis, _unset) ? this.kpis : kpis as DashboardKpisEntity?,
      expandedJobIds: expandedJobIds ?? this.expandedJobIds,
      isLoading: isLoading ?? this.isLoading,
      updatingJobId: identical(updatingJobId, _unset)
          ? this.updatingJobId
          : updatingJobId as String?,
      error: identical(error, _unset) ? this.error : error as ScheduleError?,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    jobs,
    kpis,
    expandedJobIds,
    isLoading,
    updatingJobId,
    error,
  ];
}
