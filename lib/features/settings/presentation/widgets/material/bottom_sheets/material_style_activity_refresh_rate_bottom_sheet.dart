import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/widgets/material/material_style_bottom_sheet_scaffold.dart';
import '../../../../../../core/widgets/material/material_style_radio_list_tile.dart';
import '../../../../../../translations/locale_keys.g.dart';
import '../../../bloc/settings_bloc.dart';

class MaterialStyleActivityRefreshRateBottomSheet extends StatelessWidget {
  final int initialValue;

  const MaterialStyleActivityRefreshRateBottomSheet({
    super.key,
    required this.initialValue,
  });

  @override
  Widget build(BuildContext context) {
    void valueChanged(int value) {
      context.read<SettingsBloc>().add(SettingsUpdateRefreshRate(value));
      Navigator.of(context).pop();
    }

    return MaterialStyleBottomSheetScaffold(
      title: LocaleKeys.activity_refresh_rate_title.tr(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: RadioGroup<int>(
          groupValue: initialValue,
          onChanged: (value) => valueChanged(value!),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MaterialStyleRadioListTile(
                value: 5,
                title: Text('5 ${LocaleKeys.sec.tr()} - ${LocaleKeys.faster_title.tr()}'),
              ),
              MaterialStyleRadioListTile(
                value: 7,
                title: Text('7 ${LocaleKeys.sec.tr()} - ${LocaleKeys.fast_title.tr()}'),
              ),
              MaterialStyleRadioListTile(
                value: 10,
                title: Text('10 ${LocaleKeys.sec.tr()} - ${LocaleKeys.normal_title.tr()}'),
              ),
              MaterialStyleRadioListTile(
                value: 15,
                title: Text('15 ${LocaleKeys.sec.tr()} - ${LocaleKeys.slow_title.tr()}'),
              ),
              MaterialStyleRadioListTile(
                value: 20,
                title: Text('20 ${LocaleKeys.sec.tr()} - ${LocaleKeys.slower_title.tr()}'),
              ),
              MaterialStyleRadioListTile(
                value: 0,
                title: Text(LocaleKeys.disabled_title.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
