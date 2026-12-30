/// Execution lifecycle state for a scheduled field job.
enum JobStatus {
  scheduled('Scheduled'),
  inProgress('In progress'),
  completed('Completed');

  const JobStatus(this.label);
  final String label;

  static JobStatus fromWire(String? raw) {
    return switch (raw) {
      'inProgress' || 'in_progress' => JobStatus.inProgress,
      'completed' => JobStatus.completed,
      _ => JobStatus.scheduled,
    };
  }
}
