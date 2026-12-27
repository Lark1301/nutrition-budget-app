import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_intake_usecase.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/calc/day_boundary_calc.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/calendar_day_bloc.dart';
import 'package:opennutritracker/features/budget_levels/budget_day_sync.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/budget_level_panel.dart';

/// First-level 1-to-7 budget page (audit items 1+3, GY 2026-12-26):
/// hosts the existing [BudgetLevelPanel] unchanged in the bottom-bar
/// slot the old Home page occupied, while the merged home/diary page
/// (DiaryPage) is the default landing page.
///
/// The panel follows the diary's selected day (BUILD 20261226-11,
/// reversing the earlier pin-to-today): picking the 25th in the
/// diary and switching here shows the 25th, with the date header
/// stating which day is shown and a 跟随日记选中日 note when it is
/// not today. Before the diary has loaded anything it falls back
/// to the logical today. Intakes load the same way CalendarDayBloc
/// loads a day; the panel's compute cache key already contains
/// the anchor date, so a day change can never serve stale numbers.
///
/// Refresh: every CalendarDayBloc reload (add / edit / delete / undo /
/// copy / profile switch / health sync all refresh the calendar day)
/// reloads today here too, as does an app resume (day boundary may
/// have moved). The panel itself still loads its rolling-7-day and
/// quick-water data internally, exactly as it did inside the diary.
class BudgetLevelsPage extends StatefulWidget {
  const BudgetLevelsPage({super.key});

  @override
  State<BudgetLevelsPage> createState() => _BudgetLevelsPageState();
}

