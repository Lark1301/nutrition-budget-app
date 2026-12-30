part of 'trends_bloc.dart';

abstract class TrendsEvent extends Equatable {
  const TrendsEvent();

  @override
  List<Object?> get props => [];
}

class LoadTrendsEvent extends TrendsEvent {
  /// Window for the calorie and macro trends, in days (7, 30 or 90). The
  /// on-track streak is always the most recent 7 days within the window.
  /// Null keeps the range the user last picked (7 before the first
  /// pick). Page recreation after a profile switch fires the
  /// default event and must not snap a 30/90/All chip back to 7
  /// (fix26.55, row29 residual).
  final int? rangeDays;

  const LoadTrendsEvent({this.rangeDays});

  @override
  List<Object?> get props => [rangeDays];
}

/// Reloads with the range of the last [LoadTrendsEvent]. For callers outside
/// the page that changed something Trends reads — a goal, a setting, a
/// weight entry. Does nothing before the page's first load, which reads
/// fresh data anyway.
class RefreshTrendsEvent extends TrendsEvent {
  const RefreshTrendsEvent();
}
