part of 'trends_bloc.dart';

abstract class TrendsState extends Equatable {
  const TrendsState();

  @override
  List<Object?> get props => [];
}

class TrendsInitial extends TrendsState {
  const TrendsInitial();
}

class TrendsLoading extends TrendsState {
  const TrendsLoading();
}

class TrendsLoaded extends TrendsState {
  final int rangeDays; // the selected range chip: 7, 30, 90, or 0 for "All"
  final int windowDays; // effective span the charts plot over (resolved "All")
  final List<TrackedDayEntity> days; // tracked days over the selected window
  final List<TrackedDayEntity> priorWeek; // the 7 days before this week
  final List<WeightLogEntity> weight; // full weight history, windowed in the UI
  final BodyWeightUnit bodyWeightUnit;
  final double? targetWeightKg; // user's #119 target, for the chart reference
  // Drinking-source water ml per logical day (quick-water entries
  // + meal liquids at water-content ratio, food moisture excluded)
  // — the diary chip's numerator, not total water.
  final Map<DateTime, int> waterByDay;
  final int waterGoalMl;
  // Whether waterGoalMl is the user's stored override rather than
  // the EFSA-derived drinking seed (goal-source caption).
  final bool waterGoalIsCustom;
  // #1306: water amounts follow the food unit preference (ml / fl oz).
  final bool usesImperialFoodUnits;
  // Per-day macro/alcohol energy composition (kcal) for the stacked
  // bars, from the same live intakes as [days]. Missing day = no
  // record (never zero-filled). Display only: streak and daily
  // averages do not read this.
  final Map<DateTime, DailyEnergyComposition> energyCompositionByDay;
  // Entries in the window whose energy is unknown (P0-02): trend
  // totals are known lower bounds, never plain zeros.
  final int unknownEnergyCount;
  // Logical today under the configured day boundary (fix26.41
  // row22): chart windows anchor here, not the calendar day, so
  // before the boundary hour the last bar is the logical today
  // the diary shows. Null in seeded tests = calendar today.
  final DateTime? logicalToday;

  const TrendsLoaded({
    required this.rangeDays,
    required this.windowDays,
    required this.days,
    required this.priorWeek,
    required this.weight,
    required this.bodyWeightUnit,
    required this.targetWeightKg,
    required this.waterByDay,
    required this.waterGoalMl,
    this.waterGoalIsCustom = false,
    this.usesImperialFoodUnits = false,
    this.energyCompositionByDay = const {},
    this.unknownEnergyCount = 0,
    this.logicalToday,
  });

  @override
  List<Object?> get props => [
    rangeDays,
    windowDays,
    days,
    priorWeek,
    weight,
    bodyWeightUnit,
    targetWeightKg,
    waterByDay,
    waterGoalMl,
    waterGoalIsCustom,
    usesImperialFoodUnits,
    energyCompositionByDay,
    unknownEnergyCount,
    logicalToday,
  ];
}

class TrendsFailed extends TrendsState {
  final String message;

  const TrendsFailed(this.message);

  @override
  List<Object?> get props => [message];
}
