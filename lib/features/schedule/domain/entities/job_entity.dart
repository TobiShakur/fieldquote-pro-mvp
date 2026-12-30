import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'job_checklist_item_entity.dart';
import 'job_status.dart';

/// Scheduled field work order displayed on the Today timeline.
@immutable
final class JobEntity extends Equatable {
  const JobEntity({
    required this.id,
    this.quoteId,
    this.quoteNumber,
    required this.clientId,
    required this.clientName,
    required this.title,
    required this.serviceAddress,
    required this.scheduledStart,
    required this.durationMinutes,
    required this.status,
    required this.siteNotes,
    required this.checklist,
  });

  final String id;
  final String? quoteId;
  final String? quoteNumber;
  final String clientId;
  final String clientName;
  final String title;
  final String serviceAddress;
  final DateTime scheduledStart;
  final int durationMinutes;
  final JobStatus status;
  final String siteNotes;
  final List<JobChecklistItemEntity> checklist;

  int get completedChecklistCount =>
      checklist.where((item) => item.isCompleted).length;

  int get totalChecklistCount => checklist.length;

  DateTime get scheduledEnd =>
      scheduledStart.add(Duration(minutes: durationMinutes));

  JobStatus? get nextStatus => switch (status) {
    JobStatus.scheduled => JobStatus.inProgress,
    JobStatus.inProgress => JobStatus.completed,
    JobStatus.completed => null,
  };

  bool isSameDay(DateTime reference) =>
      scheduledStart.year == reference.year &&
      scheduledStart.month == reference.month &&
      scheduledStart.day == reference.day;

  JobEntity copyWith({
    JobStatus? status,
    List<JobChecklistItemEntity>? checklist,
    String? siteNotes,
  }) {
    return JobEntity(
      id: id,
      quoteId: quoteId,
      quoteNumber: quoteNumber,
      clientId: clientId,
      clientName: clientName,
      title: title,
      serviceAddress: serviceAddress,
      scheduledStart: scheduledStart,
      durationMinutes: durationMinutes,
      status: status ?? this.status,
      siteNotes: siteNotes ?? this.siteNotes,
      checklist: checklist ?? this.checklist,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    quoteId,
    quoteNumber,
    clientId,
    clientName,
    title,
    serviceAddress,
    scheduledStart,
    durationMinutes,
    status,
    siteNotes,
    checklist,
  ];
}
