import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../core/helpers/asset_helper.dart';
import '../../../../../core/widgets/material/material_style_archived_icon.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../data/models/library_table_model.dart';

class MaterialStyleLibraryIcon extends StatelessWidget {
  final LibraryTableModel library;

  const MaterialStyleLibraryIcon({
    super.key,
    required this.library,
  });

  @override
  Widget build(BuildContext context) {
    final sectionIcon = SvgPicture.asset(
      AssetHelper.mapSectionTypeToPath(library.sectionType),
      colorFilter: ColorFilter.mode(
        Theme.of(context).colorScheme.onSurface,
        BlendMode.srcIn,
      ),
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
            bottom: -3,
            right: -3,
            child: MaterialStyleArchivedIcon(size: 22),
          )
        else if (library.isActive != true)
          Positioned(
            bottom: -1,
            right: 0,
            child: Stack(
              children: [
                Positioned(
                  bottom: 3,
                  right: 5,
                  child: FaIcon(
                    FontAwesomeIcons.solidCircle,
                    color: Theme.of(context).colorScheme.onSurface,
                    size: 14,
                  ),
                ),
                FaIcon(
                  FontAwesomeIcons.triangleExclamation,
                  color: Theme.of(context).colorScheme.primaryContainer,
                  size: 24,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
