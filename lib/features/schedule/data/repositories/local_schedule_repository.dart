import '../../../../core/data/data_change_event.dart';
import '../../../../core/data/fieldquote_store.dart';
import '../../domain/entities/dashboard_kpis_entity.dart';
import '../../domain/entities/job_entity.dart';
import '../../domain/entities/job_status.dart';
import '../../domain/errors/schedule_error.dart';
import '../../domain/repositories/schedule_repository.dart';
import '../../domain/usecases/compute_dashboard_kpis_usecase.dart';
import '../../domain/usecases/transition_job_status_usecase.dart';
import '../models/job_dto.dart';

/// In-memory reactive [ScheduleRepository] backed by [FieldQuoteStore].
final class LocalScheduleRepository implements ScheduleRepository {
  LocalScheduleRepository({
    required this._store,
    this._computeKpis = const ComputeDashboardKpisUseCase(),
    this._transitionStatus = const TransitionJobStatusUseCase(),
  });

  final FieldQuoteStore _store;
  final ComputeDashboardKpisUseCase _computeKpis;
  final TransitionJobStatusUseCase _transitionStatus;

  @override
  Future<List<JobEntity>> fetchJobs() async {
    final jobs = _store.jobs.map((dto) => dto.toEntity()).toList()
      ..sort((a, b) => a.scheduledStart.compareTo(b.scheduledStart));
    return jobs;
  }

  @override
  Future<DashboardKpisEntity> fetchKpis() async {
    final quotes = _store.quotes.map((dto) => dto.toEntity()).toList();
    final jobs = _store.jobs.map((dto) => dto.toEntity()).toList();
    return _computeKpis(quotes: quotes, jobs: jobs, now: _store.now());
  }

  @override
  Future<JobEntity> transitionJobStatus({
    required String jobId,
    required JobStatus nextStatus,
  }) async {
    final existing = _store.jobById(jobId);
    if (existing == null) {
      throw ScheduleJobNotFoundError(jobId);
    }
    final validated = _transitionStatus(
      current: existing.status,
      target: nextStatus,
    );
    final updated = existing.toEntity().copyWith(status: validated);
    _store.putJob(JobDto.fromEntity(updated));
    return updated;
  }

  @override
  Future<JobEntity> toggleChecklistItem({
    required String jobId,
    required String itemId,
  }) async {
    final existing = _store.jobById(jobId);
    if (existing == null) {
      throw ScheduleJobNotFoundError(jobId);
    }
    final entity = existing.toEntity();
    final updatedChecklist = entity.checklist.map((item) {
      if (item.id == itemId) {
        return item.copyWith(isCompleted: !item.isCompleted);
      }
      return item;
    }).toList();
    final updated = entity.copyWith(checklist: updatedChecklist);
    _store.putJob(JobDto.fromEntity(updated));
    return updated;
  }

  @override
  Stream<void> watchChanges() => _store.changes.where(
    (event) =>
        event == DataChangeEvent.jobs || event == DataChangeEvent.quotes,
  );
}
