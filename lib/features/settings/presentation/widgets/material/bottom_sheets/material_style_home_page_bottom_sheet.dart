import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/widgets/material/material_style_bottom_sheet_scaffold.dart';
import '../../../../../../core/widgets/material/material_style_radio_list_tile.dart';
import '../../../../../../translations/locale_keys.g.dart';
import '../../../bloc/settings_bloc.dart';

class MaterialStyleHomePageBottomSheet extends StatelessWidget {
  final String initialValue;

  const MaterialStyleHomePageBottomSheet({
    super.key,
    required this.initialValue,
  });

  @override
  Widget build(BuildContext context) {
    void valueChanged(String value) {
      context.read<SettingsBloc>().add(SettingsUpdateHomePage(value));
      Navigator.of(context).pop();
    }

    return MaterialStyleBottomSheetScaffold(
      title: LocaleKeys.home_page_title.tr(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: RadioGroup<String>(
          groupValue: initialValue,
          onChanged: (value) => valueChanged(value!),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MaterialStyleRadioListTile(
                value: 'activity',
                title: Text(LocaleKeys.activity_title.tr()),
              ),
              MaterialStyleRadioListTile(
                value: 'history',
                title: Text(LocaleKeys.history_title.tr()),
              ),
              MaterialStyleRadioListTile(
                value: 'recent',
                title: Text(LocaleKeys.recently_added_title.tr()),
              ),
              MaterialStyleRadioListTile(
                value: 'libraries',
                title: Text(LocaleKeys.libraries_title.tr()),
              ),
              MaterialStyleRadioListTile(
                value: 'users',
                title: Text(LocaleKeys.users_title.tr()),
              ),
              MaterialStyleRadioListTile(
                value: 'statistics',
                title: Text(LocaleKeys.statistics_title.tr()),
              ),
              MaterialStyleRadioListTile(
                value: 'graphs',
                title: Text(LocaleKeys.graphs_title.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
