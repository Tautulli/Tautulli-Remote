import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../features/settings/data/models/custom_header_model.dart';
import '../../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../helpers/theme_helper.dart';
import '../../overrides/cupertino/nav_bar_override.dart' as nav;
import '../../types/media_type.dart';
import '../../types/playback_state.dart';
import '../base/image_gradient_background.dart';
import 'cupertino_style_poster.dart';

class CupertinoStylePosterDetailsPage extends StatelessWidget {
  final Uri? posterUri;
  final MediaType? mediaType;
  final PlaybackState? activityState;
  final String? previousPageTitle;
  final List<Widget> navBarActions;
  final Widget info;
  final Widget? header;
  final Widget body;

  const CupertinoStylePosterDetailsPage({
    super.key,
    this.posterUri,
    this.mediaType,
    this.activityState,
    this.previousPageTitle,
    required this.navBarActions,
    required this.info,
    this.header,
    required this.body,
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
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: navBarActions,
        ),
      ),
      child: Stack(
        children: [
          //* Background
          Positioned(
            left: 0,
            top: 0,
            right: 0,
            height: hasSideInset ? null : backgroundHeight,
            bottom: hasSideInset ? 0 : null,
            child: BlocBuilder<SettingsBloc, SettingsState>(
              builder: (context, settingsState) {
                settingsState as SettingsSuccess;

                return ClipRect(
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
                );
              },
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
                        //* Item Info
                        Container(
                          constraints: const BoxConstraints(minHeight: 107),
                          padding: const EdgeInsets.only(left: 8 + 100 + 8, right: 8, top: 4),
                          child: info,
                        ),
                        ?header,
                        //* Body
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.fromLTRB(8, 0, 8, padding.bottom),
                            child: body,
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
            left: 8 + padding.left,
            top: topAreaHeight,
            child: SizedBox(
              height: 150,
              child: CupertinoStylePoster(
                mediaType: mediaType,
                uri: posterUri,
                activityState: activityState,
                opaqueBackground: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
