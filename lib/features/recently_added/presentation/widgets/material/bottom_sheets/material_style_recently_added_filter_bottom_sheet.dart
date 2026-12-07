import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/helpers/recently_added_filter_helper.dart';
import '../../../../../../core/types/media_type.dart';
import '../../../../../../core/widgets/material/material_style_bottom_sheet_scaffold.dart';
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
    context.locale; // Re-run translations in place on a language change.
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final MapEntry(key: mediaType, value: title) in RecentlyAddedFilterHelper.mediaTypes.entries)
              _FilterTile(
                title: title.tr(),
                selected: _selected.contains(mediaType),
                onTap: () => _toggle(mediaType),
              ),
          ],
        ),
      ),
    );
  }
}

class _FilterTile extends StatelessWidget {
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _FilterTile({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ElevationOverlay.applySurfaceTint(
        Theme.of(context).colorScheme.surface,
        Theme.of(context).colorScheme.surfaceTint,
        1,
      ),
      child: ListTile(
        title: Text(title),
        trailing: selected
            ? Icon(
                Icons.check_rounded,
                color: Theme.of(context).colorScheme.primary,
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}
