import 'package:flutter/material.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';
import 'package:opennutritracker/generated/l10n.dart';

/// Top-bar title style shared by all four tabs (GY 2026-12-25,
/// Cronometer-style): ~21sp semibold. The home tab shows the brand
/// name at this size; diary/trends/you show their tab title.
TextStyle? appbarTitleStyle(BuildContext context) =>
    Theme.of(context).textTheme.titleLarge?.copyWith(
      fontSize: 21,
      fontWeight: FontWeight.w600,
      color: Theme.of(context).colorScheme.onSurface,
    );

/// Gear button at the top-right of every tab, straight to Settings
/// (GY 2026-12-25). No notification bell — nothing to announce yet.
class AppbarSettingsAction extends StatelessWidget {
  const AppbarSettingsAction({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: 'appbar-settings',
      container: true,
      child: IconButton(
        icon: const Icon(Icons.settings_rounded),
        tooltip: S.of(context).settingsLabel,
        onPressed: () =>
            Navigator.of(context).pushNamed(NavigationOptions.settingsRoute),
      ),
    );
  }
}

class MainAppbar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final IconData iconData;

  const MainAppbar({super.key, required this.title, required this.iconData});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: Icon(iconData),
      title: Text(
        title,
        style: appbarTitleStyle(context),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      actions: const [AppbarSettingsAction()],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
