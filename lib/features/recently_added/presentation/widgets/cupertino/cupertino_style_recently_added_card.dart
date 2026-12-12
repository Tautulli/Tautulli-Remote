import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../../core/widgets/base/list_detail_layout.dart';
import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/helpers/theme_helper.dart';
import '../../../../../core/types/media_type.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_poster_card.dart';
import '../../../../media/data/models/media_model.dart';
import '../../../../media/presentation/pages/cupertino/cupertino_style_media_page.dart';
import '../../../data/models/recently_added_model.dart';
import '../base/recently_added_card_details.dart';

class CupertinoStyleRecentlyAddedCard extends StatelessWidget {
  final ServerModel server;
  final RecentlyAddedModel recentlyAdded;

  const CupertinoStyleRecentlyAddedCard({
    super.key,
    required this.server,
    required this.recentlyAdded,
  });

  @override
  Widget build(BuildContext context) {
    Uri? posterUri;

    switch (recentlyAdded.mediaType) {
      case (MediaType.episode):
        posterUri = recentlyAdded.grandparentPosterUri ?? recentlyAdded.posterUri;
        break;
      case (MediaType.track):
        posterUri = recentlyAdded.parentPosterUri;
        break;
      default:
        posterUri = recentlyAdded.posterUri;
    }

    return SelectedCardBorder(
      selected: ListDetailLayout.isSelected(context, ('recent', recentlyAdded.ratingKey, recentlyAdded.sectionId)),
      color: CupertinoTheme.of(context).primaryColor,
      child: CupertinoStylePosterCard(
        onTap: () async {
          final media = MediaModel(
            grandparentImageUri: recentlyAdded.grandparentPosterUri,
            grandparentRatingKey: recentlyAdded.grandparentRatingKey,
            grandparentTitle: recentlyAdded.grandparentTitle,
            imageUri: recentlyAdded.posterUri,
            // live: recentlyAdded.live,
            mediaIndex: recentlyAdded.mediaIndex,
            mediaType: recentlyAdded.mediaType,
            parentImageUri: recentlyAdded.parentPosterUri,
            parentMediaIndex: recentlyAdded.parentMediaIndex,
            parentRatingKey: recentlyAdded.parentRatingKey,
            parentTitle: recentlyAdded.parentTitle,
            ratingKey: recentlyAdded.ratingKey,
            title: recentlyAdded.title,
            year: recentlyAdded.year,
          );

          await openDetail(
            context,
            builder: (context) => CupertinoStyleMediaPage(
              server: server,
              media: media,
              parentPosterUri: media.parentImageUri,
            ),
            selectionKey: ('recent', recentlyAdded.ratingKey, recentlyAdded.sectionId),
            fallbackRoute: (builder) => CupertinoPageRoute(builder: builder),
          );
        },
        mediaType: recentlyAdded.mediaType,
        uri: posterUri,
        details: RecentlyAddedCardDetails(
          recentlyAdded: recentlyAdded,
          iconColor: ThemeHelper.cupertinoCardIconColor,
        ),
      ),
    );
  }
}
