import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../domain/entities/dashboard_kpis_entity.dart';
import '../../domain/entities/job_entity.dart';
import '../../domain/errors/schedule_error.dart';
import '../../domain/repositories/schedule_repository.dart';
import 'schedule_actions.dart';
import 'schedule_state.dart';

/// Pure-Dart BLoC driving the Today KPIs, dispatch timeline, and checklists.
final class ScheduleBloc extends Bloc<ScheduleAction, ScheduleState> {
  ScheduleBloc({
    required this._repository,
    bool subscribeToChanges = true,
  }) : super(const ScheduleState()) {
    on<LoadScheduleAction>(_onLoadSchedule);
    on<ScheduleExternalChangeAction>(_onExternalChange);
    on<ToggleJobExpandedAction>(_onToggleExpanded);
    on<ProgressJobStatusAction>(_onProgressStatus);
    on<ToggleChecklistItemAction>(_onToggleChecklist);
    on<ClearScheduleErrorAction>(_onClearError);

    if (subscribeToChanges) {
      _changesSub = _repository.watchChanges().listen((_) {
        if (!isClosed) {
          add(const ScheduleExternalChangeAction());
        }
      });
    }
  }

  final ScheduleRepository _repository;
  StreamSubscription<void>? _changesSub;

  Future<void> _onLoadSchedule(
    LoadScheduleAction event,
    Emitter<ScheduleState> emit,
  ) async {
    if (state.jobs.isEmpty && !event.isRefresh) {
      emit(state.copyWith(isLoading: true, error: null));
    }
    try {
      final results = await Future.wait<Object>(<Future<Object>>[
        _repository.fetchJobs(),
        _repository.fetchKpis(),
      ]);
      final jobs = results[0] as List<JobEntity>;
      final kpis = results[1] as DashboardKpisEntity;

      emit(
        state.copyWith(
          jobs: jobs,
          kpis: kpis,
          isLoading: false,
          error: null,
        ),
      );
    } on ScheduleError catch (error) {
      emit(state.copyWith(isLoading: false, error: error));
    } on Object {
      emit(
        state.copyWith(
          isLoading: false,
          error: const ScheduleUnexpectedError('load_failed'),
        ),
      );
    }
  }

  Future<void> _onExternalChange(
    ScheduleExternalChangeAction event,
    Emitter<ScheduleState> emit,
  ) async {
    try {
      final results = await Future.wait<Object>(<Future<Object>>[
        _repository.fetchJobs(),
        _repository.fetchKpis(),
      ]);
      emit(
        state.copyWith(
          jobs: results[0] as List<JobEntity>,
          kpis: results[1] as DashboardKpisEntity,
          isLoading: false,
        ),
      );
    } on ScheduleError catch (error) {
      emit(state.copyWith(error: error));
    } on Object {
      emit(
        state.copyWith(
          error: const ScheduleUnexpectedError('refresh_failed'),
        ),
      );
    }
  }

  void _onToggleExpanded(
    ToggleJobExpandedAction event,
    Emitter<ScheduleState> emit,
  ) {
    final next = Set<String>.of(state.expandedJobIds);
    if (!next.add(event.jobId)) {
      next.remove(event.jobId);
    }
    emit(state.copyWith(expandedJobIds: next));
  }

  Future<void> _onProgressStatus(
    ProgressJobStatusAction event,
    Emitter<ScheduleState> emit,
  ) async {
    if (state.updatingJobId != null) return;
    emit(state.copyWith(updatingJobId: event.jobId, error: null));
    try {
      final updated = await _repository.transitionJobStatus(
        jobId: event.jobId,
        nextStatus: event.nextStatus,
      );
      final kpis = await _repository.fetchKpis();
      final nextJobs = state.jobs
          .map((job) => job.id == updated.id ? updated : job)
          .toList(growable: false);
      emit(
        state.copyWith(
          jobs: nextJobs,
          kpis: kpis,
          updatingJobId: null,
          error: null,
        ),
      );
    } on ScheduleError catch (error) {
      emit(state.copyWith(updatingJobId: null, error: error));
    } on Object {
      emit(
        state.copyWith(
          updatingJobId: null,
          error: const ScheduleUnexpectedError('transition_failed'),
        ),
      );
    }
  }

  Future<void> _onToggleChecklist(
    ToggleChecklistItemAction event,
    Emitter<ScheduleState> emit,
  ) async {
    try {
      final updated = await _repository.toggleChecklistItem(
        jobId: event.jobId,
        itemId: event.itemId,
      );
      final nextJobs = state.jobs
          .map((job) => job.id == updated.id ? updated : job)
          .toList(growable: false);
      emit(state.copyWith(jobs: nextJobs, error: null));
    } on ScheduleError catch (error) {
      emit(state.copyWith(error: error));
    } on Object {
      emit(
        state.copyWith(
          error: const ScheduleUnexpectedError('checklist_failed'),
        ),
      );
    }
  }

  void _onClearError(
    ClearScheduleErrorAction event,
    Emitter<ScheduleState> emit,
  ) {
    emit(state.copyWith(error: null));
  }

  @override
  Future<void> close() async {
    await _changesSub?.cancel();
    return super.close();
  }
}
