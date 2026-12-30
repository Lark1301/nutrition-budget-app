import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:opennutritracker/core/data/repository/intake_repository.dart';
import 'package:opennutritracker/core/domain/entity/body_weight_unit_entity.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/entity/tracked_day_entity.dart';
import 'package:opennutritracker/core/domain/entity/weight_log_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_tracked_day_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_user_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_water_intake_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_weight_log_usecase.dart';
import 'package:opennutritracker/core/utils/calc/calendar_day_calc.dart';
import 'package:opennutritracker/core/utils/calc/day_boundary_calc.dart';
import 'package:opennutritracker/core/utils/tracked_day_lock.dart';
import 'package:opennutritracker/features/trends/presentation/bloc/trends_live_totals.dart';

part 'trends_event.dart';
part 'trends_state.dart';

class TrendsBloc extends Bloc<TrendsEvent, TrendsState> {
  final GetTrackedDayUsecase _getTrackedDayUsecase;
  final GetWeightLogUsecase _getWeightLogUsecase;
  final GetUserUsecase _getUserUsecase;
  final GetConfigUsecase _getConfigUsecase;
  final GetWaterIntakeUsecase _getWaterIntakeUsecase;
  final IntakeRepository _intakeRepository;

  /// The range of the last [LoadTrendsEvent], so a [RefreshTrendsEvent]
  /// keeps the chip the user picked. Null until the page first loads.
  int? _rangeDays;

