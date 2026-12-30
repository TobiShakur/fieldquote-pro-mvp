import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// Single toggleable inspection or execution task attached to a field job.
@immutable
final class JobChecklistItemEntity extends Equatable {
  const JobChecklistItemEntity({
    required this.id,
    required this.label,
    required this.isCompleted,
  });

  final String id;
  final String label;
  final bool isCompleted;

  JobChecklistItemEntity copyWith({
    String? id,
    String? label,
    bool? isCompleted,
  }) {
    return JobChecklistItemEntity(
      id: id ?? this.id,
      label: label ?? this.label,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => <Object?>[id, label, isCompleted];
}
