import 'package:flutter/material.dart';
import 'package:opennutritracker/core/presentation/widgets/dynamic_ont_logo.dart';
import 'package:opennutritracker/core/presentation/widgets/main_appbar.dart';
import 'package:opennutritracker/generated/l10n.dart';

class HomeAppbar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppbar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Row(
        children: [
          const SizedBox(width: 40, child: DynamicOntLogo()),
          // GY 2026-12-25 (Cronometer-style top bar): wider gap
          // between logo and wordmark, brand name only, ~21sp
          // semibold, gear straight to Settings at top-right.
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              S.of(context).appTitle,
              style: appbarTitleStyle(context),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      actions: const [AppbarSettingsAction()],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
