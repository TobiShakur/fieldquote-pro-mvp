import '../../../../core/utils/domain_bounds.dart';
import '../../domain/entities/job_checklist_item_entity.dart';

/// Null-safe DTO for [JobChecklistItemEntity].
final class JobChecklistItemDto {
  const JobChecklistItemDto({
    required this.id,
    required this.label,
    required this.isCompleted,
  });

  factory JobChecklistItemDto.fromMap(Map<String, dynamic> map) {
    return JobChecklistItemDto(
      id: DomainBounds.safeString(
        map['id'],
        maxLength: DomainBounds.maxShortTextLength,
      ),
      label: DomainBounds.safeString(
        map['label'],
        maxLength: DomainBounds.maxShortTextLength * 2,
      ),
      isCompleted:
          map['isCompleted'] is bool ? map['isCompleted'] as bool : false,
    );
  }

  factory JobChecklistItemDto.fromEntity(JobChecklistItemEntity entity) {
    return JobChecklistItemDto(
      id: entity.id,
      label: entity.label,
      isCompleted: entity.isCompleted,
    );
  }

  final String id;
  final String label;
  final bool isCompleted;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'id': id,
    'label': label,
    'isCompleted': isCompleted,
  };

  JobChecklistItemEntity toEntity() => JobChecklistItemEntity(
    id: id,
    label: label,
    isCompleted: isCompleted,
  );
}
