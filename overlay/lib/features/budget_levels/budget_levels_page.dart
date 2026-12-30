import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:opennutritracker/core/domain/entity/intake_entity.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/utils/extensions.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/get_intake_usecase.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/utils/calc/day_boundary_calc.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/calendar_day_bloc.dart';
import 'package:opennutritracker/features/budget_levels/budget_day_sync.dart';
import 'package:opennutritracker/features/budget_levels/budget_summary_cards.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/budget_level_panel.dart';
import 'package:opennutritracker/features/diary/presentation/widgets/panel_compute_cache.dart'
    show fetchPanelWeek;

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

  /// Rolling-7-day intakes for the BUILD-16 weekly summary card
  /// under the panel. Null until the first week load lands (or
  /// after a failed one with nothing cached): the card then
  /// hides instead of showing a fabricated zero week.
  List<IntakeEntity>? _weekIntakes;
  DateTime? _day;
  DateTime? _logicalToday;
  int _dayStartOffsetMinutes = 0;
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
      // BUILD-16 weekly summary: same rolling-7-day window the
      // panel's weekly table uses, loaded in parallel. A week
      // failure must not fail the whole page — the summary card
      // simply stays hidden / keeps its last good data.
      List<IntakeEntity>? weekIntakes;
      try {
        Future<List<IntakeEntity>> byDay(
          Future<List<IntakeEntity>> Function(
            DateTime, {
            int dayStartOffsetHours,
            int dayStartOffsetMinutes,
          })
          fetch,
          DateTime day,
        ) => fetch(
          day,
          dayStartOffsetHours: config.dayStartOffsetHours,
          dayStartOffsetMinutes: config.dayStartOffsetMinutes,
        );
        weekIntakes = await fetchPanelWeek<IntakeEntity>(
          anchor: day,
          fetchers: [
            (d) => byDay(getIntake.getBreakfastIntakeByDay, d),
            (d) => byDay(getIntake.getLunchIntakeByDay, d),
            (d) => byDay(getIntake.getDinnerIntakeByDay, d),
            (d) => byDay(getIntake.getSnackIntakeByDay, d),
            (d) => byDay(getIntake.getSupplementIntakeByDay, d),
          ],
        );
      } catch (_) {
        weekIntakes = null;
      }
      if (!mounted || generation != _loadGeneration) return;
      // A calendar reload for an unchanged day must not churn the
      // panel: a fresh list
      // identity would make it reload its week data for nothing.
      if (_day == day && _intakes != null && listEquals(_intakes, intakes)) {
        // Panel list identity stays; the week summary may still
        // have moved (an edit on another day of the window).
        if (_loadFailed ||
            (weekIntakes != null && !listEquals(_weekIntakes, weekIntakes))) {
          _dayStartOffsetMinutes = config.dayStartOffsetTotalMinutes;
          setState(() {
            _loadFailed = false;
            if (weekIntakes != null) _weekIntakes = weekIntakes;
          });
        }
        return;
      }
      setState(() {
        _day = day;
        _logicalToday = today;
        _dayStartOffsetMinutes = config.dayStartOffsetTotalMinutes;
        _intakes = intakes;
        if (weekIntakes != null) _weekIntakes = weekIntakes;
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
    final locale = Localizations.localeOf(context);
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
              DateFormat.yMMMMEEEEd(
                Localizations.localeOf(context).toLanguageTag(),
              ).format(_day ?? DateTime.now()),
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
                  uiText(
                    Localizations.localeOf(context),
                    zh: '${isToday ? '' : '跟随日记选中日（非今天）· '}明细为 EFSA 参考口径（能量参考带、蛋白 ${formatDecimalForLocale(0.83, Localizations.localeOf(context).toString())}–${formatDecimalForLocale(1.66, Localizations.localeOf(context).toString())} g/kg）；日记页顶为个人目标口径，两处数字不同是口径不同。',
                    hant:
                        '${isToday ? '' : '跟隨日記選中日（非今天）· '}明細為 EFSA 參考口徑（能量參考帶、蛋白 ${formatDecimalForLocale(0.83, Localizations.localeOf(context).toString())}–${formatDecimalForLocale(1.66, Localizations.localeOf(context).toString())} g/kg）；日記頁頂為個人目標口徑，兩處數字不同是口徑不同。',
                    es: '${isToday ? '' : 'Siguiendo el día elegido en el diario (no hoy) · '}El detalle usa los valores de referencia EFSA (banda de energía, proteína ${formatDecimalForLocale(0.83, Localizations.localeOf(context).toString())}–${formatDecimalForLocale(1.66, Localizations.localeOf(context).toString())} g/kg); la cabecera del diario usa el criterio de objetivo personal.',
                    en: '${isToday ? '' : 'Following the diary-selected day (not today) · '}Detail uses EFSA reference bounds (energy reference band, protein ${formatDecimalForLocale(0.83, Localizations.localeOf(context).toString())}–${formatDecimalForLocale(1.66, Localizations.localeOf(context).toString())} g/kg); the diary header uses the personal-goal caliber.',
                  ),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              );
            },
          ),
          const BudgetHowToGuide(),
          const SizedBox(height: Dimens.spacing8),
          const BudgetEducationGuide(),
          const SizedBox(height: Dimens.spacing8),
          if (_loadFailed)
            Padding(
              padding: const EdgeInsets.only(bottom: Dimens.spacing8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      uiText(
                        locale,
                        zh: '该日记录读取失败，下面可能不是最新数据。',
                        hant: '該日記錄讀取失敗，下面可能不是最新資料。',
                        es: 'No se pudieron cargar los registros de este día; el panel siguiente puede estar desactualizado.',
                        en: "This day's entries could not be loaded; the panel below may be out of date.",
                      ),
                    ),
                  ),
                  Semantics(
                    identifier: 'budget-levels-retry',
                    child: TextButton(
                      onPressed: _load,
                      child: Text(
                        uiText(
                          locale,
                          zh: '重试',
                          hant: '重試',
                          es: 'Reintentar',
                          en: 'Retry',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          BudgetLevelPanel(intakes: intakes, selectedDay: _day),
          const SizedBox(height: Dimens.spacing8),
          // BUILD-16: T3 free-sugars lower bound + rolling-7-day
          // energy 日均/最高日/覆盖天数, under the panel (the
          // panel's own daily/weekly toggle is unchanged).
          BudgetSummaryCards(
            dayIntakes: intakes,
            weekIntakes: _weekIntakes,
            anchor: _day ?? DateTime.now(),
            dayStartOffsetMinutes: _dayStartOffsetMinutes,
          ),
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

/// One-page education guide (GY core text 2026-12-27, BUILD-13):
/// 随便吃 vs 注意吃, the foods that easily overshoot, supplement
/// stacking, pollutant trade-offs, cheap combinations and the
/// fridge list. Wording follows GY's text; collapsed by default
/// like the how-to guide above it.
class BudgetEducationGuide extends StatelessWidget {
  const BudgetEducationGuide({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final traditional =
        locale.languageCode == 'zh' &&
        (locale.scriptCode == 'Hant' ||
            const {'TW', 'HK', 'MO'}.contains(locale.countryCode));
    final text = Theme.of(context).textTheme;
    final (title, sections) = switch (locale.languageCode) {
      'zh' when traditional => (
        '隨便吃還是注意吃？一頁看懂',
        const [
          (
            '兩類營養素（長期健康成年人；有病史如腎病務必遵醫囑）',
            [
              '隨便吃：可以超通用膳食指南推薦標準，如維C（天然食材；補劑日攝入不要過2g）、鉀等。',
              '注意吃：不能超。又分容易超和不容易超兩種。',
            ],
          ),
          (
            '容易超（偶爾吃，少量吃）',
            [
              '鈉鹽：生抽、老抽、蠔油三件套等等太多了。',
              '添加糖：果汁、奶茶太多了。',
              '飽和脂肪：椰子油、棕櫚油、黃油、點心……',
              '維A：肝臟。硒：巴西堅果。碘：海帶海藻。',
            ],
          ),
          ('不容易超（普通食物，不考慮補劑）', ['鈣、鎂、鐵、鋅、銅、磷、維E、B6、菸鹼酸、天然葉酸。']),
          (
            '補劑疊加警告',
            [
              '普通食物不容易超，但補劑/強化食品很容易超：維D、鐵、鋅、鈣、鎂、B6、菸鹼酸、合成葉酸。',
              '維D非常典型：天然食材幾乎不含，但補劑不起眼一兩小粒過10000IU甚至更高輕輕鬆鬆，再加添加維D的強化食品，互相疊加就很難說。類似的還有各種高鈣配方食品+補劑。',
              '建議：核對補劑/強化食品所含營養素劑量，加權計算核對。食物端先湊，補劑只補缺口。',
            ],
          ),
          (
            '污染物取捨',
            [
              'Omega3是好東西、無上限、容易缺，但富含Omega3的深海魚（尤其食物鏈上游的大魚如金槍魚）汞容易富集，這是全球性無法避免的。',
              '一般建議：一週1-2次深海魚，每次控制在100-200g。沙丁魚、青花魚汞低；大米砷高，主食輪換燕麥、麵包。',
            ],
          ),
          (
            '先管1、2級',
            ['不用把幾十項全記下來。先管1級和2級：鈉、添加糖、飽和脂肪、維A、硒——普通人最容易超的，超了也不是靠多吃別的能抵消的。'],
          ),
          (
            '便宜又不捆綁的組合',
            [
              '雞蛋+牛奶：蛋白和B12都有，鈣也不低，價格便宜。',
              '沙丁魚罐頭：EPA/DHA、維D、鈣一次到位，鈉要注意，選低鈉的。',
              '冷凍蔬菜+豆類：鉀、鎂、葉酸、纖維，幾乎不帶鈉和飽和脂肪。',
              '燕麥+酸奶：β-葡聚糖和鈣，糖自己控制。',
              '好處理的原則：能生吃的生吃，能一鍋出的別分三鍋。堅持不下去的方案等於沒有。',
            ],
          ),
          ('冰箱清單（貼冰箱上就夠了）', ['鹽少放，糖少喝，油換著吃，肝臟一週別超一次，巴西堅果一天別超一顆。']),
        ],
      ),
      'zh' => (
        '随便吃还是注意吃？一页看懂',
        const [
          (
            '两类营养素（长期健康成年人；有病史如肾病务必遵医嘱）',
            [
              '随便吃：可以超通用膳食指南推荐标准，如维C（天然食材；补剂日摄入不要过2g）、钾等。',
              '注意吃：不能超。又分容易超和不容易超两种。',
            ],
          ),
          (
            '容易超（偶尔吃，少量吃）',
            [
              '钠盐：生抽、老抽、蚝油三件套等等太多了。',
              '添加糖：果汁、奶茶太多了。',
              '饱和脂肪：椰子油、棕榈油、黄油、点心……',
              '维A：肝脏。硒：巴西坚果。碘：海带海藻。',
            ],
          ),
          ('不容易超（普通食物，不考虑补剂）', ['钙、镁、铁、锌、铜、磷、维E、B6、烟酸、天然叶酸。']),
          (
            '补剂叠加警告',
            [
              '普通食物不容易超，但补剂/强化食品很容易超：维D、铁、锌、钙、镁、B6、烟酸、合成叶酸。',
              '维D非常典型：天然食材几乎不含，但补剂不起眼一两小粒过10000IU甚至更高轻轻松松，再加添加维D的强化食品，互相叠加就很难说。类似的还有各种高钙配方食品+补剂。',
              '建议：核对补剂/强化食品所含营养素剂量，加权计算核对。食物端先凑，补剂只补缺口。',
            ],
          ),
          (
            '污染物取舍',
            [
              'Omega3是好东西、无上限、容易缺，但富含Omega3的深海鱼（尤其食物链上游的大鱼如金枪鱼）汞容易富集，这是全球性无法避免的。',
              '一般建议：一周1-2次深海鱼，每次控制在100-200g。沙丁鱼、青花鱼汞低；大米砷高，主食轮换燕麦、面包。',
            ],
          ),
          (
            '先管1、2级',
            ['不用把几十项全记下来。先管1级和2级：钠、添加糖、饱和脂肪、维A、硒——普通人最容易超的，超了也不是靠多吃别的能抵消的。'],
          ),
          (
            '便宜又不捆绑的组合',
            [
              '鸡蛋+牛奶：蛋白和B12都有，钙也不低，价格便宜。',
              '沙丁鱼罐头：EPA/DHA、维D、钙一次到位，钠要注意，选低钠的。',
              '冷冻蔬菜+豆类：钾、镁、叶酸、纤维，几乎不带钠和饱和脂肪。',
              '燕麦+酸奶：β-葡聚糖和钙，糖自己控制。',
              '好处理的原则：能生吃的生吃，能一锅出的别分三锅。坚持不下去的方案等于没有。',
            ],
          ),
          ('冰箱清单（贴冰箱上就够了）', ['盐少放，糖少喝，油换着吃，肝脏一周别超一次，巴西坚果一天别超一颗。']),
        ],
      ),
      'es' => (
        '¿Comer libre o con cuidado? Una página',
        const [
          (
            'Dos clases (adultos sanos; con enfermedad, p. ej. renal, sigue a tu médico)',
            [
              'Libre: puede superar la recomendación general, p. ej. vitamina C (alimentos naturales; suplemento máx. 2 g/día), potasio.',
              'Con cuidado: no superar. Unos se pasan fácil, otros no.',
            ],
          ),
          (
            'Fáciles de pasar (de vez en cuando, poco)',
            [
              'Sodio/sal: salsa de soja clara, oscura y de ostras, y mucho más.',
              'Azúcares añadidos: zumos, té con leche.',
              'Grasas saturadas: aceite de coco, palma, mantequilla, bollería.',
              'Vitamina A: hígado. Selenio: nuez de Brasil. Yodo: algas/kelp.',
            ],
          ),
          (
            'Difíciles de pasar (comida normal, sin suplementos)',
            [
              'Calcio, magnesio, hierro, zinc, cobre, fósforo, vitamina E, B6, niacina, folato natural.',
            ],
          ),
          (
            'Aviso: suplementos que se suman',
            [
              'Con comida normal cuesta pasarse; con suplementos/fortificados es fácil: vitamina D, hierro, zinc, calcio, magnesio, B6, niacina, ácido fólico sintético.',
              'La vitamina D es típica: casi no está en alimentos naturales, pero una o dos cápsulas pasan de 10000 UI sin esfuerzo, y con alimentos fortificados la suma se escapa. Igual con fórmulas altas en calcio + suplemento.',
              'Revisa las dosis de suplementos y fortificados y súmalas. Primero la comida; el suplemento solo rellena el hueco.',
            ],
          ),
          (
            'Contaminantes: el equilibrio',
            [
              'El omega-3 es bueno, sin límite y fácil de quedarse corto, pero el pescado azul grande (p. ej. atún) acumula mercurio en todo el mundo.',
              'Guía general: pescado azul 1-2 veces por semana, 100-200 g cada vez. Sardina y caballa, mercurio bajo; el arroz tiene arsénico, rota con avena y pan.',
            ],
          ),
          (
            'Primero los niveles 1 y 2',
            [
              'No memorices decenas de cifras. Empieza por sodio, azúcares añadidos, grasas saturadas, vitamina A y selenio: lo que más se pasa, y no se compensa comiendo otra cosa.',
            ],
          ),
          (
            'Combinaciones baratas sin ataduras',
            [
              'Huevo + leche: proteína, B12 y calcio a buen precio.',
              'Sardinas en lata: EPA/DHA, vitamina D y calcio; ojo al sodio, elige bajas en sal.',
              'Verdura congelada + legumbres: potasio, magnesio, folato y fibra, casi sin sodio ni saturadas.',
              'Avena + yogur: betaglucano y calcio; el azúcar lo controlas tú.',
              'Principio práctico: lo que se come crudo, crudo; una olla mejor que tres. Un plan que no se sostiene no sirve.',
            ],
          ),
          (
            'Lista de la nevera',
            [
              'Menos sal, menos azúcar bebido, rota los aceites, hígado máximo una vez por semana, nuez de Brasil máximo una al día.',
            ],
          ),
        ],
      ),
      _ => (
        'Eat freely or carefully? One page',
        const [
          (
            'Two classes (healthy adults; with illness e.g. kidney disease, follow your doctor)',
            [
              'Freely: may exceed general guideline recommendations, e.g. vitamin C (natural foods; supplements max 2 g/day), potassium.',
              'Carefully: do not exceed. Some overshoot easily, others do not.',
            ],
          ),
          (
            'Easy to overshoot (occasionally, small amounts)',
            [
              'Sodium/salt: light soy sauce, dark soy sauce, oyster sauce — and much more.',
              'Added sugars: juice, milk tea.',
              'Saturated fat: coconut oil, palm oil, butter, pastries.',
              'Vitamin A: liver. Selenium: Brazil nuts. Iodine: kelp/seaweed.',
            ],
          ),
          (
            'Hard to overshoot (ordinary food, no supplements)',
            [
              'Calcium, magnesium, iron, zinc, copper, phosphorus, vitamin E, B6, niacin, natural folate.',
            ],
          ),
          (
            'Supplement stacking warning',
            [
              'Ordinary food rarely overshoots; supplements/fortified foods do easily: vitamin D, iron, zinc, calcium, magnesium, B6, niacin, synthetic folic acid.',
              'Vitamin D is typical: almost absent from natural foods, yet one or two small capsules pass 10000 IU effortlessly, and fortified foods stack on top. Same with high-calcium formula foods + a supplement.',
              'Check supplement/fortified doses and add them up. Food first; supplements only fill the gap.',
            ],
          ),
          (
            'Pollutant trade-off',
            [
              'Omega-3 is good, has no upper limit and is easy to miss, but large oily fish (e.g. tuna) accumulate mercury worldwide.',
              'General guide: oily fish 1-2 times a week, 100-200 g each time. Sardines and mackerel are low in mercury; rice carries arsenic, rotate oats and bread.',
            ],
          ),
          (
            'Manage levels 1 and 2 first',
            [
              'Do not memorise dozens of numbers. Start with sodium, added sugars, saturated fat, vitamin A and selenium — the usual overshoots, and eating something else does not cancel them.',
            ],
          ),
          (
            'Cheap, unbundled combinations',
            [
              'Egg + milk: protein, B12 and decent calcium, cheap.',
              'Canned sardines: EPA/DHA, vitamin D and calcium in one; watch sodium, pick low-salt.',
              'Frozen vegetables + beans: potassium, magnesium, folate, fibre, almost no sodium or saturated fat.',
              'Oats + yogurt: beta-glucan and calcium; you control the sugar.',
              'Easy-handling rule: eat raw what can be eaten raw; one pot beats three. A plan you cannot keep is no plan.',
            ],
          ),
          (
            'Fridge list',
            [
              'Less salt, drink less sugar, rotate oils, liver at most once a week, Brazil nuts at most one a day.',
            ],
          ),
        ],
      ),
    };
    return Semantics(
      identifier: 'budget-education-guide',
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
            leading: const Icon(Icons.school_rounded),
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
              for (final (heading, lines) in sections) ...[
                Padding(
                  padding: const EdgeInsets.only(top: Dimens.spacing12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      heading,
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                for (final line in lines)
                  Padding(
                    padding: const EdgeInsets.only(top: Dimens.spacing4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(line, style: text.bodyMedium),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
