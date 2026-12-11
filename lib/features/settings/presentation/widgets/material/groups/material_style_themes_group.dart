import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../../core/types/theme_type.dart';
import '../../../../../../core/widgets/material/material_style_list_tile_group.dart';
import '../../../../../../core/widgets/material/material_style_radio_list_tile.dart';
import '../../../../../../translations/locale_keys.g.dart';
import '../../../bloc/settings_bloc.dart';

class MaterialStyleThemesGroup extends StatelessWidget {
  const MaterialStyleThemesGroup({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        state as SettingsSuccess;

        return RadioGroup<ThemeType>(
          groupValue: state.appSettings.theme,
          onChanged: (value) => context.read<SettingsBloc>().add(SettingsUpdateTheme(value!)),
          child: MaterialStyleListTileGroup(
            heading: LocaleKeys.themes_title.tr(),
            listTiles: [
              MaterialStyleRadioListTile(
                value: ThemeType.tautulli,
                leading: SvgPicture.asset(
                  'assets/logos/logo_flat.svg',
                  colorFilter: ColorFilter.mode(
                    Theme.of(context).colorScheme.onSurface,
                    BlendMode.srcIn,
                  ),
                  height: 35,
                ),
                title: const Text('Tautulli'),
                subtitle: Text(LocaleKeys.tautulli_theme_subtitle.tr()),
              ),
              MaterialStyleRadioListTile(
                value: ThemeType.dynamic,
                leading: FaIcon(
                  FontAwesomeIcons.swatchbook,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                title: Text(LocaleKeys.dynamic_title.tr()),
                subtitle: Text(LocaleKeys.dynamic_theme_subtitle.tr()),
              ),
            ],
          ),
        );
      },
    );
  }
}
