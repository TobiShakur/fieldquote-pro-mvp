import '../entities/job_status.dart';
import '../errors/schedule_error.dart';

/// Enforces strictly sequential progression: Scheduled -> In Progress -> Completed.
final class TransitionJobStatusUseCase {
  const TransitionJobStatusUseCase();

  JobStatus call({
    required JobStatus current,
    required JobStatus target,
  }) {
    final isAllowed = switch ((current, target)) {
      (JobStatus.scheduled, JobStatus.inProgress) => true,
      (JobStatus.inProgress, JobStatus.completed) => true,
      _ => false,
    };

    if (!isAllowed) {
      throw ScheduleInvalidTransitionError(from: current, to: target);
    }
    return target;
  }
}
