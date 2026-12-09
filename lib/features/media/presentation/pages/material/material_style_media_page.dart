import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/pages/material/material_style_status_page.dart';
import '../../../../../core/types/media_type.dart';
import '../../../../../dependency_injection.dart' as di;
import '../../../../../translations/locale_keys.g.dart';
import '../../../../history/presentation/bloc/individual_history_bloc.dart';
import '../../../../logging/domain/usecases/logging.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../data/models/media_model.dart';
import '../../bloc/children_metadata_bloc.dart';
import '../../bloc/metadata_bloc.dart';
import 'material_style_album_media_page.dart';
import 'material_style_artist_media_page.dart';
import 'material_style_clip_media_page.dart';
import 'material_style_episode_media_page.dart';
import 'material_style_movie_media_page.dart';
import 'material_style_photo_album_media_page.dart';
import 'material_style_photo_media_page.dart';
import 'material_style_season_media_page.dart';
import 'material_style_show_media_page.dart';
import 'material_style_track_media_page.dart';

class MaterialStyleMediaPage extends StatelessWidget {
  final ServerModel server;
  final MediaModel media;
  final Uri? parentPosterUri;
  final bool disableAppBarActions;
  final bool disableAncestryNavigation;

  const MaterialStyleMediaPage({
    super.key,
    required this.server,
    required this.media,
    this.parentPosterUri,
    this.disableAppBarActions = false,
    this.disableAncestryNavigation = false,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => di.sl<MetadataBloc>(param1: context.read<SettingsBloc>()),
        ),
        BlocProvider(
          create: (context) => di.sl<ChildrenMetadataBloc>(param1: context.read<SettingsBloc>()),
        ),
        BlocProvider(
          create: (context) => di.sl<IndividualHistoryBloc>(param1: context.read<SettingsBloc>()),
        ),
      ],
      child: MaterialStyleMediaView(
        server: server,
        media: media,
        parentPosterUri: parentPosterUri,
        disableAppBarActions: disableAppBarActions,
        disableAncestryNavigation: disableAncestryNavigation,
      ),
    );
  }
}

class MaterialStyleMediaView extends StatefulWidget {
  final ServerModel server;
  final MediaModel media;
  final Uri? parentPosterUri;
  final bool disableAppBarActions;
  final bool disableAncestryNavigation;

  const MaterialStyleMediaView({
    super.key,
    required this.server,
    required this.media,
    this.parentPosterUri,
    this.disableAppBarActions = false,
    this.disableAncestryNavigation = false,
  });

  @override
  State<MaterialStyleMediaView> createState() => _MaterialStyleMediaViewState();
}

class _MaterialStyleMediaViewState extends State<MaterialStyleMediaView> {
  @override
  void initState() {
    super.initState();

    final ratingKey = widget.media.ratingKey;
    final mediaType = widget.media.mediaType;
    if (ratingKey == null || mediaType == null) {
      di.sl<Logging>().error('Media :: Cannot load media page — ratingKey or mediaType is null for media ${widget.media.title}');
      // Kept visible now that it no longer crashes. The details go in the message rather than `reason`,
      // which the plugin stores as a custom key that sticks to every later report in the session.
      // live and ancestryDisabled narrow down which screen opened the page.
      FirebaseCrashlytics.instance.recordError(
        'Media page opened without a ratingKey or mediaType (ratingKey ${ratingKey == null ? 'null' : 'set'}, '
        'mediaType ${mediaType?.name ?? 'null'}, live ${widget.media.live}, '
        'ancestryDisabled ${widget.disableAncestryNavigation})',
        StackTrace.current,
        fatal: false,
      );
      return;
    }


    context.read<MetadataBloc>().add(
      MetadataFetched(
        server: widget.server,
        ratingKey: ratingKey,
      ),
    );

    context.read<IndividualHistoryBloc>().add(
      IndividualHistoryFetched(
        server: widget.server,
        ratingKey: ratingKey,
        mediaType: mediaType,
      ),
    );

    if ([
      MediaType.show,
      MediaType.artist,
      MediaType.album,
      MediaType.season,
      MediaType.photoAlbum,
    ].contains(mediaType)) {
      context.read<ChildrenMetadataBloc>().add(
        ChildrenMetadataFetched(
          server: widget.server,
          ratingKey: ratingKey,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    // initState skipped every fetch, so no per-type page below could load, and most force-unwrap the ratingKey.
    if (widget.media.ratingKey == null || widget.media.mediaType == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(LocaleKeys.error_title).tr(),
        ),
        body: MaterialStyleStatusPage(
          message: LocaleKeys.error_message_invalid_params.tr(),
          suggestion: LocaleKeys.error_suggestion_generic.tr(),
        ),
      );
    }

    switch (widget.media.mediaType) {
      case MediaType.album:
        return MaterialStyleAlbumMediaPage(
          server: widget.server,
          disableAncestryNavigation: widget.disableAncestryNavigation,
          media: widget.media,
        );
      case MediaType.artist:
        return MaterialStyleArtistMediaPage(
          server: widget.server,
          media: widget.media,
        );
      case MediaType.clip:
        return MaterialStyleClipMediaPage(
          server: widget.server,
          disableAncestryNavigation: widget.disableAncestryNavigation,
          media: widget.media,
        );
      case MediaType.episode:
        return MaterialStyleEpisodeMediaPage(
          server: widget.server,
          disableAncestryNavigation: widget.disableAncestryNavigation,
          media: widget.media,
          parentPosterUri: widget.parentPosterUri,
        );
      case MediaType.photo:
        return MaterialStylePhotoMediaPage(
          server: widget.server,
          disableAncestryNavigation: widget.disableAncestryNavigation,
          media: widget.media,
          disableAppBarActions: widget.disableAppBarActions,
        );
      case MediaType.photoAlbum:
        return MaterialStylePhotoAlbumMediaPage(
          server: widget.server,
          disableAncestryNavigation: widget.disableAncestryNavigation,
          media: widget.media,
        );
      case MediaType.season:
        return MaterialStyleSeasonMediaPage(
          server: widget.server,
          disableAncestryNavigation: widget.disableAncestryNavigation,
          media: widget.media,
        );
      case MediaType.show:
        return MaterialStyleShowMediaPage(
          server: widget.server,
          media: widget.media,
        );
      case MediaType.track:
        return MaterialStyleTrackMediaPage(
          server: widget.server,
          disableAncestryNavigation: widget.disableAncestryNavigation,
          media: widget.media,
        );
      case MediaType.movie:
      case MediaType.otherVideo:
      default:
        return MaterialStyleMovieMediaPage(
          server: widget.server,
          media: widget.media,
        );
    }
  }
}
