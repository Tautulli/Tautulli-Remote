import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../../../core/types/play_metric_type.dart';
import '../../../../../../core/helpers/theme_helper.dart';
import '../../../../../../core/widgets/cupertino/buttons/cupertino_style_bottom_sheet_cancel_button.dart';
import '../../../../../../core/widgets/cupertino/buttons/cupertino_style_bottom_sheet_save_button.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_list_section.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_modal_popup_scaffold.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_user_filter_tile.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_user_picker.dart';
import '../../../../../../translations/locale_keys.g.dart';

/// The Graphs user filter and Y axis in one sheet. Pops the new user ID and Y axis, or null on Cancel.
class CupertinoStyleGraphsOptionsBottomSheet extends StatefulWidget {
  final int userId;
  final PlayMetricType yAxis;

  const CupertinoStyleGraphsOptionsBottomSheet({
    super.key,
    required this.userId,
    required this.yAxis,
  });

  @override
  State<CupertinoStyleGraphsOptionsBottomSheet> createState() => _CupertinoStyleGraphsOptionsBottomSheetState();
}

class _CupertinoStyleGraphsOptionsBottomSheetState extends State<CupertinoStyleGraphsOptionsBottomSheet> {
  late int _userId = widget.userId;
  late PlayMetricType _yAxis = widget.yAxis;
  bool _pickingUser = false;

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    if (_pickingUser) {
      return CupertinoStyleModalPopupScaffold(
        middleText: LocaleKeys.select_user_title.tr(),
        leading: CupertinoButton(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          onPressed: () => setState(() => _pickingUser = false),
          child: const Icon(
            CupertinoIcons.back,
            color: ThemeHelper.cupertinoNavigationBarItemColor,
          ),
        ),
        child: CupertinoStyleUserPicker(
          selectedUserId: _userId,
          onSelected: (userId) => setState(() {
            _userId = userId;
            _pickingUser = false;
          }),
        ),
      );
    }

    return CupertinoStyleModalPopupScaffold(
      middleText: LocaleKeys.graphs_options_title.tr(),
      leading: const CupertinoStyleBottomSheetCancelButton(),
      trailing: CupertinoStyleBottomSheetSaveButton(
        onPressed: () => Navigator.of(context).pop((userId: _userId, yAxis: _yAxis)),
      ),
      child: Column(
        children: [
          CupertinoStyleListSection(
            hasLeading: false,
            children: [
              CupertinoStyleUserFilterTile(
                userId: _userId,
                onOpen: () => setState(() => _pickingUser = true),
              ),
            ],
          ),
          CupertinoStyleListSection(
            headerText: LocaleKeys.y_axis_title.tr(),
            hasLeading: false,
            decoration: const BoxDecoration(),
            children: [
              SizedBox(
                width: double.infinity,
                child: CupertinoSlidingSegmentedControl<PlayMetricType>(
                  groupValue: _yAxis,
                  onValueChanged: (value) {
                    if (value != null) setState(() => _yAxis = value);
                  },
                  children: {
                    PlayMetricType.plays: const Text(LocaleKeys.play_count_title).tr(),
                    PlayMetricType.time: const Text(LocaleKeys.play_time_title).tr(),
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
