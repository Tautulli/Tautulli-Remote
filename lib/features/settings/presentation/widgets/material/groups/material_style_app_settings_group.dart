import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/widgets/material/material_style_list_tile.dart';
import '../../../../../../core/widgets/material/material_style_list_tile_chevron.dart';
import '../../../../../../core/widgets/material/material_style_list_tile_group.dart';
import '../../../../../../translations/locale_keys.g.dart';
import '../../../bloc/settings_bloc.dart';
import '../../../pages/material/material_style_accessibility_page.dart';
import '../../../pages/material/material_style_advanced_page.dart';
import '../../../pages/material/material_style_appearance_page.dart';
import '../bottom_sheets/material_style_activity_refresh_rate_bottom_sheet.dart';
import '../bottom_sheets/material_style_server_timeout_bottom_sheet.dart';
import '../../../../../../core/widgets/material/material_style_fold_aware.dart';

class MaterialStyleAppSettingsGroup extends StatelessWidget {
  const MaterialStyleAppSettingsGroup({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialStyleListTileGroup(
      heading: LocaleKeys.settings_and_operations_title.tr(),
      listTiles: [
        BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            state as SettingsSuccess;
            final serverTimeout = state.appSettings.serverTimeout;

            return MaterialStyleListTile(
              leading: FaIcon(
                FontAwesomeIcons.stopwatch,
                size: 28,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              title: LocaleKeys.server_timeout_title.tr(),
              subtitle: _serverTimeoutDisplay(serverTimeout),
              onTap: () async => await showMaterialStyleBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                builder: (_) => MaterialStyleServerTimeoutBottomSheet(
                  initialValue: serverTimeout,
                ),
              ),
            );
          },
        ),
        BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            state as SettingsSuccess;
            final refreshRate = state.appSettings.refreshRate;

            return MaterialStyleListTile(
              leading: FaIcon(
                FontAwesomeIcons.solidClock,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              title: LocaleKeys.activity_refresh_rate_title.tr(),
              subtitle: _activityRefreshRateDisplay(refreshRate),
              onTap: () async => await showMaterialStyleBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                builder: (_) => MaterialStyleActivityRefreshRateBottomSheet(
                  initialValue: refreshRate,
                ),
              ),
            );
          },
        ),
        MaterialStyleListTile(
          leading: FaIcon(
            FontAwesomeIcons.wrench,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          title: LocaleKeys.advanced_title.tr(),
          trailing: const MaterialStyleListTileChevron(),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const MaterialStyleAdvancedPage(),
            ),
          ),
        ),
        MaterialStyleListTile(
          leading: FaIcon(
            FontAwesomeIcons.brush,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          title: LocaleKeys.appearance_title.tr(),
          trailing: const MaterialStyleListTileChevron(),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const MaterialStyleAppearancePage(),
            ),
          ),
        ),
        MaterialStyleListTile(
          leading: FaIcon(
            FontAwesomeIcons.universalAccess,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          title: LocaleKeys.accessibility_title.tr(),
          trailing: const MaterialStyleListTileChevron(),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const MaterialStyleAccessibilityPage(),
            ),
          ),
        ),
      ],
    );
  }

  String _serverTimeoutDisplay(int timeout) {
    switch (timeout) {
      case (3):
        return '3 ${LocaleKeys.sec.tr()}';
      case (5):
        return '5 ${LocaleKeys.sec.tr()}';
      case (8):
        return '8 ${LocaleKeys.sec.tr()}';
      case (30):
        return '30 ${LocaleKeys.sec.tr()}';
      default:
        return '15 ${LocaleKeys.sec.tr()} (${LocaleKeys.default_title.tr()})';
    }
  }

  String _activityRefreshRateDisplay(int refreshRate) {
    switch (refreshRate) {
      case (5):
        return '5 ${LocaleKeys.sec.tr()} - ${LocaleKeys.faster_title.tr()}';
      case (7):
        return '7 ${LocaleKeys.sec.tr()} - ${LocaleKeys.fast_title.tr()}';
      case (10):
        return '10 ${LocaleKeys.sec.tr()} - ${LocaleKeys.normal_title.tr()}';
      case (15):
        return '15 ${LocaleKeys.sec.tr()} - ${LocaleKeys.slow_title.tr()}';
      case (20):
        return '20 ${LocaleKeys.sec.tr()} - ${LocaleKeys.slower_title.tr()}';
      default:
        return LocaleKeys.disabled_title.tr();
    }
  }
}
