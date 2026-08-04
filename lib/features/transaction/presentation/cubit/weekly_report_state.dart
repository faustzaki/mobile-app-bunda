import 'package:equatable/equatable.dart';
import '../../domain/entities/weekly_summary.dart';

abstract class WeeklyReportState extends Equatable {
  const WeeklyReportState();

  @override
  List<Object?> get props => [];
}

class WeeklyReportInitial extends WeeklyReportState {}

class WeeklyReportLoading extends WeeklyReportState {}

class WeeklyReportLoaded extends WeeklyReportState {
  final WeeklySummary summary;

  const WeeklyReportLoaded(this.summary);

  @override
  List<Object?> get props => [summary];
}

class WeeklyReportError extends WeeklyReportState {
  final String message;

  const WeeklyReportError(this.message);

  @override
  List<Object?> get props => [message];
}
