import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../../../core/helpers/recently_added_filter_helper.dart';
import '../../../../../../core/types/media_type.dart';
import '../../../../../../core/widgets/cupertino/buttons/cupertino_style_bottom_sheet_cancel_button.dart';
import '../../../../../../core/widgets/cupertino/buttons/cupertino_style_bottom_sheet_save_button.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_list_section.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_modal_popup_scaffold.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_notched_cupertino_list_tile.dart';
import '../../../../../../translations/locale_keys.g.dart';

class CupertinoStyleRecentlyAddedFilterBottomSheet extends StatefulWidget {
  final Set<MediaType> mediaTypes;

  const CupertinoStyleRecentlyAddedFilterBottomSheet({
    super.key,
    required this.mediaTypes,
  });

  @override
  State<CupertinoStyleRecentlyAddedFilterBottomSheet> createState() =>
      _CupertinoStyleRecentlyAddedFilterBottomSheetState();
}

class _CupertinoStyleRecentlyAddedFilterBottomSheetState extends State<CupertinoStyleRecentlyAddedFilterBottomSheet> {
  late final Set<MediaType> _selected;

  @override
  void initState() {
    super.initState();
    _selected = {
      ...widget.mediaTypes.isEmpty ? RecentlyAddedFilterHelper.mediaTypes.keys : widget.mediaTypes,
    };
  }

  void _toggle(MediaType mediaType) {
    setState(() {
      if (!_selected.remove(mediaType)) _selected.add(mediaType);
    });
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoStyleModalPopupScaffold(
      middleText: LocaleKeys.filter_recently_added_title.tr(),
      leading: const CupertinoStyleBottomSheetCancelButton(),
      trailing: CupertinoStyleBottomSheetSaveButton(
        onPressed: () => Navigator.of(context).pop(RecentlyAddedFilterHelper.normalize(_selected)),
      ),
      child: CupertinoStyleListSection(
        headerText: LocaleKeys.media_type_title.tr(),
        hasLeading: false,
        prominentHeader: false,
        children: [
          for (final MapEntry(key: mediaType, value: title) in RecentlyAddedFilterHelper.mediaTypes.entries)
            CupertinoStyleNotchedCupertinoListTile(
              onTap: () => _toggle(mediaType),
              titleText: title.tr(),
              trailing: _selected.contains(mediaType) ? const Icon(CupertinoIcons.checkmark_alt) : null,
            ),
        ],
      ),
    );
  }
}
