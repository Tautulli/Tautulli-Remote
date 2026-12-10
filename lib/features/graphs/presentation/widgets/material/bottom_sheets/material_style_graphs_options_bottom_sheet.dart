import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/types/play_metric_type.dart';
import '../../../../../../core/widgets/material/material_style_bottom_sheet_scaffold.dart';
import '../../../../../../core/widgets/material/material_style_bottom_sheet_section_label.dart';
import '../../../../../../core/widgets/material/material_style_user_filter_tile.dart';
import '../../../../../../core/widgets/material/material_style_user_picker.dart';
import '../../../../../../translations/locale_keys.g.dart';

/// The Graphs user filter and Y axis in one sheet. Pops the new user ID and Y axis, or null on Cancel.
class MaterialStyleGraphsOptionsBottomSheet extends StatefulWidget {
  final int userId;
  final PlayMetricType yAxis;

  const MaterialStyleGraphsOptionsBottomSheet({
    super.key,
    required this.userId,
    required this.yAxis,
  });

  @override
  State<MaterialStyleGraphsOptionsBottomSheet> createState() => _MaterialStyleGraphsOptionsBottomSheetState();
}

class _MaterialStyleGraphsOptionsBottomSheetState extends State<MaterialStyleGraphsOptionsBottomSheet> {
  late int _userId = widget.userId;
  late PlayMetricType _yAxis = widget.yAxis;
  bool _pickingUser = false;

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    if (_pickingUser) {
      return MaterialStyleBottomSheetScaffold(
        title: LocaleKeys.select_user_title.tr(),
        leading: Transform.translate(
          offset: const Offset(-7, 0),
          child: BackButton(
            style: IconButton.styleFrom(iconSize: 18),
            onPressed: () => setState(() => _pickingUser = false),
          ),
        ),
        child: MaterialStyleUserPicker(
          selectedUserId: _userId,
          onSelected: (userId) => setState(() {
            _userId = userId;
            _pickingUser = false;
          }),
        ),
      );
    }

    return MaterialStyleBottomSheetScaffold(
      title: LocaleKeys.graphs_options_title.tr(),
      leading: TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text(LocaleKeys.cancel_title).tr(),
      ),
      trailing: TextButton(
        onPressed: () => Navigator.of(context).pop((userId: _userId, yAxis: _yAxis)),
        child: const Text(LocaleKeys.save_title).tr(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          MaterialStyleBottomSheetSectionLabel(LocaleKeys.user_title.tr()),
          MaterialStyleUserFilterTile(
            userId: _userId,
            onOpen: () => setState(() => _pickingUser = true),
          ),
          const SizedBox(height: 16),
          MaterialStyleBottomSheetSectionLabel(LocaleKeys.y_axis_title.tr()),
          SegmentedButton<PlayMetricType>(
            segments: [
              ButtonSegment(
                value: PlayMetricType.plays,
                label: const Text(LocaleKeys.play_count_title).tr(),
              ),
              ButtonSegment(
                value: PlayMetricType.time,
                label: const Text(LocaleKeys.play_time_title).tr(),
              ),
            ],
            selected: {_yAxis},
            onSelectionChanged: (selection) => setState(() => _yAxis = selection.first),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
