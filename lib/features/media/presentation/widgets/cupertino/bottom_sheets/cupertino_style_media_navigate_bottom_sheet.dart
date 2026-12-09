import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../../../../../core/database/data/models/server_model.dart';
import '../../../../../../core/types/media_type.dart';
import '../../../../../../core/widgets/cupertino/buttons/cupertino_style_bottom_sheet_cancel_button.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_list_section.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_modal_popup_scaffold.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_notched_cupertino_list_tile.dart';
import '../../../../../../translations/locale_keys.g.dart';
import '../../../../data/models/media_model.dart';
import '../../../bloc/metadata_bloc.dart';
import '../../../pages/cupertino/cupertino_style_media_page.dart';
import '../../base/parent_album_loader.dart';

class CupertinoStyleMediaNavigateBottomSheet extends StatelessWidget {
  final MediaType? mediaType;
  final ServerModel server;
  final MediaModel media;

  const CupertinoStyleMediaNavigateBottomSheet({
    super.key,
    required this.mediaType,
    required this.server,
    required this.media,
  });

  MediaModel? _requireMetadata(BuildContext context) {
    final metadata = context.read<MetadataBloc>().state.metadata;
    if (metadata == null) {
      Fluttertoast.showToast(
        toastLength: Toast.LENGTH_LONG,
        msg: LocaleKeys.media_details_loading_message.tr(),
      );
    }
    return metadata;
  }

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    final loadedMetadata = context.watch<MetadataBloc>().state.metadata;
    // copyWith keeps the current ratingKey when given null, so a missing key would open this item again.
    bool keyMissing(int? Function(MediaModel metadata) key) => loadedMetadata != null && key(loadedMetadata) == null;

