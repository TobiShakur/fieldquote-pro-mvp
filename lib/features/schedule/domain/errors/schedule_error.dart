import '../../../../core/errors/fieldquote_error.dart';
import '../entities/job_status.dart';

/// Typed errors emitted by the schedule domain and repository.
sealed class ScheduleError implements FieldQuoteError {
  const ScheduleError();
}

final class ScheduleInvalidTransitionError extends ScheduleError {
  const ScheduleInvalidTransitionError({
    required this.from,
    required this.to,
  });

  final JobStatus from;
  final JobStatus to;

  @override
  String get dialogTitle => 'Invalid job status change';

  @override
  String get dialogText =>
      'Jobs must progress sequentially from Scheduled to In progress to Completed.';
}

final class ScheduleJobNotFoundError extends ScheduleError {
  const ScheduleJobNotFoundError(this.jobId);

  final String jobId;

  @override
  String get dialogTitle => 'Job not found';

  @override
  String get dialogText =>
      'This scheduled job could no longer be found. Refresh the timeline and try again.';
}

final class ScheduleUnexpectedError extends ScheduleError {
  const ScheduleUnexpectedError(this.detail);

  final String detail;

  @override
  String get dialogTitle => 'Schedule error';

  @override
  String get dialogText =>
      'Unable to update the schedule right now. Please try again.';
}
