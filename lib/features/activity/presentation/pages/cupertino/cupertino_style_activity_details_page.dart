import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gap/gap.dart';

import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/helpers/theme_helper.dart';
import '../../../../../core/overrides/cupertino/nav_bar_override.dart' as nav;
import '../../../../../core/types/media_type.dart';
import '../../../../../core/widgets/base/image_gradient_background.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_poster.dart';
import '../../../../../core/widgets/cupertino/dialogs/cupertino_style_failure_alert_dialog.dart';
import '../../../../../dependency_injection.dart' as di;
import '../../../../../translations/locale_keys.g.dart';
import '../../../../media/data/models/media_model.dart';
import '../../../../media/presentation/pages/cupertino/cupertino_style_media_page.dart';
import '../../../../settings/data/models/custom_header_model.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../../users/data/models/user_model.dart';
import '../../../../users/presentation/pages/cupertino/cupertino_style_user_details_page.dart';
import '../../../data/models/activity_model.dart';
import '../../bloc/activity_bloc.dart';
import '../../bloc/terminate_stream_bloc.dart';
import '../../widgets/base/progress_bar.dart';
import '../../widgets/base/activity_details_page_details.dart';
import '../../widgets/base/activity_details_progress.dart';
import '../../widgets/cupertino/bottom_sheets/cupertino_style_terminate_stream_bottom_sheet.dart';
import '../../widgets/cupertino/cupertino_style_activity_details_page_info.dart';

class CupertinoStyleActivityDetailsPage extends StatelessWidget {
  final ServerModel server;
  final ActivityModel activity;
  final String? previousPageTitle;

  const CupertinoStyleActivityDetailsPage({
    super.key,
    required this.server,
    required this.activity,
    this.previousPageTitle,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di.sl<TerminateStreamBloc>(param1: context.read<SettingsBloc>()),
      child: CupertinoStyleActivityDetailsView(
        server: server,
        activity: activity,
        previousPageTitle: previousPageTitle,
      ),
    );
  }
}

class CupertinoStyleActivityDetailsView extends StatefulWidget {
  final ServerModel server;
  final ActivityModel activity;
  final String? previousPageTitle;

  const CupertinoStyleActivityDetailsView({
    super.key,
    required this.server,
    required this.activity,
    this.previousPageTitle,
  });

  @override
  State<CupertinoStyleActivityDetailsView> createState() => _CupertinoStyleActivityDetailsViewState();
}

class _CupertinoStyleActivityDetailsViewState extends State<CupertinoStyleActivityDetailsView> {
  late ActivityModel activity;
  late Uri? posterUri;

  @override
  void initState() {
    super.initState();

    activity = widget.activity;

    switch (activity.mediaType) {
      case (MediaType.episode):
        posterUri = activity.grandparentImageUri;
        break;
      default:
        posterUri = activity.imageUri;
    }
  }

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    final EdgeInsets padding = MediaQuery.paddingOf(context);
    final double topAreaHeight = padding.top + kMinInteractiveDimensionCupertino + 10;
    final double backgroundHeight = topAreaHeight + 50;
    final bool hasSideInset = padding.left > 0 || padding.right > 0;