class _BudgetLevelsPageState extends State<BudgetLevelsPage>
    with WidgetsBindingObserver {
  List<IntakeEntity>? _intakes;
  DateTime? _day;
  DateTime? _logicalToday;
  bool _loadFailed = false;

  /// Drops stale loads: calendar reloads can queue several of these,
  /// and only the last one asked for may land.
  int _loadGeneration = 0;

  StreamSubscription<CalendarDayState>? _calendarDaySubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _calendarDaySubscription = locator<CalendarDayBloc>().stream.listen((
      state,
    ) {
      if (state is CalendarDayLoaded) _load(diaryDay: state.day);
    });
    _load();
  }

  @override
  void dispose() {
    _calendarDaySubscription?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) _load();
  }

  Future<void> _load({DateTime? diaryDay}) async {
    final generation = ++_loadGeneration;
    try {
      final config = await locator<GetConfigUsecase>().getConfig();
      final today = DayBoundaryCalc.currentLogicalDayLabel(
        config.dayStartOffsetHours,
        config.dayStartOffsetMinutes,
      );
      // Follow the diary's selected day: the state that triggered
      // this load, else the bloc's last-asked day, else today.
      final day = resolveBudgetPageDay(
        diarySelectedDay: diaryDay ?? locator<CalendarDayBloc>().currentDay,
        today: today,
      );
      final getIntake = locator<GetIntakeUsecase>();
      final intakes = <IntakeEntity>[
        ...await getIntake.getBreakfastIntakeByDay(
          day,
          dayStartOffsetHours: config.dayStartOffsetHours,
          dayStartOffsetMinutes: config.dayStartOffsetMinutes,
        ),
        ...await getIntake.getLunchIntakeByDay(
          day,
          dayStartOffsetHours: config.dayStartOffsetHours,
          dayStartOffsetMinutes: config.dayStartOffsetMinutes,
        ),
        ...await getIntake.getDinnerIntakeByDay(
          day,
          dayStartOffsetHours: config.dayStartOffsetHours,
          dayStartOffsetMinutes: config.dayStartOffsetMinutes,
        ),
        ...await getIntake.getSnackIntakeByDay(
          day,
          dayStartOffsetHours: config.dayStartOffsetHours,
          dayStartOffsetMinutes: config.dayStartOffsetMinutes,
        ),
        ...await getIntake.getSupplementIntakeByDay(
          day,
          dayStartOffsetHours: config.dayStartOffsetHours,
          dayStartOffsetMinutes: config.dayStartOffsetMinutes,
        ),
      ];
      if (!mounted || generation != _loadGeneration) return;
      // A calendar reload for an unchanged day must not churn the
      // panel: a fresh list
      // identity would make it reload its week data for nothing.
      if (_day == day && _intakes != null && listEquals(_intakes, intakes)) {
        if (_loadFailed) setState(() => _loadFailed = false);
        return;
      }
      setState(() {
        _day = day;
        _logicalToday = today;
        _intakes = intakes;
        _loadFailed = false;
      });
    } catch (_) {
      if (!mounted || generation != _loadGeneration) return;
      // Keep showing the last good data if there is any; only a
      // first-load failure shows the empty panel plus the retry row,
      // so a transient read error never zeroes a visible budget.
      setState(() {
        _loadFailed = true;
        _intakes ??= const [];
        _day ??= DateTime.now();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final intakes = _intakes;
    if (intakes == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    return Semantics(
      identifier: 'budget-levels-page',
      container: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          Dimens.spacing16,
          Dimens.spacing16,
          Dimens.spacing16,
          // Clear of the centre-docked Add FAB.
          72,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: Dimens.spacing4,
              bottom: Dimens.spacing8,
            ),
            child: Text(
              DateFormat.yMMMMEEEEd().format(_day ?? DateTime.now()),
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          Builder(
            builder: (context) {
              final shown = _day;
              final isToday =
                  shown == null ||
                  DateUtils.isSameDay(shown, _logicalToday ?? DateTime.now());
              return Padding(
                padding: const EdgeInsets.only(
                  left: Dimens.spacing4,
                  bottom: Dimens.spacing8,
                ),
                child: Text(
                  isZh
                      ? '${isToday ? '' : '跟随日记选中日（非今天）· '}明细为 EFSA 参考口径（能量参考带、蛋白 0.83–1.66 g/kg）；日记页顶为个人目标口径，两处数字不同是口径不同。'
                      : '${isToday ? '' : 'Following the diary-selected day (not today) · '}Detail uses EFSA reference bounds (energy reference band, protein 0.83–1.66 g/kg); the diary header uses the personal-goal caliber.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              );
            },
          ),
          const BudgetHowToGuide(),
          const SizedBox(height: Dimens.spacing8),
          if (_loadFailed)
            Padding(
              padding: const EdgeInsets.only(bottom: Dimens.spacing8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      isZh
                          ? '该日记录读取失败，下面可能不是最新数据。'
                          : "This day's entries could not be loaded; "
                                'the panel below may be out of date.',
                    ),
                  ),
                  Semantics(
                    identifier: 'budget-levels-retry',
                    child: TextButton(
                      onPressed: _load,
                      child: Text(isZh ? '重试' : 'Retry'),
                    ),
                  ),
                ],
              ),
            ),
          BudgetLevelPanel(intakes: intakes, selectedDay: _day),
        ],
      ),
    );
  }
}

