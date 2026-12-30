import 'dart:async';
import 'package:opennutritracker/core/l10n/app_locales.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:opennutritracker/core/domain/entity/app_theme_entity.dart';
import 'package:opennutritracker/core/domain/entity/body_weight_unit_entity.dart';
import 'package:opennutritracker/core/l10n/shipped_locales.dart';
import 'package:opennutritracker/core/presentation/sources_screen.dart';
import 'package:opennutritracker/core/presentation/widgets/bubble_guide.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/feedback_screen.dart';
import 'package:opennutritracker/core/presentation/widgets/app_banner_version.dart';
import 'package:opennutritracker/core/presentation/ai_assist_summary.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/styles/accent_colors.dart';
import 'package:opennutritracker/core/l10n/ui_text.dart';
import 'package:opennutritracker/core/styles/dimens.dart';
import 'package:opennutritracker/core/presentation/widgets/disclaimer_dialog.dart';
import 'package:opennutritracker/core/domain/usecase/delete_all_user_data_usecase.dart';
import 'package:opennutritracker/core/utils/app_const.dart';
import 'package:opennutritracker/core/utils/app_locale_service.dart';
import 'package:opennutritracker/core/data/repository/config_repository.dart';
import 'package:opennutritracker/core/utils/app_locale_sync.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/core/utils/energy_unit_provider.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/daily_reminder_scheduler.dart';
import 'package:opennutritracker/core/utils/notification_service.dart';
import 'package:opennutritracker/core/utils/locale_provider.dart';
import 'package:opennutritracker/core/utils/reload_diary_and_trends.dart';
import 'package:opennutritracker/core/utils/theme_mode_provider.dart';
import 'package:opennutritracker/core/utils/url_const.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/calendar_day_bloc.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/diary_bloc.dart';
import 'package:opennutritracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:opennutritracker/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:opennutritracker/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:opennutritracker/features/trends/presentation/bloc/trends_bloc.dart';
import 'package:opennutritracker/core/data/data_source/custom_meal_data_source.dart';
import 'package:opennutritracker/core/utils/demo/demo_seeder.dart';
import 'package:opennutritracker/features/settings/domain/custom_food_text_import.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/export_import_dialog.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/full_backup_dialog.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/competitor_csv_import_dialog.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/import_custom_food_data_dialog.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/food_sources_screen.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/health_sync_screen.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/nutrient_visibility_screen.dart';
import 'package:opennutritracker/core/utils/ai_credential_storage.dart';
import 'package:opennutritracker/features/add_meal/domain/usecase/run_ai_endpoint_probe_usecase.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/ai_assist_dialog.dart';
import 'package:opennutritracker/generated/l10n.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:opennutritracker/core/utils/safe_url_launcher.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/diary_day_boundary_dialog.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/kcal_adjustment_dialog.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/kcal_goal_info_screen.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/macro_split_dialog.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/nutrient_goals_screen.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/per_meal_kcal_share_dialog.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/settings_colors.dart';
import 'package:opennutritracker/features/settings/presentation/widgets/settings_rows.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/features/profile/profile_colors.dart';

/// What the settings route was opened *for*.
///
/// This screen is long enough that "go to Settings" is not an answer on its
/// own: pushed plain it lands on Units & Energy, four category groups above
/// the AI row, and a Pixel 6 pass (#830) took several attempts to scroll to
/// that row while deliberately looking for it. A caller that already knows
/// which control the user came to change says so here, and the screen opens
/// that control itself rather than leaving them to hunt for it. #852.
///
/// Arguments are optional — every other way in pushes the route without
/// them, and a null or foreign `arguments` is simply the plain screen.
class SettingsScreenArguments {
  /// Open the AI assistance dialog as soon as the screen is up, and close
  /// the screen with it: the route is only there to host the dialog (#1471).
  final bool openAiAssist;

  const SettingsScreenArguments({this.openAiAssist = false});
}

class SettingsScreen extends StatefulWidget {
  /// When true, renders the settings list inline (no Scaffold/AppBar, the list
  /// shrink-wraps) so it can be hosted inside the You tab's scroll. The pushed
  /// route uses the default (full-screen) form.
  final bool embedded;

  const SettingsScreen({super.key, this.embedded = false});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late SettingsBloc _settingsBloc;
  late ProfileBloc _profileBloc;
  late HomeBloc _homeBloc;
  late DiaryBloc _diaryBloc;
  late CalendarDayBloc _calendarDayBloc;
  late TrendsBloc _trendsBloc;
  late AiCredentialStorage _aiCredentials;
  late AiEndpointProbeRunner _aiProbeRunner;

  /// Null until the first read completes; the tile shows no subtitle rather
  /// than briefly claiming the feature is off.
  bool? _aiConfigured;
  String? _aiEndpoint;
  bool _aiEnabled = false;

  /// Null when the stored name is unrecognised — see #753.
  AiProvider? _aiProvider;

  /// Whether the user hid the AI features (#1518). Starts from the value read
  /// at app start, so the AI meal assistance row does not flash.
  late bool _aiHidden = _aiCredentials.hiddenIfKnown ?? false;

  /// Whether the route's arguments have been acted on.
  ///
  /// `didChangeDependencies` runs again for anything this screen depends on —
  /// a theme change, a locale change, the keyboard, and the dialog's own
  /// route going up — so an unguarded read reopens a dialog that is already
  /// open, and closing it leaves a second behind.
  bool _routeRequestHandled = false;

  /// BUILD-17 P1 current-value summaries for rows whose value is not
  /// in [SettingsLoadedState] (audit-20261227-16 item 10: every row
  /// shows its current value, not just Appearance). Null = not read
  /// yet; the subtitle says so instead of guessing a default.
  double? _kcalAdjustment;
  ({double? carbs, double? protein, double? fat})? _macroGoalPcts;
  Map<String, int>? _mealKcalShares;
  int? _nutrientGoalOverrides;
  int? _hiddenNutrientCount;
  int? _disabledFoodSourceCount;

  @override
  void initState() {
    _aiCredentials = locator<AiCredentialStorage>();
    _aiProbeRunner = locator<AiEndpointProbeRunner>();
    _settingsBloc = locator<SettingsBloc>();
    _profileBloc = locator<ProfileBloc>();
    _homeBloc = locator<HomeBloc>();
    _diaryBloc = locator<DiaryBloc>();
    _calendarDayBloc = locator<CalendarDayBloc>();
    _trendsBloc = locator<TrendsBloc>();
    super.initState();
    _refreshAiAssistState();
    _refreshRowSummaries();
    // SettingsBloc is registered as a singleton so the previous
    // SettingsLoadedState survives across screen visits. The cache
    // count and on-disk size in particular are written in the
    // background by search and barcode-scan flows, so reading them
    // once at the bloc's first transition out of SettingsInitial
    // leaves stale values on the screen for the rest of the session.
    // Refresh on every entry instead.
    _settingsBloc.add(LoadSettingsEvent());
  }

  /// Whether a route was covering this screen's own the last time we looked.
  bool _wasCovered = false;

  /// Reloads when the user comes back to this screen from a route pushed
  /// over it.
  ///
  /// `initState` covers the pushed form, which is built fresh on every visit,
  /// but the embedded form lives on in the You tab: the search and scan
  /// screens that fill the cache are pushed over it and popped, and nothing
  /// rebuilt it, so the "Clear cached items" count stayed at what it was
  /// when Settings was first expanded (#1368). `isCurrentOf` makes this run
  /// again whenever the route stops or starts being the top one.
  void _reloadOnReturn() {
    final isCurrent = ModalRoute.isCurrentOf(context) ?? true;
    if (isCurrent && _wasCovered) {
      _settingsBloc.add(LoadSettingsEvent());
      _refreshRowSummaries();
    }
    _wasCovered = !isCurrent;
  }

