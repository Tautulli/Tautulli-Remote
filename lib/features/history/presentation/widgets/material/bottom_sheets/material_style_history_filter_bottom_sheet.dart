import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/helpers/history_filter_helper.dart';
import '../../../../../../core/widgets/material/material_style_bottom_sheet_scaffold.dart';
import '../../../../../../core/widgets/material/material_style_bottom_sheet_section_label.dart';
import '../../../../../../core/widgets/material/material_style_user_filter_tile.dart';
import '../../../../../../core/widgets/material/material_style_user_picker.dart';
import '../../../../../../translations/locale_keys.g.dart';

/// Every History filter in one sheet. Pops the new user ID and filter map, or null on Cancel.
class MaterialStyleHistoryFilterBottomSheet extends StatefulWidget {
  final int userId;
  final Map<String, bool> filterMap;

  const MaterialStyleHistoryFilterBottomSheet({
    super.key,
    required this.userId,
    required this.filterMap,
  });

  @override
  State<MaterialStyleHistoryFilterBottomSheet> createState() => _MaterialStyleHistoryFilterBottomSheetState();
}

class _MaterialStyleHistoryFilterBottomSheetState extends State<MaterialStyleHistoryFilterBottomSheet> {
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
      title: LocaleKeys.filter_history_title.tr(),
      leading: TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text(LocaleKeys.cancel_title).tr(),
      ),
      trailing: TextButton(
        onPressed: () =>
            Navigator.of(context).pop((userId: _userId, filterMap: HistoryFilterHelper.normalize(_filterMap))),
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
          const Gap(16),
          MaterialStyleBottomSheetSectionLabel(LocaleKeys.media_type_title.tr()),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _chip('movie', LocaleKeys.movies_title.tr()),
              _chip('episode', LocaleKeys.tv_shows_title.tr()),
              _chip('track', LocaleKeys.music_title.tr()),
              _chip('live', LocaleKeys.live_tv_title.tr()),
            ],
          ),
          const Gap(16),
          MaterialStyleBottomSheetSectionLabel(LocaleKeys.stream_type_title.tr()),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _chip('directPlay', LocaleKeys.direct_play_title.tr()),
              _chip('directStream', LocaleKeys.direct_stream_title.tr()),
              _chip('transcode', LocaleKeys.transcode_title.tr()),
            ],
          ),
          const Gap(16),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.of(context).pop(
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
            child: const Text(LocaleKeys.clear_filters_title).tr(),
          ),
        ],
      ),
    );
  }

  Widget _chip(String key, String label) {
    return FilterChip(
      label: Text(label),
      selected: _filterMap[key] ?? true,
      onSelected: (_) => _toggle(key),
    );
  }
}
