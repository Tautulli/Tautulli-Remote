import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../types/media_type.dart';
import '../../types/playback_state.dart';
import '../base/image_gradient_background.dart';
import '../../../features/settings/data/models/custom_header_model.dart';
import '../../../features/settings/presentation/bloc/settings_bloc.dart';
import 'material_style_poster.dart';
import '../../helpers/theme_helper.dart';

const double _panelRadius = 16;

class MaterialStylePosterDetailsPage extends StatelessWidget {
  final String itemTitle;
  final String? itemSubtitle;
  final String? itemDetail;
  final Uri? posterUri;
  final MediaType? mediaType;
  final PlaybackState? activityState;
  final List<Widget> appBarActions;
  final Widget? header;
  final Widget body;
  final double bodyTopPadding;

  const MaterialStylePosterDetailsPage({
    super.key,
    required this.itemTitle,
    this.itemSubtitle,
    this.itemDetail,
    this.posterUri,
    this.mediaType,
    this.activityState,
    required this.appBarActions,
    this.header,
    required this.body,
    this.bodyTopPadding = 8,
  });

  @override
  Widget build(BuildContext context) {
    final EdgeInsets padding = MediaQuery.paddingOf(context);
    final double topAreaHeight = padding.top + kToolbarHeight + 4;
    final double panelTop = topAreaHeight + 60;
    // Reaches under the panel's rounded corners.
    final double backgroundHeight = panelTop + _panelRadius;
    final bool hasSideInset = padding.left > 0 || padding.right > 0;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: appBarActions,
      ),
      body: Stack(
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
                    color: ThemeHelper.detailsBackgroundColor(Theme.of(context).colorScheme.surface),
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
              SizedBox(height: panelTop),
              Expanded(
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(_panelRadius)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        //* Item Info
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final TextStyle textStyle = DefaultTextStyle.of(context).style;
                            final tpItemTitle = TextPainter(
                              text: TextSpan(text: itemTitle, style: textStyle.copyWith(fontSize: 18)),
                              maxLines: 1,
                              textDirection: Directionality.of(context),
                              textScaler: MediaQuery.textScalerOf(context),
                            );
                            final tpItemSubtitle = TextPainter(
                              text: TextSpan(text: itemSubtitle ?? '', style: textStyle),
                              maxLines: 1,
                              textDirection: Directionality.of(context),
                              textScaler: MediaQuery.textScalerOf(context),
                            );
                            final double textWidth = constraints.maxWidth - 127;
                            tpItemTitle.layout(maxWidth: textWidth);
                            tpItemSubtitle.layout(maxWidth: textWidth);

                            return Container(
                              constraints: const BoxConstraints(minHeight: 100),
                              padding: const EdgeInsets.only(left: 8 + 100 + 8, right: 8, top: 3, bottom: 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    itemTitle,
                                    style: const TextStyle(fontSize: 18),
                                    maxLines: tpItemTitle.didExceedMaxLines && tpItemSubtitle.didExceedMaxLines ? 1 : 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (itemSubtitle != null)
                                    Text(
                                      itemSubtitle!,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  if (itemDetail != null)
                                    Text(
                                      itemDetail!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                        ?header,
                        //* Body
                        Expanded(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.fromLTRB(8, bodyTopPadding, 8, padding.bottom),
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
              child: MaterialStylePoster(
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
