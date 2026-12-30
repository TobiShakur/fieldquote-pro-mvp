import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// Live derived KPI snapshot for the Today executive summary strip.
@immutable
final class DashboardKpisEntity extends Equatable {
  const DashboardKpisEntity({
    required this.openPipeline,
    required this.sentPipeline,
    required this.draftPipeline,
    required this.sentCount,
    required this.draftCount,
    required this.winRatePercent,
    required this.approvedCount,
    required this.declinedCount,
    required this.jobsTodayCount,
    required this.jobsTodayCompletedCount,
  });

  final double openPipeline;
  final double sentPipeline;
  final double draftPipeline;
  final int sentCount;
  final int draftCount;
  final double winRatePercent;
  final int approvedCount;
  final int declinedCount;
  final int jobsTodayCount;
  final int jobsTodayCompletedCount;

  @override
  List<Object?> get props => <Object?>[
    openPipeline,
    sentPipeline,
    draftPipeline,
    sentCount,
    draftCount,
    winRatePercent,
    approvedCount,
    declinedCount,
    jobsTodayCount,
    jobsTodayCompletedCount,
  ];
}
