import 'package:easy_localization/easy_localization.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/types/play_metric_type.dart';
import '../../../../../../core/widgets/material/material_style_bottom_sheet_scaffold.dart';
import '../../../../../../core/widgets/material/material_style_radio_list_tile.dart';
import '../../../../../../translations/locale_keys.g.dart';

class MaterialStyleStatisticTypeBottomSheet extends StatelessWidget {
  final PlayMetricType initialValue;

  const MaterialStyleStatisticTypeBottomSheet({
    super.key,
    required this.initialValue,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialStyleBottomSheetScaffold(
      title: LocaleKeys.statistic_type_title.tr(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: RadioGroup<PlayMetricType>(
          groupValue: initialValue,
          onChanged: (value) => Navigator.of(context).pop(value),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MaterialStyleRadioListTile(
                value: PlayMetricType.plays,
                leading: FaIcon(FontAwesomeIcons.hashtag, size: 18, color: Theme.of(context).colorScheme.onSurface),
                title: Text(LocaleKeys.play_count_title.tr()),
              ),
              MaterialStyleRadioListTile(
                value: PlayMetricType.time,
                leading: FaIcon(FontAwesomeIcons.solidClock, size: 18, color: Theme.of(context).colorScheme.onSurface),
                title: Text(LocaleKeys.play_time_title.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
