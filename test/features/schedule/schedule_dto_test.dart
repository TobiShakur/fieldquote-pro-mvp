import 'package:fieldquote_pro_mvp/features/schedule/data/models/job_checklist_item_dto.dart';
import 'package:fieldquote_pro_mvp/features/schedule/data/models/job_dto.dart';
import 'package:fieldquote_pro_mvp/features/schedule/domain/entities/job_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('JobChecklistItemDto round-trips cleanly and falls back on empty map', () {
    final fallback = JobChecklistItemDto.fromMap(const {});
    expect(fallback.id, '');
    expect(fallback.label, '');
    expect(fallback.isCompleted, isFalse);

    const original = JobChecklistItemDto(
      id: 'chk-1',
      label: 'Check breaker lock-out',
      isCompleted: true,
    );
    final restored = JobChecklistItemDto.fromMap(original.toMap());
    expect(restored.toEntity(), original.toEntity());
  });

  test('JobDto round-trips cleanly and clamps duration/status fallbacks', () {
    final fallbackNow = DateTime(2029, 1, 5, 10, 0);
    final fallback = JobDto.fromMap(
      const {'status': 'unknown_state', 'durationMinutes': 5},
      fallbackNow: fallbackNow,
    );
    expect(fallback.status, JobStatus.scheduled);
    expect(fallback.durationMinutes, 15);
    expect(fallback.scheduledStart, fallbackNow);

    final original = JobDto(
      id: 'job-99',
      quoteId: 'q-2041',
      quoteNumber: 'FQ-2041',
      clientId: 'cli-1',
      clientName: 'Harborview',
      title: 'RTU check',
      serviceAddress: '410 Pier Rd',
      scheduledStart: fallbackNow,
      durationMinutes: 120,
      status: JobStatus.inProgress,
      siteNotes: 'Key at host desk',
      checklist: const [
        JobChecklistItemDto(id: 'c1', label: 'Task A', isCompleted: true),
      ],
    );
    final restored = JobDto.fromMap(original.toMap());
    expect(restored.toEntity(), original.toEntity());

    final capped = JobDto.fromMap(<String, dynamic>{
      'durationMinutes': 9999,
      'checklist': List<Map<String, dynamic>>.generate(
        60,
        (i) => <String, dynamic>{'id': 'c$i', 'label': 'Step $i'},
      ),
    });
    expect(capped.durationMinutes, 1440);
    expect(capped.checklist.length, 50);
  });
}
