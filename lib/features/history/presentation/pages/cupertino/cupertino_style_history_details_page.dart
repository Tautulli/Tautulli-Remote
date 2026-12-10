import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/helpers/theme_helper.dart';
import '../../../../../core/overrides/cupertino/nav_bar_override.dart' as nav;
import '../../../../../core/widgets/base/image_gradient_background.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_poster.dart';
import '../../../../media/data/models/media_model.dart';
import '../../../../media/presentation/pages/cupertino/cupertino_style_media_page.dart';
import '../../../../settings/data/models/custom_header_model.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../../users/data/models/user_model.dart';
import '../../../../users/presentation/pages/cupertino/cupertino_style_user_details_page.dart';
import '../../../data/models/history_model.dart';
import '../../widgets/base/history_details_info.dart';
import '../../widgets/base/history_details_page_details.dart';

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
    return CupertinoStyleHistoryDetailsView(
      server: server,
      history: history,
      viewUserEnabled: viewUserEnabled,
      viewMediaEnabled: viewMediaEnabled,
      previousPageTitle: previousPageTitle,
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
    final EdgeInsets padding = MediaQuery.paddingOf(context);
    final double topAreaHeight = padding.top + kMinInteractiveDimensionCupertino + 10;
    final double backgroundHeight = topAreaHeight + 50;
    final bool hasSideInset = padding.left > 0 || padding.right > 0;

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.transparent,
      navigationBar: nav.CupertinoNavigationBar(
        padding: const EdgeInsetsDirectional.only(end: 16),
        enableBackgroundFilterBlur: false,
        backgroundColor: CupertinoColors.transparent,
        leading: CupertinoNavigationBarBackButton(
          previousPageTitle: previousPageTitle,
          color: ThemeHelper.cupertinoNavigationBarItemColor,
          onPressed: () => Navigator.pop(context),
        ),
        trailing: _navBarActions(context),
      ),
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, settingsState) {
          settingsState as SettingsSuccess;

          return Stack(
            children: [
              //* Background
              Positioned(
                left: 0,
                top: 0,
                right: 0,
                height: hasSideInset ? null : backgroundHeight,
                bottom: hasSideInset ? 0 : null,
                child: ClipRect(
                  child: ColoredBox(
                    color: CupertinoTheme.of(context).scaffoldBackgroundColor,
                    child: DecoratedBox(
                      position: DecorationPosition.foreground,
                      decoration: BoxDecoration(
                        color: CupertinoColors.black.withValues(alpha: 0.2),
                      ),
                      child: !settingsState.appSettings.disableImageBackgrounds
                          ? ImageGradientBackground(
                              imageUri: history.posterUri,
                              httpHeaders: {
                                for (CustomHeaderModel headerModel
                                    in settingsState.appSettings.activeServer.customHeaders)
                                  headerModel.key: headerModel.value,
                              },
                              meshHeight: backgroundHeight,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
              Column(
                children: [
                  SizedBox(height: backgroundHeight),
                  Expanded(
                    child: SafeArea(
                      top: false,
                      bottom: false,
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: CupertinoTheme.of(context).scaffoldBackgroundColor,
                          borderRadius: BorderRadius.only(
                            topLeft: padding.left > 0 ? const Radius.circular(12) : Radius.zero,
                            topRight: padding.right > 0 ? const Radius.circular(12) : Radius.zero,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              constraints: const BoxConstraints(minHeight: 107),
                              padding: const EdgeInsets.only(left: 8 + 100 + 8, right: 8, top: 4),
                              //* Item Info
                              child: HistoryDetailsInfo(
                                history: history,
                                fontSize: 20,
                              ),
                            ),
                            //* Details
                            Expanded(
                              child: SingleChildScrollView(
                                padding: EdgeInsets.fromLTRB(8, 0, 8, MediaQuery.paddingOf(context).bottom),
                                child: HistoryDetailsPageDetails(
                                  server: server,
                                  history: history,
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
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              //* Poster
              Positioned(
                left: 8 + MediaQuery.paddingOf(context).left,
                top: topAreaHeight,
                child: SizedBox(
                  height: 150,
                  child: CupertinoStylePoster(
                    mediaType: history.mediaType,
                    uri: history.posterUri,
                    opaqueBackground: true,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _navBarActions(BuildContext context) {
    // The media page needs a ratingKey and mediaType, and live items are never opened, whichever list this came from.
    final canViewMedia =
        viewMediaEnabled && history.live != true && history.ratingKey != null && history.mediaType != null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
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
      ],
    );
  }
}
