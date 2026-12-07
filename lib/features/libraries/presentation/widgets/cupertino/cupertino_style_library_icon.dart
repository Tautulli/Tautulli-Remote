import 'package:cached_network_image/cached_network_image.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../core/helpers/asset_helper.dart';
import '../../../../../core/helpers/theme_helper.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_archived_icon.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../data/models/library_table_model.dart';

class CupertinoStyleLibraryIcon extends StatelessWidget {
  final LibraryTableModel library;

  const CupertinoStyleLibraryIcon({
    super.key,
    required this.library,
  });

  @override
  Widget build(BuildContext context) {
    final sectionIcon = SvgPicture.asset(
      AssetHelper.mapSectionTypeToPath(library.sectionType),
      height: 50,
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Builder(
          builder: (context) {
            if (library.iconUri != null) {
              final settings = context.watch<SettingsBloc>().state as SettingsSuccess;

              return CachedNetworkImage(
                imageUrl: library.iconUri.toString(),
                httpHeaders: {
                  for (final header in settings.appSettings.activeServer.customHeaders) header.key: header.value,
                },
                errorWidget: (context, url, error) => sectionIcon,
              );
            } else {
              return sectionIcon;
            }
          },
        ),
        if (library.isArchived == true)
          const Positioned(
            bottom: -4,
            right: -5,
            child: CupertinoStyleArchivedIcon(size: 26),
          )
        else if (library.isActive != true)
          Positioned(
            bottom: -4,
            right: 0,
            child: Stack(
              children: [
                const Positioned(
                  bottom: 3,
                  right: 5,
                  child: Icon(
                    CupertinoIcons.circle_fill,
                    color: ThemeHelper.cupertinoCardIconColor,
                    size: 16,
                  ),
                ),
                Icon(
                  CupertinoIcons.exclamationmark_triangle_fill,
                  color: CupertinoTheme.of(context).primaryColor,
                  size: 26,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
