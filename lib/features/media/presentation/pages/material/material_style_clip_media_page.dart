import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quiver/strings.dart';

import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/widgets/base/image_gradient_background.dart';
import '../../../../../core/widgets/material/material_style_poster.dart';
import '../../../../../translations/locale_keys.g.dart';
import '../../../data/models/media_model.dart';
import '../../widgets/material/material_style_media_details_tab.dart';
import '../../widgets/material/material_style_media_navigate_button.dart';
import '../../widgets/material/material_style_view_on_plex_button.dart';
import 'material_style_tabbed_poster_details_page.dart';

class MaterialStyleClipMediaPage extends StatelessWidget {
  final ServerModel server;
  final MediaModel media;
  final bool disableAncestryNavigation;

  const MaterialStyleClipMediaPage({
    super.key,
    required this.server,
    required this.media,
    this.disableAncestryNavigation = false,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialStyleClipMediaView(
      server: server,
      media: media,
      disableAncestryNavigation: disableAncestryNavigation,
    );
  }
}

class MaterialStyleClipMediaView extends StatelessWidget {
  final ServerModel server;
  final MediaModel media;
  final bool disableAncestryNavigation;

  const MaterialStyleClipMediaView({
    super.key,
    required this.server,
    required this.media,
    this.disableAncestryNavigation = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MaterialStyleTabbedPosterDetailsPage(
        backgroundBuilder: (meshHeight) => ImageGradientBackground(
          imageUri: media.imageUri,
          meshHeight: meshHeight,
        ),
        appBarActions: [
          MaterialStyleViewOnPlexButton(
            plexIdentifier: server.plexIdentifier,
            ratingKey: media.parentRatingKey,
            useLegacy: true,
          ),
          if (!disableAncestryNavigation && media.parentRatingKey != null && isBlank(media.extraType))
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
        itemSubtitle: media.parentTitle ?? '',
        tabs: [
          Tab(child: const Text(LocaleKeys.details_title).tr()),
        ],
        tabChildren: [
          MaterialStyleMediaDetailsTab(
            server: server,
            ratingKey: media.ratingKey!,
          ),
        ],
      ),
    );
  }
}
