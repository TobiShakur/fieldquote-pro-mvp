import '../entities/dashboard_kpis_entity.dart';
import '../entities/job_entity.dart';
import '../entities/job_status.dart';

/// Abstract contract for reading and mutating scheduled field jobs and KPIs.
abstract interface class ScheduleRepository {
  Future<List<JobEntity>> fetchJobs();
  Future<DashboardKpisEntity> fetchKpis();
  Future<JobEntity> transitionJobStatus({
    required String jobId,
    required JobStatus nextStatus,
  });
  Future<JobEntity> toggleChecklistItem({
    required String jobId,
    required String itemId,
  });
  Stream<void> watchChanges();
}