    return CupertinoStyleModalPopupScaffold(
      leading: const CupertinoStyleBottomSheetCancelButton(),
      middleText: LocaleKeys.navigate_title.tr(),
      child: CupertinoStyleListSection(
        hasLeading: false,
        children: [
          //* Season
          if (mediaType == MediaType.season)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CupertinoStyleNotchedCupertinoListTile(
                  titleText: LocaleKeys.go_to_show_title.tr(),
                  inactive: keyMissing((metadata) => metadata.parentRatingKey),
                  onTap: keyMissing((metadata) => metadata.parentRatingKey)
                      ? null
                      : () async {
                          final metadata = _requireMetadata(context);
                          if (metadata == null) return;
                          Navigator.of(context).pop();
                          await Navigator.of(context).push(
                            CupertinoPageRoute(
                              builder: (context) => CupertinoStyleMediaPage(
                                server: server,
                                media: media.copyWith(
                                  title: metadata.parentTitle,
                                  mediaType: MediaType.show,
                                  ratingKey: metadata.parentRatingKey,
                                  imageUri: metadata.parentImageUri,
                                ),
                              ),
                            ),
                          );
                        },
                ),
              ],
            ),
          //* Episode
          if (mediaType == MediaType.episode)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CupertinoStyleNotchedCupertinoListTile(
                  titleText: LocaleKeys.go_to_show_title.tr(),
                  inactive: keyMissing((metadata) => metadata.grandparentRatingKey),
                  onTap: keyMissing((metadata) => metadata.grandparentRatingKey)
                      ? null
                      : () async {
                          final metadata = _requireMetadata(context);
                          if (metadata == null) return;
                          Navigator.of(context).pop();
                          await Navigator.of(context).push(
                            CupertinoPageRoute(
                              builder: (context) => CupertinoStyleMediaPage(
                                server: server,
                                media: media.copyWith(
                                  title: metadata.grandparentTitle,
                                  mediaType: MediaType.show,
                                  ratingKey: metadata.grandparentRatingKey,
                                  imageUri: metadata.grandparentImageUri,
                                ),
                              ),
                            ),
                          );
                        },
                ),
                CupertinoStyleNotchedCupertinoListTile(
                  titleText: LocaleKeys.go_to_season_title.tr(),
                  inactive: keyMissing((metadata) => metadata.parentRatingKey),
                  onTap: keyMissing((metadata) => metadata.parentRatingKey)
                      ? null
                      : () async {
                          final metadata = _requireMetadata(context);
                          if (metadata == null) return;
                          Navigator.of(context).pop();
                          await Navigator.of(context).push(
                            CupertinoPageRoute(
                              builder: (context) => CupertinoStyleMediaPage(
                                server: server,
                                media: media.copyWith(
                                  parentTitle: metadata.grandparentTitle,
                                  title: metadata.parentTitle,
                                  mediaType: MediaType.season,
                                  ratingKey: metadata.parentRatingKey,
                                  imageUri: metadata.parentImageUri,
                                ),
                              ),
                            ),
                          );
                        },
                ),
              ],
            ),
          //* Album
          if (mediaType == MediaType.album)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CupertinoStyleNotchedCupertinoListTile(
                  titleText: LocaleKeys.go_to_artist_title.tr(),
                  inactive: keyMissing((metadata) => metadata.parentRatingKey),
                  onTap: keyMissing((metadata) => metadata.parentRatingKey)
                      ? null
                      : () async {
                          final metadata = _requireMetadata(context);
                          if (metadata == null) return;
                          Navigator.of(context).pop();
                          await Navigator.of(context).push(
                            CupertinoPageRoute(
                              builder: (context) => CupertinoStyleMediaPage(
                                server: server,
                                media: media.copyWith(
                                  title: metadata.parentTitle,
                                  mediaType: MediaType.artist,
                                  ratingKey: metadata.parentRatingKey,
                                  imageUri: metadata.parentImageUri,
                                ),
                              ),
                            ),
                          );
                        },
                ),
              ],
            ),
          //* Track
          if (mediaType == MediaType.track)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CupertinoStyleNotchedCupertinoListTile(
                  titleText: LocaleKeys.go_to_artist_title.tr(),
                  inactive: keyMissing((metadata) => metadata.grandparentRatingKey),
                  onTap: keyMissing((metadata) => metadata.grandparentRatingKey)
                      ? null
                      : () async {
                          final metadata = _requireMetadata(context);
                          if (metadata == null) return;
                          Navigator.of(context).pop();
                          await Navigator.of(context).push(
                            CupertinoPageRoute(
                              builder: (context) => CupertinoStyleMediaPage(
                                server: server,
                                media: media.copyWith(
                                  title: metadata.grandparentTitle,
                                  mediaType: MediaType.artist,
                                  ratingKey: metadata.grandparentRatingKey,
                                  imageUri: metadata.grandparentImageUri,
                                ),
                              ),
                            ),
                          );
                        },
                ),
                CupertinoStyleNotchedCupertinoListTile(
                  titleText: LocaleKeys.go_to_album_title.tr(),
                  inactive: keyMissing((metadata) => metadata.parentRatingKey),
                  onTap: keyMissing((metadata) => metadata.parentRatingKey)
                      ? null
                      : () async {
                          final metadata = _requireMetadata(context);
                          if (metadata == null) return;
                          Navigator.of(context).pop();
                          await Navigator.of(context).push(
                            CupertinoPageRoute(
                              builder: (context) => CupertinoStyleMediaPage(
                                server: server,
                                media: media.copyWith(
                                  parentTitle: metadata.grandparentTitle,
                                  title: metadata.parentTitle,
                                  mediaType: MediaType.album,
                                  ratingKey: metadata.parentRatingKey,
                                  imageUri: metadata.parentImageUri,
                                  year: metadata.year,
                                ),
                              ),
                            ),
                          );
                        },
                ),
              ],
            ),
          //* Photo, Clip & Photo Album
          if (const [MediaType.photo, MediaType.clip, MediaType.photoAlbum].contains(mediaType) &&
              media.parentRatingKey != null)
            ParentAlbumLoader(
              server: server,
              ratingKey: media.parentRatingKey!,
              onOpen: (album) => Navigator.of(context)
                ..pop()
                ..push(
                  CupertinoPageRoute(
                    builder: (context) => CupertinoStyleMediaPage(
                      server: server,
                      media: album,
                    ),
                  ),
                ),
              builder: (waiting, onTap) => CupertinoStyleNotchedCupertinoListTile(
                titleText: LocaleKeys.go_to_album_title.tr(),
                trailing: waiting ? const CupertinoActivityIndicator() : null,
                onTap: onTap,
              ),
            ),
        ],
      ),
    );
  }
}
