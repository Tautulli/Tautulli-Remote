import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/widgets/base/image_gradient_background.dart';
import '../../../../../core/widgets/material/material_style_poster.dart';
import '../../../../../translations/locale_keys.g.dart';
import '../../../../settings/data/models/custom_header_model.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../data/models/media_model.dart';
import '../../widgets/material/material_style_media_children_tab.dart';
import '../../widgets/material/material_style_media_navigate_button.dart';
import '../../widgets/material/material_style_view_on_plex_button.dart';
import 'material_style_tabbed_poster_details_page.dart';

class MaterialStylePhotoAlbumMediaPage extends StatelessWidget {
  final ServerModel server;
  final MediaModel media;
  final bool disableAncestryNavigation;

  const MaterialStylePhotoAlbumMediaPage({
    super.key,
    required this.server,
    required this.media,
    this.disableAncestryNavigation = false,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialStylePhotoAlbumMediaView(
      server: server,
      media: media,
      disableAncestryNavigation: disableAncestryNavigation,
    );
  }
}

class MaterialStylePhotoAlbumMediaView extends StatelessWidget {
  final ServerModel server;
  final MediaModel media;
  final bool disableAncestryNavigation;

  const MaterialStylePhotoAlbumMediaView({
    super.key,
    required this.server,
    required this.media,
    this.disableAncestryNavigation = false,
  });

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return Scaffold(
      body: MaterialStyleTabbedPosterDetailsPage(
        backgroundBuilder: (meshHeight) => BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            state as SettingsSuccess;

            return ImageGradientBackground(
              imageUri: media.imageUri,
              httpHeaders: {
                for (CustomHeaderModel headerModel in state.appSettings.activeServer.customHeaders)
                  headerModel.key: headerModel.value,
              },
              meshHeight: meshHeight,
            );
          },
        ),
        appBarActions: [
          MaterialStyleViewOnPlexButton(
            plexIdentifier: server.plexIdentifier,
            ratingKey: media.ratingKey,
            useLegacy: true,
          ),
          if (!disableAncestryNavigation && media.parentRatingKey != null)
            MaterialStyleMediaNavigateButton(
              server: server,
              media: media,
            ),
        ],
        poster: MaterialStylePoster(
          mediaType: media.mediaType,
          uri: media.imageUri,
        ),
        itemTitle: media.title,
        tabs: [
          Tab(
            child: const Text(LocaleKeys.media_title).tr(),
          ),
        ],
        tabChildren: [
          MaterialStyleMediaChildrenTab(
            server: server,
            ratingKey: media.ratingKey!,
            mediaType: media.mediaType!,
            parentPosterUri: media.imageUri,
          ),
        ],
      ),
    );
  }
}