  TrendsBloc(
    this._getTrackedDayUsecase,
    this._getWeightLogUsecase,
    this._getUserUsecase,
    this._getConfigUsecase,
    this._getWaterIntakeUsecase,
    this._intakeRepository,
  ) : super(const TrendsInitial()) {
    on<RefreshTrendsEvent>((event, emit) {
      final rangeDays = _rangeDays;
      if (rangeDays != null) add(LoadTrendsEvent(rangeDays: rangeDays));
    });

    on<LoadTrendsEvent>((event, emit) async {
      final stamp = ProfileStamp.now();
      final rangeDays = event.rangeDays ?? _rangeDays ?? 7;
      _rangeDays = rangeDays;
      emit(const TrendsLoading());
      try {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        // Today's tracked day is stamped with the time it was created, so the
        // range end must cover the whole day or today drops out of the result
        // (the range filter is inclusive but compares against this instant).
        final endOfToday = DateTime(now.year, now.month, now.day, 23, 59, 59);
        // rangeDays 0 is the "All" chip: pull a wide window and let the actual
        // span fall out of the earliest data point below.
        final isAll = rangeDays == 0;
        final fetchDays = isAll ? 3650 : rangeDays;
        var days = await _getTrackedDayUsecase.getTrackedDaysByRange(
          today.subtract(Duration(days: fetchDays - 1)),
          endOfToday,
        );
        // The full weight history; the chart windows it for display. This
        // mirrors the weight-history screen, so a reading from weeks ago
        // still shows once the range is wide enough to include it.
        final weight = await _getWeightLogUsecase.getAllEntries();
        weight.sort((a, b) => a.date.compareTo(b.date));
        // The 7 days before this week, for a week-over-week consistency delta.
        var priorWeek = await _getTrackedDayUsecase.getTrackedDaysByRange(
          today.subtract(const Duration(days: 13)),
          DateTime(now.year, now.month, now.day - 7, 23, 59, 59),
        );
        final user = await _getUserUsecase.getUserData();
        final config = await _getConfigUsecase.getConfig();

        // GY 2026-12-24: trend totals live from intakes, same
        // aggregation as the diary. The TrackedDay snapshot can lag
        // within a session (copy/combo/share/edit paths), which put
        // today at 586 kcal against the diary's 1668 and zeroed the
        // streak. Goals still come from the snapshot rows.
        final offsetMinutes = config.dayStartOffsetTotalMinutes;
        final allIntakes = (await _intakeRepository.getAllIntakesDBO())
            .map(IntakeEntity.fromIntakeDBO)
            .toList();
        List<IntakeEntity> inWindow(DateTime from, DateTime to) {
          final fromKey = DayBoundaryCalc.dayKeyOf(from, offsetMinutes);
          final toKey = DayBoundaryCalc.dayKeyOf(to, offsetMinutes);
          return allIntakes.where((i) {
            final k = DayBoundaryCalc.dayKeyOf(i.dateTime, offsetMinutes);
            return k.compareTo(fromKey) >= 0 && k.compareTo(toKey) <= 0;
          }).toList();
        }

        final windowIntakes = inWindow(
          today.subtract(Duration(days: fetchDays - 1)),
          today,
        );
        days = liveTrackedDays(
          snapshotDays: days,
          intakes: windowIntakes,
          dayStartOffsetMinutes: offsetMinutes,
        );
        final energyCompositionByDay = dailyEnergyComposition(
          intakes: windowIntakes,
          dayStartOffsetMinutes: offsetMinutes,
        );
        priorWeek = liveTrackedDays(
          snapshotDays: priorWeek,
          intakes: inWindow(
            today.subtract(const Duration(days: 13)),
            today.subtract(const Duration(days: 7)),
          ),
          dayStartOffsetMinutes: offsetMinutes,
        );

        // Drinking water per logical day, same source as the diary
        // chip: quick-water entries + meal liquids at water-content
        // ratio (food moisture excluded), day-start offset applied.
        // Quick entries alone by calendar day understated days whose
        // water came as meal liquids (BUILD-17 residuals 2+4).
        final waterEntries = await _getWaterIntakeUsecase.getAllEntries();
        final waterByDay = drinkingWaterMlByDay(
          waterEntries: waterEntries,
          intakes: windowIntakes,
          dayStartOffsetMinutes: offsetMinutes,
        );

        // For a fixed chip the window is the chip; for "All" it stretches back
        // to exactly the earliest data point (across days, weight, and water)
        // so the charts begin at the first entry rather than padding empty
        // days in front of it. A 2-day floor keeps a single entry renderable.
        int windowDays;
        if (!isAll) {
          windowDays = rangeDays;
        } else {
          DateTime? earliest;
          void consider(DateTime d) {
            if (earliest == null || d.isBefore(earliest!)) earliest = d;
          }

          for (final d in days) {
            consider(DateTime(d.day.year, d.day.month, d.day.day));
          }
          for (final w in weight) {
            consider(DateTime(w.date.year, w.date.month, w.date.day));
          }
          for (final k in waterByDay.keys) {
            consider(k);
          }
          // Calendar days, not elapsed 24-hour spans: across a spring-forward
          // `difference().inDays` comes out one short and the window would
          // start the day after the earliest entry (#1207).
          windowDays = earliest == null
              ? 30 // no data yet: a sensible empty-chart width
              : (CalendarDayCalc.daysBetween(earliest!, today) + 1).clamp(
                  2,
                  3650,
                );
        }

        if (!stamp.isCurrent) return;
        emit(
          TrendsLoaded(
            rangeDays: rangeDays,
            windowDays: windowDays,
            days: days,
            priorWeek: priorWeek,
            weight: weight,
            bodyWeightUnit: config.bodyWeightUnit,
            targetWeightKg: user.targetWeightKg,
            waterByDay: waterByDay,
            waterGoalMl: config.effectiveDailyWaterGoalMl(
              user.gender,
              caloriesProfile: user.caloriesProfile,
            ),
            waterGoalIsCustom: config.dailyWaterGoalMl != null,
            usesImperialFoodUnits: config.usesImperialFoodUnits,
            energyCompositionByDay: energyCompositionByDay,
            logicalToday: DayBoundaryCalc.logicalDayOfMinutes(
              now,
              offsetMinutes,
            ),
            unknownEnergyCount: windowIntakes
                .where((i) => i.meal.nutriments.energyKcal100 == null)
                .length,
          ),
        );
      } catch (e) {
        emit(TrendsFailed(e.toString()));
      }
    });
  }
}
