import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/helpers/theme_helper.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_poster_details_page.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_status_card.dart';
import '../../../../../dependency_injection.dart' as di;
import '../../../../../translations/locale_keys.g.dart';
import '../../../../media/data/models/media_model.dart';
import '../../../../media/presentation/pages/cupertino/cupertino_style_media_page.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../../users/data/models/user_model.dart';
import '../../../../users/presentation/pages/cupertino/cupertino_style_user_details_page.dart';
import '../../../data/models/history_model.dart';
import '../../bloc/stream_data_bloc.dart';
import '../../widgets/base/history_details_info.dart';
import '../../widgets/base/history_details_page_details.dart';
import '../../widgets/base/history_details_page_stream.dart';

class CupertinoStyleHistoryDetailsPage extends StatelessWidget {
  final ServerModel server;
  final HistoryModel history;
  final bool viewUserEnabled;
  final bool viewMediaEnabled;
  final String? previousPageTitle;

  const CupertinoStyleHistoryDetailsPage({
    super.key,
    required this.server,
    required this.history,
    this.viewUserEnabled = true,
    this.viewMediaEnabled = true,
    this.previousPageTitle,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      lazy: false,
      create: (context) =>
          di.sl<StreamDataBloc>(param1: context.read<SettingsBloc>())
            ..add(StreamDataFetched(server: server, rowId: history.rowId)),
      child: CupertinoStyleHistoryDetailsView(
        server: server,
        history: history,
        viewUserEnabled: viewUserEnabled,
        viewMediaEnabled: viewMediaEnabled,
        previousPageTitle: previousPageTitle,
      ),
    );
  }
}

class CupertinoStyleHistoryDetailsView extends StatelessWidget {
  final ServerModel server;
  final HistoryModel history;
  final bool viewUserEnabled;
  final bool viewMediaEnabled;
  final String? previousPageTitle;

  const CupertinoStyleHistoryDetailsView({
    super.key,
    required this.server,
    required this.history,
    this.viewUserEnabled = true,
    this.viewMediaEnabled = true,
    this.previousPageTitle,
  });

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return CupertinoStylePosterDetailsPage(
      posterUri: history.posterUri,
      mediaType: history.mediaType,
      previousPageTitle: previousPageTitle,
      navBarActions: _navBarActions(context),
      info: HistoryDetailsInfo(
        history: history,
        fontSize: 20,
      ),
      segments: {
        0: const Text(LocaleKeys.details_title).tr(),
        1: const Text(LocaleKeys.stream_title).tr(),
      },
      segmentChildren: [
        HistoryDetailsPageDetails(
          server: server,
          history: history,
          titleColor: ThemeHelper.cupertinoBottomSheetHeadingColor,
          loadingIndicator: const Padding(
            padding: EdgeInsets.only(top: 2, bottom: 2),
            child: SizedBox(
              width: 130,
              child: Align(
                alignment: Alignment.centerLeft,
                child: CupertinoActivityIndicator(radius: 8),
              ),
            ),
          ),
        ),
        HistoryDetailsPageStream(
          history: history,
          titleColor: ThemeHelper.cupertinoBottomSheetHeadingColor,
          loadingIndicator: const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Center(child: CupertinoActivityIndicator()),
          ),
          failureBuilder: (message, suggestion) => CupertinoStyleStatusCard(
            isFailure: true,
            message: message,
            suggestion: suggestion,
          ),
        ),
      ],
    );
  }

  List<Widget> _navBarActions(BuildContext context) {
    // The media page needs a ratingKey and mediaType, and live items are never opened, whichever list this came from.
    final canViewMedia =
        viewMediaEnabled && history.live != true && history.ratingKey != null && history.mediaType != null;
    return [
      CupertinoButton(
        padding: const EdgeInsets.all(8),
        onPressed: viewUserEnabled
            ? () {
                final user = UserModel(
                  friendlyName: history.friendlyName,
                  userId: history.userId,
                );

                Navigator.of(context).push(
                  CupertinoPageRoute(
                    builder: (context) => CupertinoStyleUserDetailsPage(
                      server: server,
                      user: user,
                      fetchUser: true,
                    ),
                  ),
                );
              }
            : null,
        child: Icon(
          CupertinoIcons.person_fill,
          color: viewUserEnabled ? ThemeHelper.cupertinoNavigationBarItemColor : null,
        ),
      ),
      CupertinoButton(
        padding: const EdgeInsets.all(8),
        onPressed: canViewMedia
            ? () {
                final media = MediaModel(
                  grandparentRatingKey: history.grandparentRatingKey,
                  grandparentTitle: history.grandparentTitle,
                  imageUri: history.posterUri,
                  live: history.live,
                  mediaIndex: history.mediaIndex,
                  mediaType: history.mediaType,
                  parentMediaIndex: history.parentMediaIndex,
                  parentRatingKey: history.parentRatingKey,
                  parentTitle: history.parentTitle,
                  ratingKey: history.ratingKey,
                  title: history.title,
                  year: history.year,
                );

                Navigator.of(context).push(
                  CupertinoPageRoute(
                    builder: (context) => CupertinoStyleMediaPage(
                      server: server,
                      media: media,
                    ),
                  ),
                );
              }
            : null,
        child: Icon(
          CupertinoIcons.info_circle_fill,
          color: canViewMedia ? ThemeHelper.cupertinoNavigationBarItemColor : null,
        ),
      ),
    ];
  }
}
