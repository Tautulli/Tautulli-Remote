import 'package:easy_localization/easy_localization.dart';
import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_theme/system_theme.dart';

import '../../../../../../core/device_info/device_info.dart';
import '../../../../../../core/types/theme_type.dart';
import '../../../../../../core/widgets/material/material_style_list_tile.dart';
import '../../../../../../core/widgets/material/material_style_list_tile_group.dart';
import '../../../../../../dependency_injection.dart' as di;
import '../../../../../../translations/locale_keys.g.dart';
import '../../../bloc/settings_bloc.dart';
import '../list_tiles/material_style_toggle_settings_list_tile.dart';

class MaterialStyleDynamicColorGroup extends StatelessWidget {
  const MaterialStyleDynamicColorGroup({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    late Color pickerColor;

    return MaterialStyleListTileGroup(
      heading: LocaleKeys.dynamic_color_title.tr(),
      listTiles: [
        if (di.sl<DeviceInfo>().platform != 'ios')
          BlocBuilder<SettingsBloc, SettingsState>(
            builder: (context, state) {
              state as SettingsSuccess;

              final bool themeNotDynamic = state.appSettings.theme != ThemeType.dynamic;
              final bool supportsAccentColor = defaultTargetPlatform.supportsAccentColor;

              return MaterialStyleToggleSettingsListTile(
                leading: FaIcon(
                  FontAwesomeIcons.wandMagicSparkles,
                  color: (themeNotDynamic || !supportsAccentColor)
                      ? Theme.of(context).disabledColor
                      : Theme.of(context).colorScheme.onSurface,
                ),
                title: LocaleKeys.system_color_title.tr(),
                value: state.appSettings.themeUseSystemColor,
                onChanged: (themeNotDynamic || !supportsAccentColor)
                    ? null
                    : (value) {
                        if (value != null) {
                          context.read<SettingsBloc>().add(
                            SettingsUpdateThemeUseSystemColor(value),
                          );
                        }
                      },
              );
            },
          ),
        BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            state as SettingsSuccess;

            final bool themeNotDynamic = state.appSettings.theme != ThemeType.dynamic;
            final bool useSystemColor = state.appSettings.themeUseSystemColor;
            pickerColor = state.appSettings.themeCustomColor;

            return MaterialStyleListTile(
              leading: FaIcon(
                FontAwesomeIcons.droplet,
                color: themeNotDynamic || useSystemColor
                    ? Theme.of(context).disabledColor
                    : Theme.of(context).colorScheme.onSurface,
              ),
              title: LocaleKeys.custom_color_title.tr(),
              inactive: themeNotDynamic || useSystemColor,
              trailing: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: 40,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FaIcon(
                      FontAwesomeIcons.solidCircle,
                      color: themeNotDynamic || useSystemColor
                          ? state.appSettings.themeCustomColor.withValues(alpha: 0.7)
                          : state.appSettings.themeCustomColor,
                      size: 20,
                    ),
                  ],
                ),
              ),
              onTap: themeNotDynamic || useSystemColor
                  ? null
                  : () async => await showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        contentPadding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                        content: SingleChildScrollView(
                          child: ColorPicker(
                            color: state.appSettings.themeCustomColor,
                            pickersEnabled: const {
                              ColorPickerType.primary: false,
                              ColorPickerType.accent: false,
                              ColorPickerType.wheel: true,
                            },
                            showColorCode: true,
                            colorCodeHasColor: true,
                            enableShadesSelection: false,
                            columnSpacing: 14,
                            padding: EdgeInsets.zero,
                            copyPasteBehavior: const ColorPickerCopyPasteBehavior(
                              copyFormat: ColorPickerCopyFormat.hexRRGGBB,
                            ),
                            onColorChanged: (value) => pickerColor = value,
                          ),
                        ),
                        actions: [
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: Theme.of(context).colorScheme.onSurface,
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text(LocaleKeys.close_title).tr(),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: Theme.of(context).colorScheme.onSurface,
                            ),
                            onPressed: () {
                              context.read<SettingsBloc>().add(
                                SettingsUpdateThemeCustomColor(pickerColor),
                              );
                              Navigator.of(context).pop();
                            },
                            child: const Text(LocaleKeys.select_title).tr(),
                          ),
                        ],
                      ),
                    ),
            );
          },
        ),
      ],
    );
  }
}