  /// Acts on what the caller asked the settings route for — see
  /// [SettingsScreenArguments].
  ///
  /// The embedded form is skipped: it has no route of its own, so what it
  /// would read is the host route's arguments, which are not addressed to it.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reloadOnReturn();
    if (_routeRequestHandled || widget.embedded) return;
    _routeRequestHandled = true;
    final arguments = ModalRoute.of(context)?.settings.arguments;
    if (arguments is! SettingsScreenArguments || !arguments.openAiAssist) {
      return;
    }
    // After the frame, not during it: this runs inside a build, and
    // `showDialog` pushes a route.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_hostAiAssistDialog());
    });
  }

  /// The dialog a caller asked for, and the route closed behind it.
  ///
  /// A caller that asks for the AI dialog wanted the dialog, not Settings:
  /// every one of them is the bulk-add screen, sending the user here to set
  /// up a provider and expecting them back. Closing the dialog used to leave
  /// the full Settings list in between, one Back away from where they came
  /// from (#1471). The caller re-reads the keystore on the pop, so leaving
  /// with Cancel or OK both answer it.
  ///
  /// Only while this route is still the top one: anything pushed over it in
  /// the meantime is not this method's to close.
  Future<void> _hostAiAssistDialog() async {
    await _openAiAssistDialog(context);
    if (!mounted || !(ModalRoute.isCurrentOf(context) ?? false)) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final Widget body = BlocBuilder<SettingsBloc, SettingsState>(
      bloc: _settingsBloc,
      // Every save and toggle reloads, and the reload starts with a loading
      // state. Swapping the list for a spinner then threw its scroll position
      // away and put the user back at the top, out of sight of the row they
      // just changed (#1368). Only the first load shows the spinner; a reload
      // keeps the list until the fresh values arrive.
      buildWhen: (previous, current) =>
          !(previous is SettingsLoadedState && current is SettingsLoadingState),
      builder: (context, state) {
        if (state is SettingsInitial) {
          _settingsBloc.add(LoadSettingsEvent());
        } else if (state is SettingsLoadingState) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is SettingsLoadedState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final palette = isDark ? AppPalette.dark : AppPalette.light;
          final locale = Localizations.localeOf(context);
          String tr4(String zh, String hant, String es, String en) =>
              uiText(locale, zh: zh, hant: hant, es: es, en: en);
          final error = Theme.of(context).colorScheme.error;
          // Built once, then wrapped in one of two shapes — because the
          // embedded form is not a scrollable and should not pretend to be.
          //
          // It used to be a `ListView` either way, `shrinkWrap` with
          // `NeverScrollableScrollPhysics` when embedded: a viewport that
          // cannot scroll, nested inside the You tab's viewport that can.
          // Rows outside the outer viewport are marked `isHidden`, and which
          // of them cleared was decided by that outer list's offset — flung,
          // it moves in large non-overlapping jumps, and a band in the middle
          // was never uncovered. Four rows (the food databases, Health
          // Connect, AI Assist, custom food import) could not be reached by a
          // screen reader at all. #974.
          //
          // A `Column` has no viewport, so nothing here hides anything and
          // the outer list alone decides what is on screen, exactly as it
          // does for every other row of the You tab. It renders the same: a
          // shrink-wrapped, unscrollable list of fixed children *is* a
          // Column, with a viewport in the way.
          // Settings row inventory (Astra BUILD-17 G-3/G-5):
          // 37 tiles when both conditional rows show — the
          // reminder-time tile (only while notifications are on)
          // and the own-API-key tile (hidden when AI features are
          // hidden) — of which 6 are switches; the version footer
          // (the version banner) follows the tiles. In the Astra
          // demo notifications were off, so 36 tiles showed
          // (30 buttons + 6 switches) and the 37th row was the
          // version footer. With notifications on and AI shown,
          // the 37th tile is 自备 API Key and the footer is 38th.
          final children = <Widget>[
            SettingsCategoryHeader(
              palette: palette,
              label: S.of(context).settingsCategoryUnits,
            ),
            SettingsGroup(
              palette: palette,
              tiles: [
                SettingsTile(
                  identifier: 'settings-food-units',
                  palette: palette,
                  icon: Icons.kitchen_rounded,
                  tint: SettingsRowTints.foodUnits(isDark),
                  title: S.of(context).settingsFoodUnitsLabel,
                  subtitle: state.usesImperialFoodUnits
                      ? S.of(context).settingsFoodUnitsImperial
                      : S.of(context).settingsFoodUnitsMetric,
                  onTap: () => _showFoodUnitsDialog(
                    context,
                    state.usesImperialFoodUnits,
                  ),
                ),
                SettingsTile(
                  identifier: 'settings-height-units',
                  palette: palette,
                  icon: Icons.height_rounded,
                  tint: SettingsRowTints.heightUnits(isDark),
                  title: S.of(context).settingsHeightUnitsLabel,
                  subtitle: state.usesImperialHeightUnits
                      ? S.of(context).settingsHeightUnitsImperial
                      : S.of(context).settingsHeightUnitsMetric,
                  onTap: () => _showHeightUnitsDialog(
                    context,
                    state.usesImperialHeightUnits,
                  ),
                ),
                SettingsTile(
                  identifier: 'settings-body-weight-unit',
                  palette: palette,
                  icon: Icons.monitor_weight_rounded,
                  tint: SettingsRowTints.bodyWeightUnit(isDark),
                  title: S.of(context).settingsBodyWeightUnitLabel,
                  subtitle: state.bodyWeightUnit.getLabel(context),
                  onTap: () =>
                      _showBodyWeightUnitDialog(context, state.bodyWeightUnit),
                ),
                SettingsTile(
                  identifier: 'settings-energy-unit',
                  palette: palette,
                  icon: Icons.local_fire_department_rounded,
                  tint: SettingsRowTints.energyUnit(isDark),
                  title: S.of(context).settingsEnergyUnitLabel,
                  subtitle: state.usesKilojoules
                      ? S.of(context).energyUnitKjLabel
                      : S.of(context).energyUnitKcalLabel,
                  onTap: () =>
                      _showEnergyUnitDialog(context, state.usesKilojoules),
                ),
                // #1126: opt out of the serving-first default so the
                // meal-detail dropdown lands on the food unit (g, oz,
                // ml, fl oz) straight away. Sits after Energy unit in
                // the Units & Energy group since it steers the same
                // meal-detail dropdown. Off preserves the pre-existing
                // behaviour — serving wins whenever the food has one.
                _SettingsSwitchTile(
                  identifier: 'settings-default-raw-food-units',
                  palette: palette,
                  icon: Icons.straighten_rounded,
                  tint: SettingsRowTints.defaultRawFoodUnits(isDark),
                  title: S.of(context).settingsDefaultToRawFoodUnitsLabel,
                  subtitle: S.of(context).settingsDefaultToRawFoodUnitsSubtitle,
                  value: state.defaultToRawFoodUnits,
                  onChanged: (bool value) {
                    _settingsBloc.setDefaultToRawFoodUnits(value);
                    _settingsBloc.add(LoadSettingsEvent());
                  },
                ),
              ],
            ),
            const SizedBox(height: Dimens.spacing20),
            SettingsCategoryHeader(
              palette: palette,
              label: S.of(context).settingsCategoryGoals,
            ),
            SettingsGroup(
              palette: palette,
              tiles: [
                // The old Calculations dialog had grown into a wall of
                // sliders covering daily kcal, macros, per-meal split,
                // ten nutrient goals, and the diary day boundary. Each
                // is now its own focused entry so people can find the
                // setting they want and only see the controls for it.
                SettingsTile(
                  identifier: 'settings-kcal-goal-info',
                  palette: palette,
                  icon: Icons.functions_rounded,
                  tint: SettingsRowTints.kcalGoalInfo(isDark),
                  title: S.of(context).settingsKcalGoalInfoLabel,
                  subtitle: tr4(
                    '计划能量怎么算：维持消耗＋目标调整',
                    '計畫能量怎麼算：維持消耗＋目標調整',
                    'Cómo se calcula la energía planificada',
                    'How the planned energy is calculated',
                  ),
                  showChevron: true,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const KcalGoalInfoScreen(),
                    ),
                  ),
                ),
                SettingsTile(
                  identifier: 'settings-kcal-adjustment',
                  palette: palette,
                  icon: Icons.calculate_rounded,
                  tint: SettingsRowTints.kcalAdjustment(isDark),
                  title: state.usesKilojoules
                      ? S.of(context).settingsKjAdjustmentLabel
                      : S.of(context).settingsKcalAdjustmentLabel,
                  subtitle: _kcalAdjustment == null
                      ? tr4('读取中…', '讀取中…', 'Cargando…', 'Loading…')
                      : _kcalAdjustment == 0
                      ? tr4(
                          '当前：未调整（±0）',
                          '目前：未調整（±0）',
                          'Actual: sin ajuste (±0)',
                          'Current: no adjustment (±0)',
                        )
                      : tr4(
                          '当前：${_kcalAdjustment! > 0 ? '+' : ''}${state.usesKilojoules ? (_kcalAdjustment! * 4.184).round() : _kcalAdjustment!.round()} ${state.usesKilojoules ? 'kJ' : 'kcal'}',
                          '目前：${_kcalAdjustment! > 0 ? '+' : ''}${state.usesKilojoules ? (_kcalAdjustment! * 4.184).round() : _kcalAdjustment!.round()} ${state.usesKilojoules ? 'kJ' : 'kcal'}',
                          'Actual: ${_kcalAdjustment! > 0 ? '+' : ''}${state.usesKilojoules ? (_kcalAdjustment! * 4.184).round() : _kcalAdjustment!.round()} ${state.usesKilojoules ? 'kJ' : 'kcal'}',
                          'Current: ${_kcalAdjustment! > 0 ? '+' : ''}${state.usesKilojoules ? (_kcalAdjustment! * 4.184).round() : _kcalAdjustment!.round()} ${state.usesKilojoules ? 'kJ' : 'kcal'}',
                        ),
                  onTap: () => _showKcalAdjustmentDialog(context),
                ),
                SettingsTile(
                  identifier: 'settings-macro-split',
                  palette: palette,
                  icon: Icons.pie_chart_rounded,
                  tint: SettingsRowTints.macroSplit(isDark),
                  title: S.of(context).settingsMacroSplitLabel,
                  subtitle: _macroGoalPcts == null
                      ? tr4('读取中…', '讀取中…', 'Cargando…', 'Loading…')
                      : tr4(
                          '当前：碳水 ${((_macroGoalPcts!.carbs ?? 0.60) * 100).round()}% · 蛋白 ${((_macroGoalPcts!.protein ?? 0.15) * 100).round()}% · 脂肪 ${((_macroGoalPcts!.fat ?? 0.25) * 100).round()}%${_macroGoalPcts!.carbs == null && _macroGoalPcts!.protein == null && _macroGoalPcts!.fat == null ? '（默认）' : ''}',
                          '目前：碳水 ${((_macroGoalPcts!.carbs ?? 0.60) * 100).round()}% · 蛋白 ${((_macroGoalPcts!.protein ?? 0.15) * 100).round()}% · 脂肪 ${((_macroGoalPcts!.fat ?? 0.25) * 100).round()}%${_macroGoalPcts!.carbs == null && _macroGoalPcts!.protein == null && _macroGoalPcts!.fat == null ? '（預設）' : ''}',
                          'Actual: carbos ${((_macroGoalPcts!.carbs ?? 0.60) * 100).round()}% · proteína ${((_macroGoalPcts!.protein ?? 0.15) * 100).round()}% · grasa ${((_macroGoalPcts!.fat ?? 0.25) * 100).round()}%',
                          'Current: carbs ${((_macroGoalPcts!.carbs ?? 0.60) * 100).round()}% · protein ${((_macroGoalPcts!.protein ?? 0.15) * 100).round()}% · fat ${((_macroGoalPcts!.fat ?? 0.25) * 100).round()}%',
                        ),
                  onTap: () => _showMacroSplitDialog(context),
                ),
                SettingsTile(
                  identifier: 'settings-per-meal-share',
                  palette: palette,
                  icon: Icons.restaurant_menu_rounded,
                  tint: SettingsRowTints.perMealShare(isDark),
                  title: S.of(context).settingsPerMealKcalShareLabel,
                  subtitle: _mealKcalShares == null
                      ? tr4('读取中…', '讀取中…', 'Cargando…', 'Loading…')
                      : tr4(
                          '当前：早 ${_mealKcalShares!['breakfast'] ?? 30}% · 午 ${_mealKcalShares!['lunch'] ?? 40}% · 晚 ${_mealKcalShares!['dinner'] ?? 20}% · 加餐 ${_mealKcalShares!['snack'] ?? 10}%',
                          '目前：早 ${_mealKcalShares!['breakfast'] ?? 30}% · 午 ${_mealKcalShares!['lunch'] ?? 40}% · 晚 ${_mealKcalShares!['dinner'] ?? 20}% · 加餐 ${_mealKcalShares!['snack'] ?? 10}%',
                          'Actual: desayuno ${_mealKcalShares!['breakfast'] ?? 30}% · comida ${_mealKcalShares!['lunch'] ?? 40}% · cena ${_mealKcalShares!['dinner'] ?? 20}% · snack ${_mealKcalShares!['snack'] ?? 10}%',
                          'Current: breakfast ${_mealKcalShares!['breakfast'] ?? 30}% · lunch ${_mealKcalShares!['lunch'] ?? 40}% · dinner ${_mealKcalShares!['dinner'] ?? 20}% · snack ${_mealKcalShares!['snack'] ?? 10}%',
                        ),
                  onTap: () => _showPerMealKcalShareDialog(context),
                ),
                SettingsTile(
                  identifier: 'settings-nutrient-goals',
                  palette: palette,
                  icon: Icons.spa_rounded,
                  tint: SettingsRowTints.nutrientGoals(isDark),
                  title: S.of(context).settingsNutrientGoalsLabel,
                  subtitle: _nutrientGoalOverrides == null
                      ? tr4('读取中…', '讀取中…', 'Cargando…', 'Loading…')
                      : _nutrientGoalOverrides == 0
                      ? tr4(
                          '当前：默认参考值（今日未自定义）',
                          '目前：預設參考值（今日未自定義）',
                          'Actual: valores de referencia por defecto',
                          'Current: default references (none customised today)',
                        )
                      : tr4(
                          '当前：今日已自定义 $_nutrientGoalOverrides 项',
                          '目前：今日已自定義 $_nutrientGoalOverrides 項',
                          'Actual: $_nutrientGoalOverrides personalizados hoy',
                          'Current: $_nutrientGoalOverrides customised today',
                        ),
                  showChevron: true,
                  onTap: () => _openNutrientGoalsScreen(context),
                ),
                SettingsTile(
                  identifier: 'settings-day-boundary',
                  palette: palette,
                  icon: Icons.schedule_rounded,
                  tint: SettingsRowTints.dayBoundary(isDark),
                  title: S.of(context).settingsDayStartLabel,
                  subtitle: tr4(
                    '当前：每日 ${_formatNotificationTime(state.dayStartOffsetHours, state.dayStartOffsetMinutes)} 起算',
                    '目前：每日 ${_formatNotificationTime(state.dayStartOffsetHours, state.dayStartOffsetMinutes)} 起算',
                    'Actual: el día empieza a las ${_formatNotificationTime(state.dayStartOffsetHours, state.dayStartOffsetMinutes)}',
                    'Current: day starts at ${_formatNotificationTime(state.dayStartOffsetHours, state.dayStartOffsetMinutes)}',
                  ),
                  onTap: () => _showDayBoundaryDialog(context),
                ),
              ],
            ),
            const SizedBox(height: Dimens.spacing20),
            SettingsCategoryHeader(
              palette: palette,
              label: S.of(context).settingsCategoryDisplay,
            ),
            SettingsGroup(
              palette: palette,
              tiles: [
                _SettingsSwitchTile(
                  identifier: 'settings-show-activity',
                  palette: palette,
                  icon: Icons.directions_run_rounded,
                  tint: SettingsRowTints.showActivity(isDark),
                  title: S.of(context).settingsShowActivityTracking,
                  subtitle: tr4(
                    '关闭后：主页与日记不再显示活动区，「+」里也没有活动入口；已记活动不删。',
                    '關閉後：主頁與日記不再顯示活動區，「+」裡也沒有活動入口；已記活動不刪。',
                    'Desactivado: se ocultan las secciones de actividad y la entrada +; lo registrado se conserva.',
                    'Off: activity sections and the + activity entry are hidden; logged activities are kept.',
                  ),
                  value: state.showActivityTracking,
                  onChanged: (bool value) {
                    _settingsBloc.setShowActivityTracking(value);
                    _settingsBloc.add(LoadSettingsEvent());
                    _homeBloc.add(LoadItemsEvent());
                    // DiaryBloc is a lazy singleton so its loaded state
                    // survives navigation. Without an explicit reload here
                    // the diary keeps the stale flag and the per-day
                    // Activity section stays visible after toggling off.
                    _diaryBloc.add(const LoadDiaryYearEvent());
                  },
                ),
                _SettingsSwitchTile(
                  identifier: 'settings-show-meal-macros',
                  palette: palette,
                  icon: Icons.bar_chart_rounded,
                  tint: SettingsRowTints.showMealMacros(isDark),
                  title: S.of(context).settingsShowMealMacros,
                  subtitle: tr4(
                    '关闭后：日记每餐标题下不再显示碳水/蛋白/脂肪小计，总量与守线不变。',
                    '關閉後：日記每餐標題下不再顯示碳水/蛋白/脂肪小計，總量與守線不變。',
                    'Desactivado: se ocultan los subtotales por comida en el diario; totales y límites no cambian.',
                    'Off: per-meal carb/protein/fat subtotals are hidden in Diary; totals and limits are unchanged.',
                  ),
                  value: state.showMealMacros,
                  onChanged: (bool value) async {
                    // Every reload below reads the flag back, so it must
                    // be stored first.
                    await _settingsBloc.setShowMealMacros(value);
                    _settingsBloc.add(LoadSettingsEvent());
                    _homeBloc.add(LoadItemsEvent());
                    // The Diary's meal headers read the flag from
                    // DiaryBloc, which keeps it until reloaded.
                    reloadDiaryAndTrends();
                  },
                ),
                _SettingsSwitchTile(
                  identifier: 'settings-show-micronutrients',
                  palette: palette,
                  icon: Icons.science_rounded,
                  tint: SettingsRowTints.showMicronutrients(isDark),
                  title: S.of(context).settingsShowMicronutrientsLabel,
                  subtitle: tr4(
                    '关闭后：食物详情不再展开微量营养素表；守线面板的判定照常计算。',
                    '關閉後：食物詳情不再展開微量營養素表；守線面板的判定照常計算。',
                    'Desactivado: se oculta la tabla de micronutrientes; los límites se siguen calculando.',
                    'Off: the micronutrient table is hidden on food pages; limit checks are still calculated.',
                  ),
                  value: state.showMicronutrients,
                  onChanged: (bool value) {
                    _settingsBloc.setShowMicronutrients(value);
                    _settingsBloc.add(LoadSettingsEvent());
                  },
                ),
                // #1518: one switch for every AI surface — the Snap meal tile,
                // the AI badges, the set-up offer and the AI meal
                // assistance row — and, while off, nothing is sent to a
                // model. Device-wide, like the keys it sits beside.
                _SettingsSwitchTile(
                  identifier: 'settings-show-ai',
                  palette: palette,
                  icon: Icons.auto_awesome_rounded,
                  tint: SettingsRowTints.showAi(isDark),
                  title: S.of(context).settingsShowAiFeaturesLabel,
                  subtitle: S.of(context).settingsShowAiFeaturesSubtitle,
                  value: !_aiHidden,
                  onChanged: (bool value) async {
                    setState(() => _aiHidden = !value);
                    try {
                      await _aiCredentials.setHidden(!value);
                    } catch (_) {
                      // fix26.57 (row31 R049): failed save rolls the
                      // switch back instead of showing unstored state.
                      if (mounted) setState(() => _aiHidden = value);
                      return;
                    }
                    await _refreshAiAssistState();
                  },
                ),
                // #160 follow-up: lets the user pick which nutrients show
                // on the diary's daily nutrient panel. Lives next to the
                // meal-detail micronutrient toggle above; both shape what
                // the user sees from the same underlying nutrient data.
                SettingsTile(
                  identifier: 'settings-nutrient-visibility',
                  palette: palette,
                  icon: Icons.tune_rounded,
                  tint: SettingsRowTints.nutrientVisibility(isDark),
                  title: S.of(context).settingsNutrientsLabel,
                  subtitle: _hiddenNutrientCount == null
                      ? S.of(context).settingsNutrientsSubtitle
                      : _hiddenNutrientCount == 0
                      ? tr4(
                          '当前：全部显示',
                          '目前：全部顯示',
                          'Actual: se muestran todos',
                          'Current: all shown',
                        )
                      : tr4(
                          '当前：已隐藏 $_hiddenNutrientCount 项',
                          '目前：已隱藏 $_hiddenNutrientCount 項',
                          'Actual: $_hiddenNutrientCount ocultos',
                          'Current: $_hiddenNutrientCount hidden',
                        ),
                  onTap: () => _openNutrientVisibilityScreen(context),
                ),
              ],
            ),
            const SizedBox(height: Dimens.spacing20),
            SettingsCategoryHeader(
              palette: palette,
              label: S.of(context).settingsCategoryAppearance,
            ),
            SettingsGroup(
              palette: palette,
              tiles: [
                SettingsTile(
                  identifier: 'settings-theme',
                  palette: palette,
                  icon: Icons.brightness_medium_rounded,
                  tint: SettingsRowTints.theme(isDark),
                  title: S.of(context).settingsThemeLabel,
                  subtitle: switch (state.appTheme) {
                    AppThemeEntity.system =>
                      S.of(context).settingsThemeSystemDefaultLabel,
                    AppThemeEntity.light =>
                      S.of(context).settingsThemeLightLabel,
                    AppThemeEntity.dark => S.of(context).settingsThemeDarkLabel,
                  },
                  onTap: () => _showThemeDialog(context, state.appTheme),
                ),
                SettingsTile(
                  identifier: 'settings-accent-colour',
                  palette: palette,
                  icon: Icons.palette_rounded,
                  tint: SettingsRowTints.accentColour(isDark),
                  title: S.of(context).settingsAccentColourTitle,
                  subtitle: _accentSubtitle(
                    context,
                    useMaterialYou: state.useMaterialYou,
                    accentColor: state.accentColor,
                  ),
                  trailing: _AccentTrailingSwatch(
                    useMaterialYou: state.useMaterialYou,
                    accentColor: state.accentColor,
                  ),
                  onTap: () => Navigator.of(
                    context,
                  ).pushNamed(NavigationOptions.accentColourRoute),
                ),
                SettingsTile(
                  identifier: 'settings-language',
                  palette: palette,
                  icon: Icons.language_rounded,
                  tint: SettingsRowTints.language(isDark),
                  title: S.of(context).settingsLanguageLabel,
                  subtitle:
                      _localeDisplayName(state.selectedLocale) ??
                      S.of(context).settingsThemeSystemDefaultLabel,
                  onTap: () =>
                      _showLanguageDialog(context, state.selectedLocale),
                ),
              ],
            ),
            const SizedBox(height: Dimens.spacing20),
            SettingsCategoryHeader(
              palette: palette,
              label: S.of(context).settingsNotificationsLabel,
            ),
            SettingsGroup(
              palette: palette,
              tiles: [
                _SettingsSwitchTile(
                  identifier: 'settings-notifications',
                  palette: palette,
                  icon: Icons.notifications_rounded,
                  tint: SettingsRowTints.notifications(isDark),
                  title: S.of(context).settingsNotificationsLabel,
                  subtitle: state.notificationsEnabled
                      ? '${S.of(context).settingsNotificationsTimeLabel(_formatNotificationTime(state.notificationHour, state.notificationMinute))}'
                            '${tr4('；关闭后不再提醒记录，已记数据不受影响。', '；關閉後不再提醒記錄，已記資料不受影響。', '; al desactivarlo dejan de llegar los recordatorios, los datos no se ven afectados.', '; turning off stops reminders, data is unaffected.')}'
                      : tr4(
                          '关闭状态：不会收到每日记录提醒。',
                          '關閉狀態：不會收到每日記錄提醒。',
                          'Desactivado: no recibirás el recordatorio diario de registro.',
                          'Off: no daily logging reminder.',
                        ),
                  value: state.notificationsEnabled,
                  onChanged: (bool value) =>
                      _onNotificationToggled(context, value, state),
                ),
                if (state.notificationsEnabled)
                  SettingsTile(
                    identifier: 'settings-notification-time',
                    palette: palette,
                    icon: Icons.access_time_rounded,
                    tint: SettingsRowTints.notificationTime(isDark),
                    title: S
                        .of(context)
                        .settingsNotificationsTimeLabel(
                          _formatNotificationTime(
                            state.notificationHour,
                            state.notificationMinute,
                          ),
                        ),
                    subtitle: tr4(
                      '当前提醒时间，点按修改',
                      '目前提醒時間，點按修改',
                      'Hora actual del aviso; toca para cambiarla',
                      'Current reminder time; tap to change',
                    ),
                    onTap: () => _pickNotificationTime(
                      context,
                      TimeOfDay(
                        hour: state.notificationHour,
                        minute: state.notificationMinute,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: Dimens.spacing20),
            SettingsCategoryHeader(
              palette: palette,
              label: S.of(context).settingsCategoryData,
            ),
            SettingsGroup(
              palette: palette,
              tiles: [
                SettingsTile(
                  identifier: 'settings-food-sources',
                  palette: palette,
                  icon: Icons.travel_explore_rounded,
                  tint: SettingsRowTints.foodSources(isDark),
                  title: S.of(context).settingsFoodSourcesLabel,
                  subtitle: _disabledFoodSourceCount == null
                      ? S.of(context).settingsFoodSourcesSubtitle
                      : _disabledFoodSourceCount == 0
                      ? tr4(
                          '当前：全部食物库开启',
                          '目前：全部食物庫開啟',
                          'Actual: todas las bases activadas',
                          'Current: all food databases on',
                        )
                      : tr4(
                          '当前：已关闭 $_disabledFoodSourceCount 个可选库',
                          '目前：已關閉 $_disabledFoodSourceCount 個可選庫',
                          'Actual: $_disabledFoodSourceCount bases desactivadas',
                          'Current: $_disabledFoodSourceCount databases off',
                        ),
                  onTap: () => _openFoodSourcesScreen(context),
                ),
                SettingsTile(
                  identifier: 'settings-health-sync',
                  palette: palette,
                  icon: Icons.favorite_rounded,
                  tint: SettingsRowTints.healthSync(isDark),
                  // The platform's own product name, so the row reads as
                  // the thing users already know ("Health Connect"), not
                  // as a generic feature label.
                  title: healthPlatformName,
                  subtitle: state.healthImportEnabled
                      ? tr4(
                          '当前：已开启${state.healthWorkoutKcalMultiplier == null ? '' : '（计入 ${(state.healthWorkoutKcalMultiplier! * 100).round()}%）'}',
                          '目前：已開啟${state.healthWorkoutKcalMultiplier == null ? '' : '（計入 ${(state.healthWorkoutKcalMultiplier! * 100).round()}%）'}',
                          'Actual: activado${state.healthWorkoutKcalMultiplier == null ? '' : ' (${(state.healthWorkoutKcalMultiplier! * 100).round()}%)'}',
                          'Current: on${state.healthWorkoutKcalMultiplier == null ? '' : ' (${(state.healthWorkoutKcalMultiplier! * 100).round()}% credited)'}',
                        )
                      : tr4(
                          '当前：未开启',
                          '目前：未開啟',
                          'Actual: desactivado',
                          'Current: off',
                        ),
                  showChevron: true,
                  onTap: () => _openHealthSyncScreen(context),
                ),
                SettingsTile(
                  identifier: 'settings-import-custom-food',
                  palette: palette,
                  icon: Icons.restaurant_menu_rounded,
                  tint: SettingsRowTints.importCustomFood(isDark),
                  title: S.of(context).importCustomFoodDataLabel,
                  subtitle: tr4(
                    '从文件导入自定义食物，只存本机',
                    '從檔案匯入自定義食物，只存本機',
                    'Importa alimentos personalizados desde un archivo',
                    'Import custom foods from a file, stored on device',
                  ),
                  onTap: () => _showImportCustomFoodDataDialog(context),
                ),
                // 通用导入：用户粘贴自己的食材文本/JSON，app 不内置
                // 任何个人食物数据（2026-12-20 隐私修复）。
                SettingsTile(
                  identifier: 'settings-import-custom-food-text',
                  palette: palette,
                  icon: Icons.kitchen_rounded,
                  tint: SettingsRowTints.pasteImportFood(isDark),
                  title: tr4(
                    '粘贴导入我的食材',
                    '貼上匯入我的食材',
                    'Importar alimentos pegando texto',
                    'Import my foods by pasting',
                  ),
                  subtitle: tr4(
                    '粘贴文本或JSON（每100g），只存本机',
                    '貼上文字或JSON（每100g），只存本機',
                    'Pega texto o JSON (por 100 g), solo en el dispositivo',
                    'Paste text or JSON (per 100 g), on-device only',
                  ),
                  onTap: () => _showPasteImportDialog(context),
                ),
                SettingsTile(
                  identifier: 'settings-full-backup',
                  palette: palette,
                  icon: Icons.backup_rounded,
                  tint: SettingsRowTints.fullBackup(isDark),
                  title: tr4(
                    '导出 / 导入全部数据（JSON 备份）',
                    '匯出 / 匯入全部資料（JSON 備份）',
                    'Exportar / importar todo (copia JSON)',
                    'Export / import all data (JSON backup)',
                  ),
                  subtitle: tr4(
                    '记录+自定义食物+设置，一个文件；可下载/分享/复制，导入前先确认',
                    '記錄+自定義食物+設定，一個檔案；可下載/分享/複製，匯入前先確認',
                    'Registros, alimentos y ajustes en un archivo; descargar, compartir o copiar',
                    'Records, custom foods and settings in one file; download, share or copy',
                  ),
                  showChevron: true,
                  onTap: () => FullBackupDialog.show(context),
                ),
                SettingsTile(
                  identifier: 'settings-competitor-import',
                  palette: palette,
                  icon: Icons.move_to_inbox_rounded,
                  tint: SettingsRowTints.competitorImport(isDark),
                  title: tr4(
                    '导入 Cronometer / MyFitnessPal 数据',
                    '匯入 Cronometer / MyFitnessPal 資料',
                    'Importar datos de Cronometer / MyFitnessPal',
                    'Import Cronometer / MyFitnessPal data',
                  ),
                  subtitle: tr4(
                    'servings.csv / Nutrition Summary CSV，预览确认后合并导入记录',
                    'servings.csv / Nutrition Summary CSV，預覽確認後合併匯入記錄',
                    'servings.csv / CSV Nutrition Summary, con vista previa antes de fusionar',
                    'servings.csv / Nutrition Summary CSV, previewed before merging',
                  ),
                  showChevron: true,
                  onTap: () => CompetitorCsvImportDialog.show(context),
                ),
                SettingsTile(
                  identifier: 'settings-export-import',
                  palette: palette,
                  icon: Icons.import_export_rounded,
                  tint: SettingsRowTints.exportImport(isDark),
                  title: S.of(context).exportImportAppDataLabel,
                  subtitle: tr4(
                    '导出或导入 app 数据文件',
                    '匯出或匯入 app 資料檔案',
                    'Exporta o importa el archivo de datos',
                    'Export or import the app data file',
                  ),
                  onTap: () => _showExportImportDialog(context),
                ),
                SettingsTile(
                  identifier: 'settings-clear-cache',
                  palette: palette,
                  icon: Icons.cached_rounded,
                  tint: SettingsRowTints.clearCache(isDark),
                  title: S.of(context).clearOffCacheLabel,
                  subtitle: S
                      .of(context)
                      .clearOffCacheSubtitle(
                        state.offCacheCount,
                        _formatBytes(state.offCacheSizeBytes),
                      ),
                  enabled: state.offCacheCount > 0,
                  onTap: () => _confirmClearOffCache(context),
                ),
                SettingsTile(
                  identifier: 'settings-delete-all-data',
                  palette: palette,
                  icon: Icons.delete_forever_rounded,
                  tint: SettingsRowTints.deleteAllData(isDark),
                  iconColor: error,
                  titleColor: error,
                  title: S.of(context).settingsDeleteAllDataLabel,
                  subtitle: S.of(context).settingsDeleteAllDataSubtitle,
                  onTap: () => _confirmDeleteAllData(context),
                ),
              ],
            ),
            const SizedBox(height: Dimens.spacing20),
            SettingsCategoryHeader(
              palette: palette,
              label: S.of(context).settingsCategoryAbout,
            ),
            SettingsGroup(
              palette: palette,
              tiles: [
                // GY 2026-12-24: Tip Jar / Support entry removed —
                // purely free, non-lucrative positioning; no IAP entry.
                SettingsTile(
                  identifier: 'settings-privacy',
                  palette: palette,
                  icon: Icons.policy_rounded,
                  tint: SettingsRowTints.privacy(isDark),
                  title: S.of(context).settingsPrivacySettings,
                  subtitle: state.isDemoData
                      ? tr4(
                          '当前：演示数据，崩溃报告锁定关闭',
                          '目前：演示資料，崩潰報告鎖定關閉',
                          'Actual: datos de demostración, informes bloqueados',
                          'Current: demo data, crash reports locked off',
                        )
                      : state.sendAnonymousData
                      ? tr4(
                          '当前：崩溃报告开',
                          '目前：崩潰報告開',
                          'Actual: informes de fallos activados',
                          'Current: crash reports on',
                        )
                      : tr4(
                          '当前：崩溃报告关',
                          '目前：崩潰報告關',
                          'Actual: informes de fallos desactivados',
                          'Current: crash reports off',
                        ),
                  onTap: () => _showPrivacyDialog(
                    context,
                    state.sendAnonymousData,
                    isDemoData: state.isDemoData,
                  ),
                ),
                SettingsTile(
                  identifier: 'settings-disclaimer',
                  palette: palette,
                  icon: Icons.description_rounded,
                  tint: SettingsRowTints.disclaimer(isDark),
                  title: S.of(context).settingsDisclaimerLabel,
                  subtitle: tr4(
                    '健康免责声明全文',
                    '健康免責聲明全文',
                    'Texto completo del aviso de salud',
                    'Full health disclaimer',
                  ),
                  onTap: () => _showDisclaimerDialog(context),
                ),
                SettingsTile(
                  identifier: 'settings-sources',
                  palette: palette,
                  icon: Icons.menu_book_rounded,
                  tint: SettingsRowTints.sources(isDark),
                  title: S.of(context).settingsSourcesLabel,
                  subtitle: tr4(
                    '营养参考来源与出处',
                    '營養參考來源與出處',
                    'Fuentes de las referencias nutricionales',
                    'Nutrition reference sources',
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SourcesScreen()),
                  ),
                ),
                SettingsTile(
                  identifier: 'settings-feedback',
                  palette: palette,
                  icon: Icons.feedback_rounded,
                  tint: SettingsRowTints.feedback(isDark),
                  title: tr4(
                    '反馈与帮助（常见问题）',
                    '回饋與幫助（常見問題）',
                    'Comentarios y ayuda (FAQ)',
                    'Feedback & help (FAQ)',
                  ),
                  subtitle: tr4(
                    '分类反馈、自动带版本，一键发邮件；附五问解答',
                    '分類回饋、自動帶版本，一鍵發郵件；附五問解答',
                    'Comentarios por correo con versión adjunta; cinco preguntas frecuentes',
                    'Categorised feedback by email, version attached; five FAQs included',
                  ),
                  showChevron: true,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => FeedbackScreen(
                        fromPage: tr4('设置', '設定', 'Ajustes', 'Settings'),
                      ),
                    ),
                  ),
                ),
                SettingsTile(
                  identifier: 'settings-replay-guide',
                  palette: palette,
                  icon: Icons.tips_and_updates_rounded,
                  tint: SettingsRowTints.replayGuide(isDark),
                  title: tr4(
                    '重播新手引导',
                    '重播新手引導',
                    'Repetir la guía inicial',
                    'Replay starter guide',
                  ),
                  subtitle: tr4(
                    '三步浮泡：加食物 / 守线条 / 补剂，可跳过',
                    '三步浮泡：加食物 / 守線條 / 補劑，可跳過',
                    'Tres burbujas: añadir comida / barras de límites / suplementos',
                    'Three bubbles: add food / limit bars / supplements',
                  ),
                  onTap: () {
                    Navigator.of(context).popUntil((r) => r.isFirst);
                    BubbleGuideReplay.request();
                  },
                ),
                SettingsTile(
                  identifier: 'settings-about',
                  palette: palette,
                  icon: Icons.error_outline_rounded,
                  tint: SettingsRowTints.about(isDark),
                  title: S.of(context).settingAboutLabel,
                  subtitle: tr4(
                    '当前版本 ${state.versionNumber} · BUILD ${AppConst.buildTag}',
                    '目前版本 ${state.versionNumber} · BUILD ${AppConst.buildTag}',
                    'Versión actual ${state.versionNumber} · BUILD ${AppConst.buildTag}',
                    'Current version ${state.versionNumber} · BUILD ${AppConst.buildTag}',
                  ),
                  onTap: () => _showAboutDialog(context),
                ),
              ],
            ),
            const SizedBox(height: Dimens.spacing24),
            const SizedBox(height: Dimens.spacing20),
            SettingsCategoryHeader(
              palette: palette,
              label: tr4(
                '高级（可选，默认不用）',
                '進階（可選，預設不用）',
                'Avanzado (opcional)',
                'Advanced (optional, off by default)',
              ),
            ),
            SettingsGroup(
              palette: palette,
              tiles: [
                // Self-supplied API key lives deep in settings: the
                // free paste channel is the main path, this is an
                // optional enhancement at the user's own cost.
                if (!_aiHidden)
                  SettingsTile(
                    identifier: 'settings-ai-assist',
                    palette: palette,
                    icon: Icons.key_rounded,
                    tint: SettingsRowTints.aiAssistKey(isDark),
                    title: tr4(
                      '自备 API Key（可选增强）',
                      '自備 API Key（可選增強）',
                      'Tu propia clave API (opcional)',
                      'Your own API key (optional)',
                    ),
                    subtitle:
                        _aiAssistSubtitle(context) ??
                        tr4(
                          '默认不用，免费粘贴解析已够用；填写处有一步步教学，费用自担',
                          '預設不用，免費貼上解析已夠用；填寫處有一步步教學，費用自擔',
                          'No hace falta: pegar texto gratis basta; coste por tu cuenta',
                          'Not needed by default; free paste parsing suffices, at your own cost',
                        ),
                    badge: S.of(context).aiAssistExperimentalLabel,
                    onTap: () => _openAiAssistDialog(context),
                  ),
              ],
            ),
            const SizedBox(height: Dimens.spacing24),
            AppBannerVersion(versionNumber: state.versionNumber),
          ];

          if (widget.embedded) {
            return Column(mainAxisSize: MainAxisSize.min, children: children);
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              Dimens.spacing16,
              Dimens.spacing16,
              Dimens.spacing16,
              Dimens.spacing32,
            ),
            children: children,
          );
        }
        return const SizedBox();
      },
    );
    if (widget.embedded) return body;
    return Scaffold(
      appBar: AppBar(title: Text(S.of(context).settingsLabel)),
      body: body,
    );
  }

  String _formatNotificationTime(int hour, int minute) {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _onNotificationToggled(
    BuildContext context,
    bool enabled,
    SettingsLoadedState state,
  ) async {
    final l10n = S.of(context);
    final locale = Localizations.localeOf(context);
    final notificationService = locator<NotificationService>();
    await notificationService.initialize();
    if (enabled) {
      final granted = await notificationService.requestPermission();
      if (!granted) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.notificationsPermissionDeniedSnack)),
          );
        }
        return;
      }
    }
    // Saves the choice and schedules or cancels in one step, in turn with
    // any language-change refresh still running.
    await locator<DailyReminderScheduler>().setEnabled(enabled, locale: locale);
    _settingsBloc.add(LoadSettingsEvent());
  }

  Future<void> _pickNotificationTime(
    BuildContext context,
    TimeOfDay current,
  ) async {
    final locale = Localizations.localeOf(context);
    final picked = await showTimePicker(context: context, initialTime: current);
    if (picked == null) return;
    await locator<DailyReminderScheduler>().setTime(
      picked.hour,
      picked.minute,
      locale: locale,
    );
    _settingsBloc.add(LoadSettingsEvent());
  }

  void _showFoodUnitsDialog(
    BuildContext context,
    bool currentUsesImperial,
  ) async {
    bool selectedUsesImperial = currentUsesImperial;
    final shouldUpdate = await showDialog<bool?>(
      context: context,
      builder: (context) {
        return AlertDialog(
          contentPadding: EdgeInsets.zero,
          title: Text(S.of(context).settingsFoodUnitsLabel),
          content: StatefulBuilder(
            builder:
                (
                  BuildContext context,
                  void Function(void Function()) setState,
                ) {
                  return RadioGroup<bool>(
                    groupValue: selectedUsesImperial,
                    onChanged: (value) {
                      setState(() {
                        selectedUsesImperial = value ?? false;
                      });
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RadioListTile<bool>(
                          title: Text(S.of(context).settingsFoodUnitsMetric),
                          value: false,
                        ),
                        RadioListTile<bool>(
                          title: Text(S.of(context).settingsFoodUnitsImperial),
                          value: true,
                        ),
                      ],
                    ),
                  );
                },
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(S.of(context).dialogCancelLabel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(S.of(context).dialogOKLabel),
            ),
          ],
        );
      },
    );
    if (shouldUpdate == true) {
      _settingsBloc.setUsesImperialFoodUnits(selectedUsesImperial);
      _settingsBloc.add(LoadSettingsEvent());
      _homeBloc.add(LoadItemsEvent());
      // Profile's water goal and the Trends water card follow the food
      // unit too, and both keep their loaded state (#1306).
      _profileBloc.add(LoadProfileEvent());
      reloadDiaryAndTrends();
    }
  }

  void _showHeightUnitsDialog(
    BuildContext context,
    bool currentUsesImperial,
  ) async {
    bool selectedUsesImperial = currentUsesImperial;
    final shouldUpdate = await showDialog<bool?>(
      context: context,
      builder: (context) {
        return AlertDialog(
          contentPadding: EdgeInsets.zero,
          title: Text(S.of(context).settingsHeightUnitsLabel),
          content: StatefulBuilder(
            builder:
                (
                  BuildContext context,
                  void Function(void Function()) setState,
                ) {
                  return RadioGroup<bool>(
                    groupValue: selectedUsesImperial,
                    onChanged: (value) {
                      setState(() {
                        selectedUsesImperial = value ?? false;
                      });
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RadioListTile<bool>(
                          title: Text(S.of(context).settingsHeightUnitsMetric),
                          value: false,
                        ),
                        RadioListTile<bool>(
                          title: Text(
                            S.of(context).settingsHeightUnitsImperial,
                          ),
                          value: true,
                        ),
                      ],
                    ),
                  );
                },
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(S.of(context).dialogCancelLabel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(S.of(context).dialogOKLabel),
            ),
          ],
        );
      },
    );
    if (shouldUpdate == true) {
      _settingsBloc.setUsesImperialHeightUnits(selectedUsesImperial);
      _settingsBloc.add(LoadSettingsEvent());
      _profileBloc.add(LoadProfileEvent());
    }
  }

  void _showBodyWeightUnitDialog(
    BuildContext context,
    BodyWeightUnit currentUnit,
  ) async {
    BodyWeightUnit selectedUnit = currentUnit;
    final shouldUpdate = await showDialog<bool?>(
      context: context,
      builder: (context) {
        return AlertDialog(
          contentPadding: EdgeInsets.zero,
          title: Text(S.of(context).settingsBodyWeightUnitLabel),
          content: StatefulBuilder(
            builder:
                (
                  BuildContext context,
                  void Function(void Function()) setState,
                ) {
                  return RadioGroup<BodyWeightUnit>(
                    groupValue: selectedUnit,
                    onChanged: (value) {
                      setState(() {
                        selectedUnit = value ?? BodyWeightUnit.kg;
                      });
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RadioListTile<BodyWeightUnit>(
                          title: Text(S.of(context).kgLabel),
                          value: BodyWeightUnit.kg,
                        ),
                        RadioListTile<BodyWeightUnit>(
                          title: Text(S.of(context).lbsLabel),
                          value: BodyWeightUnit.lb,
                        ),
                        RadioListTile<BodyWeightUnit>(
                          title: Text(S.of(context).stLabel),
                          value: BodyWeightUnit.st,
                        ),
                      ],
                    ),
                  );
                },
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(S.of(context).dialogCancelLabel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(S.of(context).dialogOKLabel),
            ),
          ],
        );
      },
    );
    if (shouldUpdate == true) {
      _settingsBloc.setBodyWeightUnit(selectedUnit);
      _settingsBloc.add(LoadSettingsEvent());
      // Body weight shows on the profile card, the home weight chip, and the
      // Trends weight chart, so all three need to re-read the new unit. Keep
      // the Trends range the user had picked rather than snapping back to the
      // default.
      _profileBloc.add(LoadProfileEvent());
      _homeBloc.add(const LoadItemsEvent());
      final trendsState = _trendsBloc.state;
      _trendsBloc.add(
        LoadTrendsEvent(
          rangeDays: trendsState is TrendsLoaded ? trendsState.rangeDays : 7,
        ),
      );
    }
  }

  // #177: Pick between kilocalories (default) and kilojoules for the
  // energy display unit. Internal storage stays in kcal; this only
  // toggles how energy is rendered everywhere it appears.
  void _showEnergyUnitDialog(
    BuildContext context,
    bool currentUsesKilojoules,
  ) async {
    bool selectedUsesKilojoules = currentUsesKilojoules;
    final shouldUpdate = await showDialog<bool?>(
      context: context,
      builder: (context) {
        return AlertDialog(
          contentPadding: EdgeInsets.zero,
          title: Text(S.of(context).settingsEnergyUnitLabel),
          content: StatefulBuilder(
            builder:
                (
                  BuildContext context,
                  void Function(void Function()) setState,
                ) {
                  return RadioGroup<bool>(
                    groupValue: selectedUsesKilojoules,
                    onChanged: (value) {
                      setState(() {
                        selectedUsesKilojoules = value ?? false;
                      });
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RadioListTile<bool>(
                          title: Text(S.of(context).energyUnitKcalLabel),
                          value: false,
                        ),
                        RadioListTile<bool>(
                          title: Text(S.of(context).energyUnitKjLabel),
                          value: true,
                        ),
                      ],
                    ),
                  );
                },
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(S.of(context).dialogCancelLabel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(S.of(context).dialogOKLabel),
            ),
          ],
        );
      },
    );
    if (shouldUpdate == true) {
      _settingsBloc.setUsesKilojoules(selectedUsesKilojoules);
      _settingsBloc.add(LoadSettingsEvent());
      if (context.mounted) {
        Provider.of<EnergyUnitProvider>(
          context,
          listen: false,
        ).updateUsesKilojoules(selectedUsesKilojoules);
      }
    }
  }

  Future<void> _showKcalAdjustmentDialog(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (context) => KcalAdjustmentDialog(
        settingsBloc: _settingsBloc,
        profileBloc: _profileBloc,
        homeBloc: _homeBloc,
      ),
    );
    _refreshRowSummaries();
  }

  Future<void> _showMacroSplitDialog(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (context) =>
          MacroSplitDialog(settingsBloc: _settingsBloc, homeBloc: _homeBloc),
    );
    _refreshRowSummaries();
  }

  Future<void> _showPerMealKcalShareDialog(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (context) => PerMealKcalShareDialog(
        settingsBloc: _settingsBloc,
        homeBloc: _homeBloc,
        calendarDayBloc: _calendarDayBloc,
      ),
    );
    _refreshRowSummaries();
  }

  Future<void> _openNutrientGoalsScreen(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NutrientGoalsScreen(
          settingsBloc: _settingsBloc,
          profileBloc: _profileBloc,
          diaryBloc: _diaryBloc,
          calendarDayBloc: _calendarDayBloc,
          homeBloc: _homeBloc,
        ),
      ),
    );
    _refreshRowSummaries();
  }

  void _showDayBoundaryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => DiaryDayBoundaryDialog(
        settingsBloc: _settingsBloc,
        homeBloc: _homeBloc,
        diaryBloc: _diaryBloc,
        calendarDayBloc: _calendarDayBloc,
      ),
    );
  }

  void _showExportImportDialog(BuildContext context) {
    showDialog(context: context, builder: (context) => ExportImportDialog());
  }

  void _showImportCustomFoodDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => ImportCustomFoodDataDialog(),
    );
  }

  Future<void> _openNutrientVisibilityScreen(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const NutrientVisibilityScreen()),
    );
    _refreshRowSummaries();
  }

  Future<void> _refreshAiAssistState() async {
    final summary = await _aiCredentials.readSummary();
    final hidden = await _aiCredentials.isHidden();
    if (!mounted) return;
    setState(() {
      _aiHidden = hidden;
      _aiConfigured = summary.configured;
      _aiEnabled = summary.enabled;
      _aiEndpoint = summary.endpoint;
      _aiProvider = summary.provider;
    });
  }

  Future<void> _refreshRowSummaries() async {
    try {
      final kcalAdjustment = await _settingsBloc.getKcalAdjustment();
      final carbs = await _settingsBloc.getUserCarbGoalPct();
      final protein = await _settingsBloc.getUserProteinGoalPct();
      final fat = await _settingsBloc.getUserFatGoalPct();
      final shares = await _settingsBloc.getMealKcalSharesPct();
      final config = await locator<GetConfigUsecase>().getConfig();
      final today = await _settingsBloc.getTodayTrackedDay(
        await _settingsBloc.getCurrentLogicalDay(),
      );
      if (!mounted) return;
      setState(() {
        _kcalAdjustment = kcalAdjustment;
        _macroGoalPcts = (carbs: carbs, protein: protein, fat: fat);
        _mealKcalShares = shares;
        _hiddenNutrientCount = config.nutrientPanelVisibility.values
            .where((visible) => !visible)
            .length;
        _disabledFoodSourceCount = config.foodSourceToggles.values
            .where((enabled) => !enabled)
            .length;
        _nutrientGoalOverrides = [
          today?.fibreGoal,
          today?.satFatGoal,
          today?.sugarsGoal,
          today?.sodiumGoal,
          today?.calciumGoal,
          today?.ironGoal,
          today?.potassiumGoal,
          today?.vitaminDGoal,
          today?.vitaminB12Goal,
          today?.magnesiumGoal,
        ].where((goal) => goal != null).length;
      });
    } catch (_) {
      // Partial/test locator: subtitles keep their reading state and
      // the next return to this screen retries.
    }
  }

  /// The tile is the only place the destination is visible without opening
  /// the dialog, so the "on" state names it.
  ///
  /// The switch itself lives in [aiAssistSubtitle], shared with onboarding's
  /// Other options page since #728 — one exhaustive site rather than two that
  /// can disagree about who is being sent to.
  String? _aiAssistSubtitle(BuildContext context) => aiAssistSubtitle(
    S.of(context),
    configured: _aiConfigured,
    endpoint: _aiEndpoint,
    enabled: _aiEnabled,
    provider: _aiProvider,
  );

  Future<void> _openAiAssistDialog(BuildContext context) async {
    await AiAssistDialog.show(
      context,
      _aiCredentials,
      probeRunner: _aiProbeRunner,
    );
    // Unconditionally, not only when the dialog reports a change: the
    // subtitle is cheap to recompute and a stale one misdescribes what
    // leaves the device.
    await _refreshAiAssistState();
  }

  Future<void> _openFoodSourcesScreen(BuildContext context) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const FoodSourcesScreen()));
    _refreshRowSummaries();
  }

  Future<void> _openHealthSyncScreen(BuildContext context) async {
    // The named route rather than a direct push: Health Connect can ask for
    // this same screen from outside the app (#927), and one registration is
    // easier to keep honest than two ways in.
    await Navigator.of(context).pushNamed(NavigationOptions.healthSyncRoute);
    _settingsBloc.add(LoadSettingsEvent());
    _refreshRowSummaries();
  }

  Future<void> _confirmClearOffCache(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.of(context).clearOffCacheConfirmTitle),
        content: Text(S.of(context).clearOffCacheConfirmContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(S.of(context).dialogCancelLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(S.of(context).dialogOKLabel),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _settingsBloc.clearOffCache();
    }
  }

  Future<void> _confirmDeleteAllData(BuildContext context) async {
    final l10n = S.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsDeleteAllDataConfirmTitle),
        content: Text(l10n.settingsDeleteAllDataConfirmContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.dialogCancelLabel),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.settingsDeleteAllDataConfirmAction),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await locator<DeleteAllUserDataUsecase>().deleteAll();
    if (!mounted) return;
    navigator.pushNamedAndRemoveUntil(
      NavigationOptions.onboardingRoute,
      (_) => false,
    );
  }

  /// Format a byte count for display in the cache-clear tile subtitle.
  /// Uses KB up to 1 MB, then MB with one decimal place above that.
  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  void _showThemeDialog(BuildContext context, AppThemeEntity currentAppTheme) {
    AppThemeEntity selectedTheme = currentAppTheme;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          contentPadding: EdgeInsets.zero,
          title: Text(S.of(context).settingsThemeLabel),
          content: StatefulBuilder(
            builder:
                (
                  BuildContext context,
                  void Function(void Function()) setState,
                ) {
                  return RadioGroup(
                    groupValue: selectedTheme,
                    onChanged: (value) {
                      setState(() {
                        selectedTheme = value as AppThemeEntity;
                      });
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RadioListTile(
                          title: Text(
                            S.of(context).settingsThemeSystemDefaultLabel,
                          ),
                          value: AppThemeEntity.system,
                        ),
                        RadioListTile(
                          title: Text(S.of(context).settingsThemeLightLabel),
                          value: AppThemeEntity.light,
                        ),
                        RadioListTile(
                          title: Text(S.of(context).settingsThemeDarkLabel),
                          value: AppThemeEntity.dark,
                        ),
                      ],
                    ),
                  );
                },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(S.of(context).dialogCancelLabel),
            ),
            TextButton(
              onPressed: () async {
                _settingsBloc.setAppTheme(selectedTheme);
                _settingsBloc.add(LoadSettingsEvent());
                setState(() {
                  // Update Theme
                  Provider.of<ThemeModeProvider>(
                    context,
                    listen: false,
                  ).updateTheme(selectedTheme);
                });
                Navigator.of(context).pop();
              },
              child: Text(S.of(context).dialogOKLabel),
            ),
          ],
        );
      },
    );
  }

  String? _localeDisplayName(String? code) => shippedLocales[code];

  // Sentinel value meaning "follow system locale"
  static const _systemLocale = '';

  void _showLanguageDialog(BuildContext context, String? currentLocale) {
    String selectedCode = currentLocale ?? _systemLocale;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          contentPadding: EdgeInsets.zero,
          title: Text(S.of(context).settingsLanguageLabel),
          content: StatefulBuilder(
            builder:
                (
                  BuildContext context,
                  void Function(void Function()) setState,
                ) {
                  return RadioGroup<String>(
                    groupValue: selectedCode,
                    onChanged: (v) =>
                        setState(() => selectedCode = v as String),
                    // The list outgrows a short phone, so it scrolls
                    // between the title and the buttons (#1331).
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RadioListTile<String>(
                            title: Text(
                              S.of(context).settingsThemeSystemDefaultLabel,
                            ),
                            value: _systemLocale,
                          ),
                          ...shippedLocales.entries.map(
                            (e) => RadioListTile<String>(
                              title: Text(e.value),
                              value: e.key,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(S.of(context).dialogCancelLabel),
            ),
            TextButton(
              onPressed: () {
                final locale = selectedCode.isEmpty ? null : selectedCode;
                final localeProvider = Provider.of<LocaleProvider>(
                  context,
                  listen: false,
                );
                final configRepo = locator<ConfigRepository>();
                // Keep Android's per-app language picker in step, so someone
                // who later looks there finds the language they chose here
                // rather than a stale one. A no-op off Android and below
                // API 33. The pushed value is read back and recorded, so a
                // later clear in Android's picker is honoured even if this
                // pick never fires a locale-change callback. The whole write
                // shares the lock runtime reconciliation runs under, so an
                // OS clear being reconciled cannot undo it halfway.
                unawaited(
                  applyInAppLocaleChoice(
                    lock: localeSyncLock,
                    localeCode: locale,
                    persistSelectedLocale: _settingsBloc.setSelectedLocale,
                    applyToApp: () {
                      _settingsBloc.add(LoadSettingsEvent());
                      localeProvider.updateLocale(
                        locale != null ? parseLocaleCode(locale) : null,
                      );
                    },
                    pushToSystem: AppLocaleService.setApplicationLocale,
                    readSystemTag: AppLocaleService.getApplicationLocale,
                    markLocaleSyncSeeded: configRepo.setLocaleSyncSeeded,
                    clearLocaleSyncSeeded: configRepo.clearLocaleSyncSeeded,
                  ),
                );
                Navigator.of(context).pop();
              },
              child: Text(S.of(context).dialogOKLabel),
            ),
          ],
        );
      },
    );
  }

  void _showDisclaimerDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return const DisclaimerDialog();
      },
    );
  }

  /// 通用粘贴导入：用户粘贴自己的食材文本/JSON（每100g口径），
  /// 解析后存入本机自定义食物库，按名称查重。app 不内置个人数据。
  Future<void> _showPasteImportDialog(BuildContext context) async {
    final controller = TextEditingController();
    final messenger = ScaffoldMessenger.of(context);
    final locale = Localizations.localeOf(context);
    String t(String zh, String hant, String es, String en) =>
        uiText(locale, zh: zh, hant: hant, es: es, en: en);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          t(
            '粘贴导入我的食材',
            '貼上匯入我的食材',
            'Importar alimentos pegando texto',
            'Paste-import my foods',
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t(
                    '每行一种食材（每100g），例如：\n示例食材：100 kcal | 蛋白 10g | 碳水 20g | 脂肪 3g | 盐 0.5g\n也支持JSON数组。数据只保存在本机。',
                    '每行一種食材（每100g），例如：\n示例食材：100 kcal | 蛋白 10g | 碳水 20g | 脂肪 3g | 鹽 0.5g\n也支援JSON陣列。資料只儲存在本機。',
                    'Un alimento por línea (por 100 g), p. ej.:\nEjemplo: 100 kcal | proteína 10g | carbos 20g | grasa 3g | sal 0.5g\nTambién acepta un array JSON. Solo se guarda en este dispositivo.',
                    'One food per line (per 100 g), e.g.:\nExample food: 100 kcal | protein 10g | carbs 20g | fat 3g | salt 0.5g\nA JSON array also works. Stored only on this device.',
                  ),
                ),
                const SizedBox(height: 12),
                Semantics(
                  identifier: 'paste-import-text-field',
                  child: TextField(
                    controller: controller,
                    maxLines: 10,
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      hintText: t(
                        '在此粘贴…',
                        '在此貼上…',
                        'Pega aquí…',
                        'Paste here…',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(S.of(context).dialogCancelLabel),
          ),
          Semantics(
            identifier: 'paste-import-confirm',
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(t('导入', '匯入', 'Importar', 'Import')),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      // fix26.55 row29 residual: paste import is a real-data
      // import like zip/CSV/full-backup — clear demo samples
      // first, but only when something actually parses, so an
      // empty/garbage paste never exits demo by accident.
      if (parseCustomFoodText(controller.text).meals.isNotEmpty) {
        await clearDemoBeforeRealImport();
      }
      final result = await importCustomFoodText(
        locator<CustomMealDataSource>(),
        controller.text,
      );
      final parts = <String>[
        t(
          '新增${result.added}项',
          '新增${result.added}項',
          'Añadidos ${result.added}',
          'Added ${result.added}',
        ),
        if (result.skipped > 0)
          t(
            '${result.skipped}项已存在跳过',
            '${result.skipped}項已存在跳過',
            '${result.skipped} ya existían',
            '${result.skipped} already existed',
          ),
        if (result.errors.isNotEmpty)
          t(
            '${result.errors.length}行无法识别',
            '${result.errors.length}行無法識別',
            '${result.errors.length} líneas no reconocidas',
            '${result.errors.length} lines unrecognised',
          ),
      ];
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            t(
              '导入完成：${parts.join('，')}',
              '匯入完成：${parts.join('，')}',
              'Importación completa: ${parts.join(', ')}',
              'Import complete: ${parts.join(', ')}',
            ),
          ),
          duration: const Duration(seconds: 5),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            t(
              '导入失败：$e',
              '匯入失敗：$e',
              'Error al importar: $e',
              'Import failed: $e',
            ),
          ),
        ),
      );
    }
  }

  void _showPrivacyDialog(
    BuildContext context,
    bool hasAcceptedAnonymousData, {
    required bool isDemoData,
  }) async {
    // Crash reporting is not meaningful on synthetic demo data and would
    // still attach release diagnostics to a session that holds no real
    // user profile — keep the control off and locked while isDemoData.
    bool switchActive = isDemoData ? false : hasAcceptedAnonymousData;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(S.of(context).settingsPrivacySettings),
          content: StatefulBuilder(
            builder: (BuildContext context, void Function(void Function()) setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(S.of(context).sendCrashReports),
                    subtitle: Text(
                      uiText(
                        Localizations.localeOf(context),
                        zh: '打开后：崩溃时发送匿名诊断（不含食物记录）；关闭后只存本机日志。',
                        hant: '開啟後：崩潰時發送匿名診斷（不含食物記錄）；關閉後只存本機日誌。',
                        es: 'Activado: se envían diagnósticos anónimos de fallos (sin registros de comida). Desactivado: los registros quedan en este dispositivo.',
                        en: 'On: anonymous crash diagnostics are sent (no food records). Off: logs stay on this device.',
                      ),
                    ),
                    value: switchActive,
                    onChanged: isDemoData
                        ? null
                        : (bool value) {
                            setState(() {
                              switchActive = value;
                            });
                          },
                  ),
                  if (isDemoData) ...[
                    const SizedBox(height: 8),
                    Text(
                      S.of(context).settingsDemoPrivacyNote,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(S.of(context).dialogCancelLabel),
            ),
            TextButton(
              onPressed: () async {
                final accepted = isDemoData ? false : switchActive;
                await _settingsBloc.setHasAcceptedAnonymousData(accepted);
                if (!accepted) Sentry.close();
                _settingsBloc.add(LoadSettingsEvent());
                if (!context.mounted) return;
                Navigator.of(context).pop();
              },
              child: Text(S.of(context).dialogOKLabel),
            ),
          ],
        );
      },
    );
  }

  void _showAboutDialog(BuildContext context) async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    if (context.mounted) {
      showAboutDialog(
        context: context,
        applicationName: S.of(context).appTitle,
        applicationIcon: SizedBox(
          width: 40,
          child: Image.asset(
            Theme.of(context).brightness == Brightness.dark
                ? 'assets/icon/ont_logo_square_color_white_1024x1024.png'
                : 'assets/icon/ont_logo_square_color_back_1024x1024.png',
          ),
        ),
        applicationVersion: packageInfo.version,
        applicationLegalese: S.of(context).appLicenseLabel,
        children: [
          // BUILD-16: in-app credit / signature: Luces.
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('Luces'),
          ),
          TextButton(
            onPressed: () {
              _launchSourceCodeUrl(context);
            },
            child: Row(
              children: [
                const Icon(Icons.code_outlined),
                const SizedBox(width: 8.0),
                Text(S.of(context).settingsSourceCodeLabel),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              _launchPrivacyPolicyUrl(context);
            },
            child: Row(
              children: [
                const Icon(Icons.policy_outlined),
                const SizedBox(width: 8.0),
                Text(S.of(context).privacyPolicyLabel),
              ],
            ),
          ),
        ],
      );
    }
  }

  void _launchSourceCodeUrl(BuildContext context) async {
    openUrlOrShowError(context, AppConst.sourceCodeUrl);
  }

  void _launchPrivacyPolicyUrl(BuildContext context) async {
    openUrlOrShowError(
      context,
      URLConst.privacyPolicyFor(Localizations.localeOf(context).languageCode),
    );
  }
}

