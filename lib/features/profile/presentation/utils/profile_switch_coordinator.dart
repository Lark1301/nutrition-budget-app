import 'package:flutter/material.dart';
import 'package:opennutritracker/core/data/repository/user_repository.dart';
import 'package:opennutritracker/core/domain/entity/profile_entity.dart';
import 'package:opennutritracker/core/domain/usecase/get_profiles_usecase.dart';
import 'package:opennutritracker/core/domain/usecase/switch_profile_usecase.dart';
import 'package:opennutritracker/core/utils/locator.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/core/utils/widget/calorie_widget_writer.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/calendar_day_bloc.dart';
import 'package:opennutritracker/features/diary/presentation/bloc/diary_bloc.dart';
import 'package:opennutritracker/features/home/presentation/bloc/home_bloc.dart';
import 'package:opennutritracker/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:opennutritracker/features/recipes/presentation/bloc/recipes_bloc.dart';
import 'package:opennutritracker/features/settings/presentation/bloc/custom_meals_bloc.dart';
import 'package:opennutritracker/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:opennutritracker/features/trends/presentation/bloc/trends_bloc.dart';

/// Owns the ordering of a profile switch so it lives in exactly one place:
/// swap the open box-set first, then refresh the cached tab BLoCs, then
/// route. The screen-persistent tab BLoCs are GetIt singletons that hold
/// the outgoing profile's data, so each must be told to re-read once the
/// new boxes are open.
///
/// Switching to a profile that hasn't finished onboarding (a freshly
/// created one) routes to onboarding instead and skips the reload — those
/// BLoCs would throw reading a user that doesn't exist yet. Onboarding
/// completion calls [reloadTabBlocs] itself before landing on main.
class ProfileSwitchCoordinator {
  final SwitchProfileUsecase _switchProfileUsecase;
  final UserRepository _userRepository;
  final CalorieWidgetStore _calorieWidgetStore;

  ProfileSwitchCoordinator(
    this._switchProfileUsecase,
    this._userRepository, {
    CalorieWidgetStore? calorieWidgetStore,
  }) : _calorieWidgetStore = calorieWidgetStore ?? HomeWidgetCalorieStore();

  static bool _switchInProgress = false;

  Future<void> switchTo(BuildContext context, ProfileEntity profile) async {
    // fix26.53 R036: a second switch racing the first could route
    // from stale hasUserData/context and strand the user.
    if (_switchInProgress) return;
    _switchInProgress = true;
    try {
      await _switchTo(context, profile);
    } finally {
      _switchInProgress = false;
    }
  }

  Future<void> _switchTo(BuildContext context, ProfileEntity profile) async {
    // Remember where we came from. If we end up routing into onboarding
    // (the target has no user data yet — e.g. a just-added profile), this
    // is the profile to fall back to if the user backs out before
    // finishing, so they're never stranded on an empty profile.
    final previousProfileId = locator<GetProfilesUsecase>().activeProfileId;

    await _switchProfileUsecase.switchProfile(profile);
    final hasUserData = await _userRepository.hasUserData();
    // The widget still shows the outgoing profile. For an empty profile
    // nothing republishes it, and for an onboarded one only the Home
    // reload below does, which an unmounted context skips. Done before the
    // mounted check: it is about the new active profile, not this screen.
    // A Home load already reading the outgoing profile is dropped by the
    // store's generation check.
    await _clearCalorieWidget();
    if (!context.mounted) {
      // Data already switched: still drop the outgoing profile's
      // tab state / picked day even though routing is impossible.
      if (hasUserData) {
        reloadTabBlocs();
      } else {
        if (locator.isRegistered<CalendarDayBloc>()) {
          locator<CalendarDayBloc>().add(const ResetCalendarDayEvent());
        }
      }
      return;
    }

    if (hasUserData) {
      reloadTabBlocs();
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(NavigationOptions.mainRoute, (route) => false);
    } else {
      if (locator.isRegistered<CalendarDayBloc>()) {
        locator<CalendarDayBloc>().add(const ResetCalendarDayEvent());
      }
      Navigator.of(context).pushNamedAndRemoveUntil(
        NavigationOptions.onboardingRoute,
        (route) => false,
        arguments: previousProfileId == profile.id ? null : previousProfileId,
      );
    }
  }

  Future<void> _clearCalorieWidget() async {
    try {
      await _calorieWidgetStore.clear();
    } catch (_) {
      // A widget plugin failing must not keep the user off the new profile.
    }
  }

  /// Re-reads every screen-persistent tab BLoC against the now-active
  /// profile's boxes. Safe to call only once the active profile has user
  /// data (post-onboarding).
  static void reloadTabBlocs() {
    if (!locator.isRegistered<HomeBloc>()) return;
    locator<HomeBloc>().add(const LoadItemsEvent());
    locator<DiaryBloc>().add(const LoadDiaryYearEvent());
    // fix20 R036: reset, not refresh. Refresh reloaded the outgoing
    // profile's picked day against the new profile's boxes, so the
    // recreated diary showed today while CalendarDayBloc.currentDay
    // (the FAB / budget / recipe add target) still named the old
    // day. Resetting unifies all three on today: the diary reloads
    // its selected day from Initial, and add entries fall back to
    // the logical today until it does. This is the single choke
    // point for profile switch, onboarding completion/cancel and
    // demo seeding, so no path can carry a day across profiles.
    if (locator.isRegistered<CalendarDayBloc>()) {
      locator<CalendarDayBloc>().add(const ResetCalendarDayEvent());
    }
    locator<ProfileBloc>().add(LoadProfileEvent());
    locator<RecipesBloc>().add(LoadRecipesEvent());
    locator<CustomMealsBloc>().add(LoadCustomMealsEvent());
    locator<SettingsBloc>().add(LoadSettingsEvent());
    if (locator.isRegistered<TrendsBloc>()) {
      locator<TrendsBloc>().add(const RefreshTrendsEvent());
    }
  }
}
