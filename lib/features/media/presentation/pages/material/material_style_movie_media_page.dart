import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/types/media_type.dart';
import '../../../../../core/widgets/base/image_gradient_background.dart';
import '../../../../../core/widgets/material/material_style_poster.dart';
import '../../../../../translations/locale_keys.g.dart';
import '../../../../settings/data/models/custom_header_model.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../data/models/media_model.dart';
import '../../widgets/material/material_style_media_details_tab.dart';
import '../../widgets/material/material_style_media_history_tab.dart';
import '../../widgets/material/material_style_view_on_plex_button.dart';
import 'material_style_tabbed_poster_details_page.dart';

class MaterialStyleMovieMediaPage extends StatelessWidget {
  final ServerModel server;
  final MediaModel media;

  const MaterialStyleMovieMediaPage({
    super.key,
    required this.server,
    required this.media,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialStyleMovieMediaView(
      server: server,
      media: media,
    );
  }
}

class MaterialStyleMovieMediaView extends StatelessWidget {
  final ServerModel server;
  final MediaModel media;

  const MaterialStyleMovieMediaView({
    super.key,
    required this.server,
    required this.media,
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
          ),
        ],
        poster: MaterialStylePoster(
          mediaType: media.mediaType,
          uri: media.imageUri,
        ),
        itemTitle: media.title,
        itemSubtitle: media.year?.toString(),
        tabs: [
          Tab(child: const Text(LocaleKeys.details_title).tr()),
          Tab(child: const Text(LocaleKeys.history_title).tr()),
        ],
        tabChildren: [
          MaterialStyleMediaDetailsTab(
            server: server,
            ratingKey: media.ratingKey ?? 0,
          ),
          MaterialStyleMediaHistoryTab(
            server: server,
            ratingKey: media.ratingKey ?? 0,
            mediaType: media.mediaType ?? MediaType.unknown,
            parentPosterUri: media.imageUri,
          ),
        ],
      ),
    );
  }
}
