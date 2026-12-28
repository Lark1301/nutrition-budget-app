import 'dart:async';

import 'package:flutter/material.dart';
import 'package:opennutritracker/core/data/repository/intake_repository.dart';
import 'package:opennutritracker/core/domain/usecase/get_config_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/import_workouts_usecase.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/calendar_day_bloc.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/diary_bloc.dart';
import 'package:opennutritracker/core/presentation/main_tab_request.dart';
import 'package:opennutritracker/core/presentation/widgets/bubble_guide.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:opennutritracker/core/presentation/widgets/add_item_bottom_sheet.dart';
import 'package:opennutritracker/core/presentation/widgets/demo_mode_banner.dart';
import 'package:opennutritracker/features/profile/profile_colors.dart';
import 'package:opennutritracker/core/utils/health_rationale_service.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/meal_type_suggester.dart';
import 'package:opennutritracker/core/utils/calc/day_boundary_calc.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/core/utils/profile_completeness.dart';
import 'package:opennutritracker/core/presentation/widgets/wheel_selector.dart';
import 'package:opennutritracker/features/budget_levels/budget_day_sync.dart';
import 'package:opennutritracker/features/budget_levels/budget_levels_page.dart';
import 'package:opennutritracker/features/diary/diary_page.dart';
import 'package:opennutritracker/core/presentation/widgets/home_appbar.dart';
import 'package:opennutritracker/core/presentation/widgets/main_appbar.dart';
import 'package:opennutritracker/features/profile/profile_page.dart';
import 'package:opennutritracker/core/utils/demo_data_signal.dart';
import 'package:opennutritracker/features/trends/presentation/bloc/trends_bloc.dart';
import 'package:opennutritracker/features/trends/presentation/trends_page.dart';
import 'package:opennutritracker/generated/l10n.dart';

