import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../../../core/widgets/cupertino/buttons/cupertino_style_bottom_sheet_cancel_button.dart';
import '../../../../../../core/widgets/cupertino/buttons/cupertino_style_bottom_sheet_save_button.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_list_section.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_modal_popup_scaffold.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_notched_cupertino_list_tile.dart';
import '../../../../../../translations/locale_keys.g.dart';

class CupertinoStyleHistoryFilterBottomSheet extends StatefulWidget {
  final Map<String, bool> filterMap;

  const CupertinoStyleHistoryFilterBottomSheet({
    super.key,
    required this.filterMap,
  });

  @override
  State<CupertinoStyleHistoryFilterBottomSheet> createState() => _CupertinoStyleHistoryFilterBottomSheetState();
}

class _CupertinoStyleHistoryFilterBottomSheetState extends State<CupertinoStyleHistoryFilterBottomSheet> {
  late Map<String, bool> _unalteredFilterMap;
  late Map<String, bool> _filterMap;

  @override
  void initState() {
    super.initState();

    _unalteredFilterMap = Map.from(widget.filterMap);
    // A copy, so toggles left by Cancel or a dismissal never reach the caller's map.
    _filterMap = Map<String, bool>.from(widget.filterMap);
  }

  void changeValue({required String key}) {
    setState(() {
      if (_filterMap[key] == null) {
        _filterMap[key] = false;
      } else {
        _filterMap[key] = !_filterMap[key]!;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return CupertinoStyleModalPopupScaffold(
      middleText: LocaleKeys.filter_history_title.tr(),
      leading: const CupertinoStyleBottomSheetCancelButton(),
      trailing: CupertinoStyleBottomSheetSaveButton(
        onPressed: () {
          final bool filterMapUnchanged =
              (_unalteredFilterMap['movie'] == _filterMap['movie']) &&
              (_unalteredFilterMap['episode'] == _filterMap['episode']) &&
              (_unalteredFilterMap['track'] == _filterMap['track']) &&
              (_unalteredFilterMap['live'] == _filterMap['live']) &&
              (_unalteredFilterMap['directPlay'] == _filterMap['directPlay']) &&
              (_unalteredFilterMap['directStream'] == _filterMap['directStream']) &&
              (_unalteredFilterMap['transcode'] == _filterMap['transcode']);

          Navigator.of(context).pop(filterMapUnchanged ? null : Map<String, bool>.from(_filterMap));
        },
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            CupertinoStyleListSection(
              hasLeading: false,
              children: [
                CupertinoStyleNotchedCupertinoListTile(
                  onTap: () => changeValue(key: 'movie'),
                  titleText: LocaleKeys.movies_title.tr(),
                  trailing: _filterMap['movie'] != false ? const Icon(CupertinoIcons.checkmark_alt) : null,
                ),
                CupertinoStyleNotchedCupertinoListTile(
                  onTap: () => changeValue(key: 'episode'),
                  titleText: LocaleKeys.tv_shows_title.tr(),
                  trailing: _filterMap['episode'] != false ? const Icon(CupertinoIcons.checkmark_alt) : null,
                ),
                CupertinoStyleNotchedCupertinoListTile(
                  onTap: () => changeValue(key: 'track'),
                  titleText: LocaleKeys.music_title.tr(),
                  trailing: _filterMap['track'] != false ? const Icon(CupertinoIcons.checkmark_alt) : null,
                ),
                CupertinoStyleNotchedCupertinoListTile(
                  onTap: () => changeValue(key: 'live'),
                  titleText: LocaleKeys.live_tv_title.tr(),
                  trailing: _filterMap['live'] != false ? const Icon(CupertinoIcons.checkmark_alt) : null,
                ),
              ],
            ),
            CupertinoStyleListSection(
              hasLeading: false,
              children: [
                CupertinoStyleNotchedCupertinoListTile(
                  onTap: () => changeValue(key: 'directPlay'),
                  titleText: LocaleKeys.direct_play_title.tr(),
                  trailing: _filterMap['directPlay'] != false ? const Icon(CupertinoIcons.checkmark_alt) : null,
                ),
                CupertinoStyleNotchedCupertinoListTile(
                  onTap: () => changeValue(key: 'directStream'),
                  titleText: LocaleKeys.direct_stream_title.tr(),
                  trailing: _filterMap['directStream'] != false ? const Icon(CupertinoIcons.checkmark_alt) : null,
                ),
                CupertinoStyleNotchedCupertinoListTile(
                  onTap: () => changeValue(key: 'transcode'),
                  titleText: LocaleKeys.transcode_title.tr(),
                  trailing: _filterMap['transcode'] != false ? const Icon(CupertinoIcons.checkmark_alt) : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