String _accentSubtitle(
  BuildContext context, {
  required bool useMaterialYou,
  required int? accentColor,
}) {
  final isAndroid = Theme.of(context).platform == TargetPlatform.android;
  if (isAndroid && useMaterialYou) {
    return S.of(context).settingsAccentSubtitleMaterialYou;
  }
  final locale = Localizations.localeOf(context);
  if (accentColor != null) {
    // Current colour by name (preset) or hex (custom), never a
    // bare "自定义" beside an unlabelled swatch.
    final name = accentPresetName(Color(accentColor), locale);
    final label = name ?? accentHex(accentColor);
    return uiText(
      locale,
      zh: '当前：$label',
      hant: '目前：$label',
      es: 'Actual: $label',
      en: 'Current: $label',
    );
  }
  final defaultName = accentPresetName(accentPresetColors.first, locale) ?? '';
  return uiText(
    locale,
    zh: '当前：$defaultName',
    hant: '目前：$defaultName',
    es: 'Actual: $defaultName',
    en: 'Current: $defaultName',
  );
}

class _AccentTrailingSwatch extends StatelessWidget {
  final bool useMaterialYou;
  final int? accentColor;

  const _AccentTrailingSwatch({
    required this.useMaterialYou,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final isAndroid = Theme.of(context).platform == TargetPlatform.android;
    if (isAndroid && useMaterialYou) {
      return Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const SweepGradient(
            colors: <Color>[
              Color(0xFFFF5252),
              Color(0xFFFFD740),
              Color(0xFF7AB8FF),
              Color(0xFF40C4FF),
              Color(0xFFB388FF),
              Color(0xFFFF5252),
            ],
          ),
        ),
      );
    }
    // No stored accent: preview the palette's default slate for the
    // current brightness (Sky blue is the icon colour, not the default).
    final color = accentColor != null
        ? Color(accentColor!)
        : (Theme.of(context).brightness == Brightness.dark
              ? AppPalette.dark.accent
              : AppPalette.light.accent);
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

/// Switch variant of [SettingsTile] for the boolean toggles.
class _SettingsSwitchTile extends StatelessWidget {
  final String? identifier;
  final AppPalette palette;
  final IconData icon;

  /// BUILD-17 full-page row tint pair; null keeps the accent wash.
  final ProfileRowTint? tint;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitchTile({
    this.identifier,
    required this.palette,
    required this.icon,
    this.tint,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final text = Theme.of(context).textTheme;
    final tile = SwitchListTile(
      secondary: SettingsIconChip(
        palette: palette,
        icon: icon,
        color: tint?.icon ?? accent,
        backgroundColor: tint?.background,
      ),
      title: Text(
        title,
        style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: text.bodyMedium?.copyWith(color: palette.textMuted),
            )
          : null,
      value: value,
      onChanged: onChanged,
    );
    if (identifier == null) return tile;
    return Semantics(identifier: identifier!, child: tile);
  }
}
