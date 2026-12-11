import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/widgets/material/material_style_bottom_sheet_scaffold.dart';
import '../../../../../../core/widgets/material/material_style_radio_list_tile.dart';
import '../../../../../../translations/locale_keys.g.dart';
import '../../../bloc/settings_bloc.dart';

class MaterialStyleServerTimeoutBottomSheet extends StatelessWidget {
  final int initialValue;

  const MaterialStyleServerTimeoutBottomSheet({
    super.key,
    required this.initialValue,
  });

  @override
  Widget build(BuildContext context) {
    void valueChanged(int value) {
      context.read<SettingsBloc>().add(SettingsUpdateServerTimeout(value));
      Navigator.of(context).pop();
    }

    return MaterialStyleBottomSheetScaffold(
      title: LocaleKeys.server_timeout_title.tr(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: RadioGroup<int>(
          groupValue: initialValue,
          onChanged: (value) => valueChanged(value!),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MaterialStyleRadioListTile(
                value: 3,
                title: Text('3 ${LocaleKeys.sec.tr()}'),
              ),
              MaterialStyleRadioListTile(
                value: 5,
                title: Text('5 ${LocaleKeys.sec.tr()}'),
              ),
              MaterialStyleRadioListTile(
                value: 8,
                title: Text('8 ${LocaleKeys.sec.tr()}'),
              ),
              MaterialStyleRadioListTile(
                value: 15,
                title: Text('15 ${LocaleKeys.sec.tr()} (${LocaleKeys.default_title.tr()})'),
              ),
              MaterialStyleRadioListTile(
                value: 30,
                title: Text('30 ${LocaleKeys.sec.tr()}'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
