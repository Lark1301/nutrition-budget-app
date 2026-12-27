import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_water_intake_usecase.dart';
import 'package:opennutritracker/core/utils/calc/budget_engine.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/panel_compute_cache.dart';

/// Quick-water entries as budget records (P1-06 cross-page
/// caliber): the home/diary drinking chip, the diary nutrient
/// panel and the 守线 panel must count the same water the same
/// way. Quick-water entries live outside the intake list, so a
/// panel that only reads intakes undercounts the water row
/// against the chip — the diary summary panel did exactly that
/// while the 守线 panel included them. Both panels now load
/// through this one helper: pure water, 100% water content,
/// filed by the configured logical day (day-start offset), for
/// the rolling 7 days ending on the anchor (the daily view
/// filters to its day in the engine, like intakes).

/// Pure converter, split out for unit tests: one record per
/// entry, amount in ml under the canonical `water` id.
List<IntakeRecord> quickWaterRecordsFromEntries(
  Iterable<({DateTime dateTime, int amountMl})> entries,
) => [
  for (final e in entries)
    IntakeRecord(date: e.dateTime, amounts: {'water': e.amountMl.toDouble()}),
];

/// Load the anchor week's quick-water records. Any failure
/// (unwired locator in tests, store error) yields no records —
/// the panels then show intake water only, never a crash.
Future<List<IntakeRecord>> loadQuickWaterRecords(DateTime anchor) async {
  try {
    var offsetMinutes = 0;
    try {
      offsetMinutes = (await locator<GetConfigUsecase>().getConfig())
          .dayStartOffsetTotalMinutes;
    } catch (_) {}
    final getWater = locator<GetWaterIntakeUsecase>();
    // 7 day queries in parallel, assembled anchor-day-first as
    // the old serial loop produced (fetchPanelWeek order).
    final entries = await fetchPanelWeek(
      anchor: anchor,
      fetchers: [
        (day) => getWater.getEntriesForDay(
          day,
          dayStartOffsetTotalMinutes: offsetMinutes,
        ),
      ],
    );
    return quickWaterRecordsFromEntries([
      for (final e in entries) (dateTime: e.dateTime, amountMl: e.amountMl),
    ]);
  } catch (_) {
    return const [];
  }
}
