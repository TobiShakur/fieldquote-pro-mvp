import '../../../../core/utils/domain_bounds.dart';
import '../../domain/entities/job_entity.dart';
import '../../domain/entities/job_status.dart';
import 'job_checklist_item_dto.dart';

/// Null-safe DTO for [JobEntity].
final class JobDto {
  const JobDto({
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

  factory JobDto.fromMap(
    Map<String, dynamic> map, {
    DateTime? fallbackNow,
  }) {
    final now = fallbackNow ?? DateTime.now();
    final parsedStart = map['scheduledStart'] is String
        ? DateTime.tryParse(map['scheduledStart'] as String)
        : null;
    final rawChecklist = map['checklist'] is List<dynamic>
        ? map['checklist'] as List<dynamic>
        : const <dynamic>[];
    final statusWire = map['status'] is String ? map['status'] as String : null;

    return JobDto(
      id: DomainBounds.safeString(
        map['id'],
        maxLength: DomainBounds.maxShortTextLength,
      ),
      quoteId: map['quoteId'] is String
          ? DomainBounds.safeString(
              map['quoteId'],
              maxLength: DomainBounds.maxShortTextLength,
            )
          : null,
      quoteNumber: map['quoteNumber'] is String
          ? DomainBounds.safeString(map['quoteNumber'], maxLength: 32)
          : null,
      clientId: DomainBounds.safeString(
        map['clientId'],
        maxLength: DomainBounds.maxShortTextLength,
      ),
      clientName: DomainBounds.safeString(
        map['clientName'],
        maxLength: DomainBounds.maxShortTextLength,
      ),
      title: DomainBounds.safeString(
        map['title'],
        maxLength: DomainBounds.maxShortTextLength * 2,
      ),
      serviceAddress: DomainBounds.safeString(
        map['serviceAddress'],
        maxLength: DomainBounds.maxShortTextLength * 2,
      ),
      scheduledStart: parsedStart ?? now,
      durationMinutes: DomainBounds.safeClampedInt(
        map['durationMinutes'],
        fallback: 60,
        min: DomainBounds.minDurationMinutes,
        max: DomainBounds.maxDurationMinutes,
      ),
      status: JobStatus.fromWire(statusWire),
      siteNotes: DomainBounds.safeString(map['siteNotes']),
      checklist: rawChecklist
          .whereType<Map<String, dynamic>>()
          .take(DomainBounds.maxChecklistItems)
          .map(JobChecklistItemDto.fromMap)
          .toList(),
    );
  }

  factory JobDto.fromEntity(JobEntity entity) {
    return JobDto(
      id: entity.id,
      quoteId: entity.quoteId,
      quoteNumber: entity.quoteNumber,
      clientId: entity.clientId,
      clientName: entity.clientName,
      title: entity.title,
      serviceAddress: entity.serviceAddress,
      scheduledStart: entity.scheduledStart,
      durationMinutes: entity.durationMinutes,
      status: entity.status,
      siteNotes: entity.siteNotes,
      checklist: entity.checklist.map(JobChecklistItemDto.fromEntity).toList(),
    );
  }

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
  final List<JobChecklistItemDto> checklist;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'id': id,
    'quoteId': quoteId,
    'quoteNumber': quoteNumber,
    'clientId': clientId,
    'clientName': clientName,
    'title': title,
    'serviceAddress': serviceAddress,
    'scheduledStart': scheduledStart.toIso8601String(),
    'durationMinutes': durationMinutes,
    'status': status.name,
    'siteNotes': siteNotes,
    'checklist': checklist.map((item) => item.toMap()).toList(),
  };

  JobEntity toEntity() => JobEntity(
    id: id,
    quoteId: quoteId,
    quoteNumber: quoteNumber,
    clientId: clientId,
    clientName: clientName,
    title: title,
    serviceAddress: serviceAddress,
    scheduledStart: scheduledStart,
    durationMinutes: durationMinutes,
    status: status,
    siteNotes: siteNotes,
    checklist: checklist.map((item) => item.toEntity()).toList(),
  );
}
