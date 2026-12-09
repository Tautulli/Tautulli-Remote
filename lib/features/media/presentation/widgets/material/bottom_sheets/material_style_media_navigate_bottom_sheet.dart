import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/database/data/models/server_model.dart';
import '../../../../../../core/types/media_type.dart';
import '../../../../../../core/widgets/material/material_style_bottom_sheet_scaffold.dart';
import '../../../../../../translations/locale_keys.g.dart';
import '../../../../data/models/media_model.dart';
import '../../../bloc/metadata_bloc.dart';
import '../../../pages/material/material_style_media_page.dart';
import '../../base/parent_album_loader.dart';

class MaterialStyleMediaNavigateBottomSheet extends StatelessWidget {
  final ServerModel server;
  final MediaModel media;

  const MaterialStyleMediaNavigateBottomSheet({
    super.key,
    required this.server,
    required this.media,
  });

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    final metadata = context.select((MetadataBloc bloc) => bloc.state.metadata);

    return MaterialStyleBottomSheetScaffold(
      title: LocaleKeys.navigate_title.tr(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Material(
          color: ElevationOverlay.applySurfaceTint(
            Theme.of(context).colorScheme.surface,
            Theme.of(context).colorScheme.surfaceTint,
            1,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (label, destination) in _destinations(metadata))
                ListTile(
                  enabled: metadata == null || destination != null,
                  title: Text(label).tr(),
                  onTap: () => _open(context, destination),
                ),
              if (const [MediaType.photo, MediaType.clip, MediaType.photoAlbum].contains(media.mediaType) &&
                  media.parentRatingKey != null)
                ParentAlbumLoader(
                  server: server,
                  ratingKey: media.parentRatingKey!,
                  onOpen: (album) => _open(context, album),
                  builder: (waiting, onTap) => ListTile(
                    title: const Text(LocaleKeys.go_to_album_title).tr(),
                    trailing: waiting
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          )
                        : null,
                    onTap: onTap,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context, MediaModel? destination) {
    if (destination == null) {
      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_LONG,
        msg: LocaleKeys.media_details_loading_message.tr(),
      );
      return;
    }

    Navigator.of(context)
      ..pop()
      ..push(
        MaterialPageRoute(
          builder: (context) => MaterialStyleMediaPage(
            server: server,
            media: destination,
          ),
        ),
      );
  }

  // A destination is null until the metadata has loaded, or if the server has no rating key for it.
  List<(String, MediaModel?)> _destinations(MediaModel? metadata) {
    MediaModel? parent(MediaType mediaType) => metadata?.parentRatingKey == null
        ? null
        : media.copyWith(
            parentTitle: metadata!.grandparentTitle,
            title: metadata.parentTitle,
            mediaType: mediaType,
            ratingKey: metadata.parentRatingKey,
            imageUri: metadata.parentImageUri,
            year: mediaType == MediaType.album ? metadata.year : null,
          );

    MediaModel? grandparent(MediaType mediaType) => metadata?.grandparentRatingKey == null
        ? null
        : media.copyWith(
            title: metadata!.grandparentTitle,
            mediaType: mediaType,
            ratingKey: metadata.grandparentRatingKey,
            imageUri: metadata.grandparentImageUri,
          );

    return switch (media.mediaType) {
      MediaType.season => [(LocaleKeys.go_to_show_title, parent(MediaType.show))],
      MediaType.episode => [
        (LocaleKeys.go_to_show_title, grandparent(MediaType.show)),
        (LocaleKeys.go_to_season_title, parent(MediaType.season)),
      ],
      MediaType.album => [(LocaleKeys.go_to_artist_title, parent(MediaType.artist))],
      MediaType.track => [
        (LocaleKeys.go_to_artist_title, grandparent(MediaType.artist)),
        (LocaleKeys.go_to_album_title, parent(MediaType.album)),
      ],
      _ => const [],
    };
  }
}
