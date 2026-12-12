import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../../../core/helpers/history_filter_helper.dart';
import '../../../../../../core/helpers/theme_helper.dart';
import '../../../../../../core/widgets/cupertino/buttons/cupertino_style_bottom_sheet_cancel_button.dart';
import '../../../../../../core/widgets/cupertino/buttons/cupertino_style_bottom_sheet_save_button.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_list_section.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_modal_popup_scaffold.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_notched_cupertino_list_tile.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_user_filter_tile.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_user_picker.dart';
import '../../../../../../translations/locale_keys.g.dart';

/// Every History filter in one sheet. Pops the new user ID and filter map, or null on Cancel.
class CupertinoStyleHistoryFilterBottomSheet extends StatefulWidget {
  final int userId;
  final Map<String, bool> filterMap;

  const CupertinoStyleHistoryFilterBottomSheet({
    super.key,
    required this.userId,
    required this.filterMap,
  });

  @override
  State<CupertinoStyleHistoryFilterBottomSheet> createState() => _CupertinoStyleHistoryFilterBottomSheetState();
}

class _CupertinoStyleHistoryFilterBottomSheetState extends State<CupertinoStyleHistoryFilterBottomSheet> {
  late int _userId = widget.userId;
  late final Map<String, bool> _filterMap = Map<String, bool>.from(widget.filterMap);
  bool _pickingUser = false;

  void _toggle(String key) {
    setState(() {
      _filterMap[key] = !(_filterMap[key] ?? true);
    });
  }

  @override
  Widget build(BuildContext context) {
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
      middleText: LocaleKeys.filter_history_title.tr(),
      leading: const CupertinoStyleBottomSheetCancelButton(),
      trailing: CupertinoStyleBottomSheetSaveButton(
        onPressed: () =>
            Navigator.of(context).pop((userId: _userId, filterMap: HistoryFilterHelper.normalize(_filterMap))),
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
            headerText: LocaleKeys.media_type_title.tr(),
            hasLeading: false,
            prominentHeader: false,
            children: [
              _tile('movie', LocaleKeys.movies_title.tr()),
              _tile('episode', LocaleKeys.tv_shows_title.tr()),
              _tile('track', LocaleKeys.music_title.tr()),
              _tile('live', LocaleKeys.live_tv_title.tr()),
            ],
          ),
          CupertinoStyleListSection(
            headerText: LocaleKeys.stream_type_title.tr(),
            hasLeading: false,
            prominentHeader: false,
            children: [
              _tile('directPlay', LocaleKeys.direct_play_title.tr()),
              _tile('directStream', LocaleKeys.direct_stream_title.tr()),
              _tile('transcode', LocaleKeys.transcode_title.tr()),
            ],
          ),
          CupertinoStyleListSection(
            hasLeading: false,
            children: [
              CupertinoStyleNotchedCupertinoListTile(
                isDestructive: true,
                titleText: LocaleKeys.clear_filters_title.tr(),
                onTap: () => Navigator.of(context).pop(
                  (
                    userId: -1,
                    filterMap: {
                      'movie': true,
                      'episode': true,
                      'track': true,
                      'live': true,
                      'directPlay': true,
                      'directStream': true,
                      'transcode': true,
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tile(String key, String title) {
    return CupertinoStyleNotchedCupertinoListTile(
      onTap: () => _toggle(key),
      titleText: title,
      trailing: _filterMap[key] ?? true ? const Icon(CupertinoIcons.checkmark_alt) : null,
    );
  }
}
