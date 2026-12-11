import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/helpers/recently_added_filter_helper.dart';
import '../../../../../../core/types/media_type.dart';
import '../../../../../../core/widgets/material/material_style_bottom_sheet_scaffold.dart';
import '../../../../../../core/widgets/material/material_style_bottom_sheet_section_label.dart';
import '../../../../../../translations/locale_keys.g.dart';

class MaterialStyleRecentlyAddedFilterBottomSheet extends StatefulWidget {
  final Set<MediaType> mediaTypes;

  const MaterialStyleRecentlyAddedFilterBottomSheet({
    super.key,
    required this.mediaTypes,
  });

  @override
  State<MaterialStyleRecentlyAddedFilterBottomSheet> createState() =>
      _MaterialStyleRecentlyAddedFilterBottomSheetState();
}

class _MaterialStyleRecentlyAddedFilterBottomSheetState extends State<MaterialStyleRecentlyAddedFilterBottomSheet> {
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
    return MaterialStyleBottomSheetScaffold(
      title: LocaleKeys.filter_recently_added_title.tr(),
      leading: TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text(LocaleKeys.cancel_title).tr(),
      ),
      trailing: TextButton(
        onPressed: () => Navigator.of(context).pop(RecentlyAddedFilterHelper.normalize(_selected)),
        child: const Text(LocaleKeys.save_title).tr(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          MaterialStyleBottomSheetSectionLabel(LocaleKeys.media_type_title.tr()),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final MapEntry(key: mediaType, value: title) in RecentlyAddedFilterHelper.mediaTypes.entries)
                FilterChip(
                  label: Text(title.tr()),
                  selected: _selected.contains(mediaType),
                  onSelected: (_) => _toggle(mediaType),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