/// Plain-language how-to for the 1–7 budget table (build12): the
/// lexicographic level-by-level veto, explained for a first-time
/// reader. Collapsed by default (one title row at the top of the
/// page): this is a daily-use list, and an always-expanded guide
/// would push the table itself down on every visit; the title row
/// stays visible as the entry point, one tap to read.
class BudgetHowToGuide extends StatelessWidget {
  const BudgetHowToGuide({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final traditional =
        locale.languageCode == 'zh' &&
        (locale.scriptCode == 'Hant' ||
            const {'TW', 'HK', 'MO'}.contains(locale.countryCode));
    final text = Theme.of(context).textTheme;
    // Finalised wording (GY 2026-12-27): 未超线/已超线/边界 lines are
    // verbatim; the level-by-level explanation frames them.
    final (title, lines) = switch (locale.languageCode) {
      'zh' when traditional => (
        '怎麼用這張表？逐級看，先過前面的關',
        const [
          '拿到一樣食物，從第1級往下逐級看：前一級沒過關，就先換食物，不用看後面。越靠前的級越重要，這叫逐級否決。',
          '第1級看污染物、第2級看營養素上限，往下每一級同理。',
          '「超線」看的是累計，不是單樣食物：本日／本週吃到現在加起來超過上限，才算超。',
          '未超線：會讓這項攝入明顯增加的食物，先避開。',
          '已超線：本日／本週內，含這項的食物都避開。',
          '邊界：缺數據標「含量未知」，不給全綠承諾；未超但近線、一份就會超的也避開。',
          '一直看到第7級：前面都過關，最後才補能量缺口，補的時候也不能碰前面任何一級的線。',
        ],
      ),
      'zh' => (
        '怎么用这张表？逐级看，先过前面的关',
        const [
          '拿到一样食物，从第1级往下逐级看：前一级没过关，就先换食物，不用看后面。越靠前的级越重要，这叫逐级否决。',
          '第1级看污染物、第2级看营养素上限，往下每一级同理。',
          '「超线」看的是累计，不是单样食物：本日／本周吃到现在加起来超过上限，才算超。',
          '未超线：会让这项摄入明显增加的食物，先避开。',
          '已超线：本日／本周内，含这项的食物都避开。',
          '边界：缺数据标「含量未知」，不给全绿承诺；未超但近线、一份就会超的也避开。',
          '一直看到第7级：前面都过关，最后才补能量缺口，补的时候也不能碰前面任何一级的线。',
        ],
      ),
      'es' => (
        'Cómo usar esta tabla: nivel a nivel, primero los anteriores',
        const [
          'Toma un alimento y revísalo nivel a nivel, desde el nivel 1: si un nivel anterior no pasa, cambia el alimento primero. Los niveles anteriores mandan (veto nivel a nivel).',
          'El nivel 1 mira contaminantes, el 2 los límites superiores de nutrientes, y así en cada nivel.',
          '«Pasarse» es el total acumulado, no un solo alimento: lo comido hoy / esta semana sumado contra el límite.',
          'Sin pasarse: evita primero los alimentos que aumentarían mucho esta ingesta.',
          'Ya pasado: hoy / esta semana, evita todo alimento que contenga esto.',
          'Límites del dato: sin datos se marca «contenido desconocido», sin promesa de verde total; si estás cerca y una ración te pasaría, evítala también.',
          'Hasta el nivel 7: solo cuando todo lo anterior pasa rellenas la energía que falta, sin cruzar ninguna línea anterior.',
        ],
      ),
      _ => (
        'How to use this table: level by level, earlier first',
        const [
          'Take a food and check it level by level, from level 1 down: if an earlier level fails, swap the food first. Earlier levels outrank later ones (a level-by-level veto).',
          'Level 1 is pollutants, level 2 nutrient upper limits, and so on down the levels.',
          '"Over the line" means the cumulative total, not one food: what you have eaten today / this week added up against the limit.',
          'Not over yet: first avoid foods that would raise this intake a lot.',
          'Already over: for the rest of today / this week, avoid every food containing it.',
          'Edges: missing data is marked "content unknown" — no all-green promise; if you are close and one serving would cross the line, avoid that too.',
          'Down to level 7: only when every level above passes do you fill the remaining energy gap, without crossing any earlier line.',
        ],
      ),
    };
    return Semantics(
      identifier: 'budget-how-to-guide',
      child: Card(
        margin: EdgeInsets.zero,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            shape: const Border(),
            collapsedShape: const Border(),
            initiallyExpanded: false,
            tilePadding: const EdgeInsets.symmetric(
              horizontal: Dimens.spacing16,
            ),
            leading: const Icon(Icons.menu_book_rounded),
            title: Text(
              title,
              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            childrenPadding: const EdgeInsets.fromLTRB(
              Dimens.spacing16,
              0,
              Dimens.spacing16,
              Dimens.spacing16,
            ),
            children: [
              for (final line in lines)
                Padding(
                  padding: const EdgeInsets.only(top: Dimens.spacing8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(line, style: text.bodyMedium),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