    return MultiBlocListener(
      listeners: [
        BlocListener<ActivityBloc, ActivityState>(
          listener: (context, state) {
            // Update activity to most recent data and if the item no longer exists close the bottom sheet
            try {
              final activityList = state.serverActivityList
                  .firstWhere((server) => server.tautulliId == widget.server.tautulliId)
                  .activityList;
              final item = activityList.firstWhere(
                (item) => item.sessionId == activity.sessionId && item.sessionKey == activity.sessionKey,
              );

              setState(() {
                activity = item;
              });
            } catch (_) {
              if (mounted && Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            }
          },
        ),
        BlocListener<TerminateStreamBloc, TerminateStreamState>(
          listener: (context, state) {
            if (state is TerminateStreamSuccess) {
              if (mounted && Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
              Fluttertoast.showToast(
                toastLength: Toast.LENGTH_LONG,
                msg: LocaleKeys.termination_request_sent_message.tr(),
              );
            }

            if (state is TerminateStreamFailure) {
              showCupertinoStyleFailureAlertDialog(
                context: context,
                failure: state.failure,
              );
            }
          },
        ),
      ],
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        navigationBar: nav.CupertinoNavigationBar(
          padding: const EdgeInsetsDirectional.only(end: 16),
          enableBackgroundFilterBlur: false,
          backgroundColor: CupertinoColors.transparent,
          leading: CupertinoNavigationBarBackButton(
            previousPageTitle: widget.previousPageTitle,
            color: ThemeHelper.cupertinoNavigationBarItemColor,
            onPressed: () => Navigator.pop(context),
          ),
          trailing: _navBarActions(),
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
                      color: ThemeHelper.detailsBackgroundColor(CupertinoTheme.of(context).scaffoldBackgroundColor),
                      child: !settingsState.appSettings.disableImageBackgrounds
                          ? ImageGradientBackground(
                              imageUri: posterUri,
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
                                padding: const EdgeInsets.only(left: 8 + 100 + 8, right: 8, top: 4, bottom: 8),
                                //* Item Info
                                child: CupertinoStyleActivityDetailsPageInfo(activity: activity),
                              ),
                              //* Details
                              ProgressBar(
                                activity: activity,
                                backgroundColor: CupertinoColors.black.withValues(alpha: 0.26),
                                transcodeColor: ThemeHelper.cupertinoCardIconColor,
                                progressColor: CupertinoTheme.of(context).primaryColor,
                              ),
                              ActivityDetailsProgress(activity: activity),
                              const Gap(8),
                              Expanded(
                                child: SingleChildScrollView(
                                  padding: EdgeInsets.fromLTRB(8, 0, 8, MediaQuery.paddingOf(context).bottom),
                                  child: ActivityDetailsPageDetails(
                                    server: widget.server,
                                    activity: activity,
                                    arrowIcon: const Icon(
                                      CupertinoIcons.arrow_right,
                                      size: 17,
                                      color: ThemeHelper.cupertinoBottomSheetTextColor,
                                    ),
                                    iconColor: ThemeHelper.cupertinoBottomSheetTextColor,
                                    titleColor: ThemeHelper.cupertinoBottomSheetHeadingColor,
                                    lockIcon: Icon(
                                      activity.secure == true
                                          ? CupertinoIcons.lock_fill
                                          : CupertinoIcons.lock_open_fill,
                                      size: 17,
                                      color: ThemeHelper.cupertinoBottomSheetTextColor,
                                    ),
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
                      mediaType: activity.mediaType,
                      uri: posterUri,
                      activityState: activity.state,
                      opaqueBackground: true,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _navBarActions() {
    // The media page cannot open without both.
    final canViewMedia = activity.ratingKey != null && activity.mediaType != null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CupertinoButton(
          padding: const EdgeInsets.all(8),
          child: const Icon(
            CupertinoIcons.person_fill,
            color: ThemeHelper.cupertinoNavigationBarItemColor,
          ),
          onPressed: () {
            final user = UserModel(
              friendlyName: activity.friendlyName,
              userId: activity.userId,
            );

            Navigator.of(context).push(
              CupertinoPageRoute(
                builder: (context) => CupertinoStyleUserDetailsPage(
                  server: widget.server,
                  user: user,
                  fetchUser: true,
                ),
              ),
            );
          },
        ),
        CupertinoButton(
          padding: const EdgeInsets.all(8),
          onPressed: canViewMedia
              ? () {
                  final media = MediaModel(
                    extraType: activity.extraType,
                    grandparentRatingKey: activity.grandparentRatingKey,
                    grandparentTitle: activity.grandparentTitle,
                    imageUri: posterUri,
                    live: activity.live,
                    mediaIndex: activity.mediaIndex,
                    mediaType: activity.mediaType,
                    parentMediaIndex: activity.parentMediaIndex,
                    parentRatingKey: activity.parentRatingKey,
                    parentTitle: activity.parentTitle,
                    ratingKey: activity.ratingKey,
                    title: activity.title,
                    year: activity.year,
                  );

                  Navigator.of(context).push(
                    CupertinoPageRoute(
                      builder: (context) => CupertinoStyleMediaPage(
                        server: widget.server,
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
        if (widget.server.plexPass == true && activity.mediaType != MediaType.photo)
          CupertinoButton(
            padding: const EdgeInsets.all(8),
            child: const Icon(
              CupertinoIcons.xmark_circle_fill,
              color: CupertinoColors.destructiveRed,
            ),
            onPressed: () async {
              final TextEditingController controller = TextEditingController();

              final bool? confirm = await showCupertinoModalPopup(
                context: context,
                builder: (context) => CupertinoStyleTerminateStreamBottomSheet(
                  activity: activity,
                  controller: controller,
                ),
              );

              // The page pops itself when the session leaves the activity list, so
              // this State can be unmounted while the sheet is dismissing. `context`
              // here is State.context, which throws once unmounted.
              if (!mounted) return;

              if (confirm == true) {
                context.read<TerminateStreamBloc>().add(
                  TerminateStreamStarted(
                    server: widget.server,
                    sessionId: activity.sessionId,
                    sessionKey: activity.sessionKey,
                    message: controller.text,
                  ),
                );
              }
            },
          ),
      ],
    );
  }
}
