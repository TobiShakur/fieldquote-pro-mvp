import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../domain/entities/job_status.dart';

/// Actions accepted by [ScheduleBloc].
@immutable
sealed class ScheduleAction extends Equatable {
  const ScheduleAction();

  @override
  List<Object?> get props => const <Object?>[];
}

final class LoadScheduleAction extends ScheduleAction {
  const LoadScheduleAction({this.isRefresh = false});
  final bool isRefresh;

  @override
  List<Object?> get props => <Object?>[isRefresh];
}

final class ToggleJobExpandedAction extends ScheduleAction {
  const ToggleJobExpandedAction(this.jobId);
  final String jobId;

  @override
  List<Object?> get props => <Object?>[jobId];
}

final class ProgressJobStatusAction extends ScheduleAction {
  const ProgressJobStatusAction({
    required this.jobId,
    required this.nextStatus,
  });

  final String jobId;
  final JobStatus nextStatus;

  @override
  List<Object?> get props => <Object?>[jobId, nextStatus];
}

final class ToggleChecklistItemAction extends ScheduleAction {
  const ToggleChecklistItemAction({
    required this.jobId,
    required this.itemId,
  });

  final String jobId;
  final String itemId;

  @override
  List<Object?> get props => <Object?>[jobId, itemId];
}

final class ClearScheduleErrorAction extends ScheduleAction {
  const ClearScheduleErrorAction();
}

final class ScheduleExternalChangeAction extends ScheduleAction {
  const ScheduleExternalChangeAction();
}