/// Bottom-bar / app-bar label for the 1-7 budget page, by locale
/// (BUILD-12 rename, GY final): Simplified Chinese 守线，
/// Traditional Chinese （繁體， script Hant or TW/HK/MO region)
/// 守線， Spanish Límites, everything else Limits. No l10n key exists for
/// this label yet (the panel's own strings are still hard-coded
/// phase-1B Chinese), so it branches here like the bubble guide.
/// Note: the shipped locale list currently offers a single bare
/// `zh` (see shipped_locales.dart), so the Hant branch only
/// fires for a system locale that reaches this widget with its
/// script/region intact — the separate Simplified/Traditional
/// picker option is audited, not yet shipped.
String budgetTabLabel(Locale locale) {
  if (locale.languageCode == 'zh') {
    final traditional =
        locale.scriptCode == 'Hant' ||
        const {'TW', 'HK', 'MO'}.contains(locale.countryCode);
    return traditional ? '守線' : '守线';
  }
  if (locale.languageCode == 'es') return 'Límites';
  return 'Limits';
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  /// Bottom-bar order (audit items 1+3, GY 2026-12-26): 1–7 budget
  /// levels / merged home+diary / trends / you. The merged page
  /// (DiaryPage: calendar + nutrient panel + meal sections, the full
  /// logging flow) is the default landing page, so the app opens on
  /// index 1, not on the levels page that now holds the old Home slot.
  /// The old HomePage is no longer in the stack: its dashboard and
  /// meal lists duplicated the merged page's panel and sections.
  static const int _levelsPageIndex = 0;
  static const int _mergedPageIndex = 1;
  static const int _trendsPageIndex = 2;
  static const int _youPageIndex = 3;

  int _selectedPageIndex = _mergedPageIndex;
  bool _isDemoData = false;
  bool _showBubbleGuide = false;

  /// Guards against two lifecycle events asking the platform at once. The
  /// platform side clears the flag on read, so a race would not open the
  /// screen twice — but it would spend two channel round trips finding out.
  bool _checkingHealthRationale = false;

  late List<Widget> _bodyPages;
  late List<PreferredSizeWidget> _appbarPages;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadConfigDrivenUi();
    // Health-workout auto-import used to hang off HomePage's
    // init/resume; with Home merged away it lives here so the merged
    // page keeps the same launch/resume import behaviour.
    unawaited(_importHealthWorkouts());
    BubbleGuideReplay.requests.addListener(_onBubbleGuideReplay);
    MainTabRequest.request.addListener(_onTabRequest);
    DemoDataSignal.cleared.addListener(_onDemoCleared);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeShowBubbleGuide();
      // fix25: legacy profile with invalid birthday/height/
      // weight gets guided completion (never locked out).
      unawaited(maybePromptProfileCompletion(context));
    });
  }

  /// Add-food flows request the diary tab before popping back
  /// (BUILD 20261226-11), so the user lands where the entry sits.
  void _onTabRequest() {
    final index = MainTabRequest.request.value;
    if (index == null || !mounted) return;
    MainTabRequest.request.value = null;
    _setPage(index);
  }

  /// First real record cleared demo mode (P0-01): registered
  /// sample rows were deleted before that record was stored, so
  /// this signal only hides the banner in place.
  void _onDemoCleared() {
    if (!mounted || DemoDataSignal.cleared.value != false) return;
    if (_isDemoData) setState(() => _isDemoData = false);
  }

  void _onBubbleGuideReplay() {
    if (!mounted) return;
    setState(() {
      // Replay starts on the merged landing page, where the guide's
      // diary-nav anchor now sits.
      _selectedPageIndex = _mergedPageIndex;
      _showBubbleGuide = true;
    });
  }

  /// First-run bubble guide: once, only for a user with no records,
  /// and never on top of the legacy light guide (either flag seen
  /// counts as guided). Any read failure simply skips it.
  Future<void> _maybeShowBubbleGuide() async {
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 3),
      );
      final bubbleSeen = prefs.getBool(bubbleGuideSeenKey) ?? false;
      final legacySeen = prefs.getBool(legacyLightOnboardingSeenKey) ?? false;
      if (bubbleSeen || legacySeen) return;
      final intakes = await locator<IntakeRepository>().getAllIntakesDBO();
      if (!mounted) return;
      if (shouldShowBubbleGuide(
        bubbleSeen: bubbleSeen,
        legacySeen: legacySeen,
        hasRecords: intakes.isNotEmpty,
      )) {
        setState(() => _showBubbleGuide = true);
      } else {
        // Has records already: not a first-run user, never nag later.
        await markBubbleGuideSeen();
      }
    } catch (_) {
      // Guide is optional; launch must not depend on it.
    }
  }

  void _finishBubbleGuide() {
    setState(() => _showBubbleGuide = false);
    markBubbleGuideSeen();
  }

  @override
  void dispose() {
    BubbleGuideReplay.requests.removeListener(_onBubbleGuideReplay);
    MainTabRequest.request.removeListener(_onTabRequest);
    DemoDataSignal.cleared.removeListener(_onDemoCleared);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // The activity is singleTop, so Health Connect reaching a process that is
    // already running never rebuilds this screen — a resume is the only signal
    // that an intent arrived.
    if (state == AppLifecycleState.resumed) {
      _maybeOpenHealthRationale();
      unawaited(_importHealthWorkouts());
    }
  }

  // Checked once per screen instance rather than kept live — leaving demo mode
  // always replaces this whole screen with the onboarding route (see
  // DemoModeBanner), so there is no in-place transition to react to.
  //
  // The policy-change notice #887 specified is deliberately **not** shown for
  // revision 1. #887's reasoning stands on the record and was not refuted —
  // the corrections name recipients that were always receiving data, so users
  // were under-informed for the whole time rather than recently — but the call
  // was made not to spend a first-launch dialog on it. The mechanism itself is
  // kept, not deleted: `URLConst.policyRevision`, the seeding in
  // `OnboardingBloc.saveOnboardingData` and `PolicyChangeDialog` are all still
  // live and tested, so a future revision that does warrant telling people can
  // restore this by calling the dialog again. What is gone is one call, not
  // the ability to notify.
  Future<void> _loadConfigDrivenUi() async {
    final config = await locator<GetConfigUsecase>().getConfig();
    if (!mounted) return;
    setState(() => _isDemoData = config.isDemoData);
    await _maybeOpenHealthRationale();
  }

  /// Opens the health-sync screen when Health Connect asked the app to explain
  /// what it wants health data for (#927).
  ///
  /// Health Connect starts the app rather than rendering anything itself, so
  /// without this the user is dropped on the diary having asked a question
  /// nothing answered. The screen names the data, says what it is used for,
  /// and links the privacy policy.
  Future<void> _maybeOpenHealthRationale() async {
    if (_checkingHealthRationale) return;
    _checkingHealthRationale = true;
    final bool requested;
    try {
      requested = await HealthRationaleService.consumePendingRequest();
    } finally {
      _checkingHealthRationale = false;
    }
    if (!requested || !mounted) return;
    await Navigator.of(context).pushNamed(NavigationOptions.healthSyncRoute);
  }

  /// Picks up workouts that landed in the platform health store while
  /// the app was away — at launch and on every resume. Debounced,
  /// serialized and opt-in inside the use case, so this costs nothing
  /// on an ordinary resume; the diary only reloads when something
  /// actually came in. (Moved verbatim from the old HomePage when
  /// home and diary merged; failures are swallowed by
  /// [ImportWorkoutsUsecase.importIfDue].)
  Future<void> _importHealthWorkouts() async {
    final imported = await locator<ImportWorkoutsUsecase>().importIfDue();
    if (imported == 0 || !mounted) return;
    locator<DiaryBloc>().add(const LoadDiaryYearEvent());
    locator<CalendarDayBloc>().add(const RefreshCalendarDayEvent());
  }

  /// GY final rename (BUILD-12): the bottom-bar item is
  /// 「守线」/Limits (繁體 守線 / Spanish Límites); the 1-7
  /// structure words stay inside the page. See [budgetTabLabel].
  String get _budgetLabel => budgetTabLabel(Localizations.localeOf(context));

  @override
  void didChangeDependencies() {
    _bodyPages = [
      const BudgetLevelsPage(),
      const DiaryPage(),
      const TrendsPage(),
      const ProfilePage(),
    ];
    _appbarPages = [
      MainAppbar(title: _budgetLabel, iconData: Icons.layers_rounded),
      // Merged page keeps the Home app bar (logo + app title): it is
      // the landing page now, and the day's date heads its content.
      const HomeAppbar(),
      MainAppbar(title: S.of(context).trendsLabel, iconData: Icons.insights),
      MainAppbar(title: S.of(context).youLabel, iconData: Icons.account_circle),
    ];
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        Scaffold(
          appBar: _appbarPages[_selectedPageIndex],
          body: Column(
            children: [
              if (_isDemoData) const DemoModeBanner(),
              Expanded(
                child: IndexedStack(
                  index: _selectedPageIndex,
                  children: _bodyPages,
                ),
              ),
            ],
          ),
          floatingActionButton: Semantics(
            identifier: 'fab-add-item',
            child: FloatingActionButton(
              key: BubbleGuideAnchors.addFab,
              onPressed: () => _onFabPressed(context),
              tooltip: S.of(context).addLabel,
              // Add button is NutriTier Sky (build12 profile table),
              // fixed colours, not the user accent.
              backgroundColor: ProfileColors.addBackground(isDark),
              foregroundColor: ProfileColors.addSymbol(isDark),
              child: const Icon(Icons.add, size: 30),
            ),
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          bottomNavigationBar: BottomAppBar(
            color: ProfileColors.card(isDark),
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            height: 78,
            padding: EdgeInsets.zero,
            shape: const CircularNotchedRectangle(),
            notchMargin: 8,
            child: Row(
              children: [
                _NavItem(
                  anchorKey: BubbleGuideAnchors.levelsNav,
                  id: 'nav-levels',
                  icon: Icons.layers_outlined,
                  selectedIcon: Icons.layers_rounded,
                  label: _budgetLabel,
                  index: _levelsPageIndex,
                  selectedIndex: _selectedPageIndex,
                  onTap: _setPage,
                ),
                _NavItem(
                  // Bubble-guide anchor follows the merged page.
                  anchorKey: BubbleGuideAnchors.diaryNav,
                  id: 'nav-diary',
                  icon: Icons.book_outlined,
                  selectedIcon: Icons.book_rounded,
                  label: S.of(context).diaryLabel,
                  index: _mergedPageIndex,
                  selectedIndex: _selectedPageIndex,
                  onTap: _setPage,
                ),
                const SizedBox(width: 64), // notch gap for the centre Add FAB
                _NavItem(
                  id: 'nav-trends',
                  icon: Icons.insights_outlined,
                  selectedIcon: Icons.insights_rounded,
                  label: S.of(context).trendsLabel,
                  index: _trendsPageIndex,
                  selectedIndex: _selectedPageIndex,
                  onTap: _setPage,
                ),
                _NavItem(
                  id: 'nav-you',
                  icon: Icons.account_circle_outlined,
                  selectedIcon: Icons.account_circle_rounded,
                  label: S.of(context).youLabel,
                  index: _youPageIndex,
                  selectedIndex: _selectedPageIndex,
                  onTap: _setPage,
                ),
              ],
            ),
          ),
        ),
        if (_showBubbleGuide)
          Positioned.fill(
            child: BubbleGuideOverlay(onDone: _finishBubbleGuide),
          ),
      ],
    );
  }

  void _setPage(int selectedIndex) {
    // Tapping the page already shown is a no-op: no rebuild, no tick.
    if (selectedIndex == _selectedPageIndex) return;
    // Undo bars belong to the page that raised them; switching tabs
    // dismisses them instead of letting them cover the next page
    // (BUILD 20261226-11).
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    // Trends refresh (BUILD-14 P1-B): records added/edited/
    // deleted on other tabs must show when Trends opens, not
    // the stale first load. Refresh keeps the chosen range and
    // no-ops before the first load.
    if (selectedIndex == _trendsPageIndex) {
      try {
        locator<TrendsBloc>().add(const RefreshTrendsEvent());
      } catch (_) {
        // Partial/test locator: the page loads fresh itself.
      }
    }
    // Light selection tick on tab change (throttled, so a fast
    // double-tap across tabs cannot buzz; no-op on web).
    ThrottledHaptics.tryFire();
    setState(() {
      _selectedPageIndex = selectedIndex;
    });
  }

  Future<void> _onFabPressed(BuildContext context) async {
    final config = await locator<GetConfigUsecase>().getConfig();
    if (!context.mounted) return;
    // Follow the diary's selected day (BUILD-14): the FAB used to
    // hardcode DateTime.now(), so adding from a past diary day
    // silently logged to today. Same fallback as the budget
    // page — bloc's last-loaded day, else logical today — at
    // noon so a day-start offset cannot file it a day early.
    final addDay = resolveAddTargetMoment(
      diarySelectedDay: locator<CalendarDayBloc>().currentDay,
      today: DayBoundaryCalc.currentLogicalDayLabel(
        config.dayStartOffsetHours,
        config.dayStartOffsetMinutes,
      ),
    );
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      // A tall sheet (large font) stops below the status bar.
      useSafeArea: true,
      builder: (BuildContext context) {
        return AddItemBottomSheet(
          day: addDay,
          showActivityTracking: config.showActivityTracking,
          usesImperialUnits: config.usesImperialFoodUnits,
          suggestedType: MealTypeSuggester.suggestFromTime(
            DateTime.now(),
            mealSharesPct: config.mealKcalSharesPct,
          ),
        );
      },
    );
  }
}

class _NavItem extends StatelessWidget {
  final Key? anchorKey;
  final String id;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final int index;
  final int selectedIndex;
  final void Function(int) onTap;

  const _NavItem({
    this.anchorKey,
    required this.id,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.index,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final selected = index == selectedIndex;
    // Bottom bar slate (build12): selected slate, unselected the
    // subtitle colour — fixed, not the user accent.
    final dark = Theme.of(context).brightness == Brightness.dark;
    final color = selected
        ? ProfileColors.navSelected(dark)
        : ProfileColors.subtitle(dark);
    return Expanded(
      key: anchorKey,
      child: Semantics(
        identifier: id,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => onTap(index),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(selected ? selectedIcon : icon, color: color, size: 26),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
