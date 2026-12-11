import 'package:easy_localization/easy_localization.dart';
import 'package:f_logs/model/flog/log_level.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/widgets/material/material_style_bottom_sheet_scaffold.dart';
import '../../../../../../core/widgets/material/material_style_radio_list_tile.dart';
import '../../../../../../translations/locale_keys.g.dart';
import '../../../bloc/logging_bloc.dart';

class MaterialStyleLoggingFilterBottomSheet extends StatelessWidget {
  final LogLevel initialValue;

  const MaterialStyleLoggingFilterBottomSheet({
    super.key,
    required this.initialValue,
  });

  @override
  Widget build(BuildContext context) {
    void logLevelChanged(LogLevel value) {
      context.read<LoggingBloc>().add(LoggingSetLevel(value));
      Navigator.of(context).pop();
    }

    return MaterialStyleBottomSheetScaffold(
      title: LocaleKeys.filter_logs_title.tr(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: RadioGroup<LogLevel>(
          groupValue: initialValue,
          onChanged: (value) => logLevelChanged(value!),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MaterialStyleRadioListTile(
                value: LogLevel.ALL,
                title: Text(LocaleKeys.all_title.tr()),
              ),
              MaterialStyleRadioListTile(
                value: LogLevel.DEBUG,
                title: Text(LocaleKeys.debug_title.tr()),
              ),
              MaterialStyleRadioListTile(
                value: LogLevel.INFO,
                title: Text(LocaleKeys.info_title.tr()),
              ),
              MaterialStyleRadioListTile(
                value: LogLevel.WARNING,
                title: Text(LocaleKeys.warning_title.tr()),
              ),
              MaterialStyleRadioListTile(
                value: LogLevel.ERROR,
                title: Text(LocaleKeys.error_title.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
