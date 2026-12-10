import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/pages/material/material_style_status_page.dart';
import '../../../../../core/types/bloc_status.dart';
import '../../../../../core/types/media_type.dart';
import '../../../../../core/types/section_type.dart';
import '../../../../../core/widgets/material/material_style_page_body.dart';
import '../../../../../core/widgets/material/material_style_refresh_indicator.dart';
import '../../../../../translations/locale_keys.g.dart';
import '../../../../media/data/models/media_model.dart';
import '../../../../media/presentation/pages/material/material_style_media_page.dart';
import '../../../../media/presentation/widgets/material/material_style_media_list_poster.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../data/models/library_table_model.dart';
import '../../bloc/library_media_bloc.dart';

class MaterialStyleLibraryDetailsMediaTab extends StatefulWidget {
  final ServerModel server;
  final LibraryTableModel libraryTableModel;

  const MaterialStyleLibraryDetailsMediaTab({
    super.key,
    required this.server,
    required this.libraryTableModel,
  });

  @override
  State<MaterialStyleLibraryDetailsMediaTab> createState() => _MaterialStyleLibraryDetailsMediaTabState();
}

class _MaterialStyleLibraryDetailsMediaTabState extends State<MaterialStyleLibraryDetailsMediaTab> {
  final ScrollController scrollController = ScrollController();
  late SettingsBloc _settingsBloc;
  late bool _libraryMediaFullRefresh;

  @override
  void initState() {
    super.initState();

    _settingsBloc = context.read<SettingsBloc>();
    final settingsState = _settingsBloc.state as SettingsSuccess;

    _libraryMediaFullRefresh = settingsState.appSettings.libraryMediaFullRefresh;
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    final double screenWidth = MediaQuery.of(context).size.width;

    return BlocBuilder<LibraryMediaBloc, LibraryMediaState>(
      builder: (context, state) {
        return MaterialStyleRefreshIndicator(
          loading: state.status == BlocStatus.initial,
          empty: state.libraryItems.isEmpty,
          onRefresh: () {
            context.read<LibraryMediaBloc>().add(
              LibraryMediaFetched(
                server: widget.server,
                sectionId: widget.libraryTableModel.sectionId!,
                refresh: true,
                fullRefresh: _libraryMediaFullRefresh,
              ),
            );

            if (_libraryMediaFullRefresh) {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                    LocaleKeys.library_media_full_refresh_snackbar_message,
                  ).tr(),
                  action: SnackBarAction(
                    label: LocaleKeys.learn_more_title.tr(),
                    onPressed: () async {
                      await launchUrlString(
                        mode: LaunchMode.externalApplication,
                        'https://github.com/Tautulli/Tautulli-Remote/wiki/Features#refreshing-a-library',
                      );
                    },
                  ),
                ),
              );
            }

            return Future.value();
          },
          child: MaterialStylePageBody(
            child: Builder(
              builder: (context) {
                if (state.status == BlocStatus.failure) {
                  return MaterialStyleStatusPage(
                    scrollable: true,
                    message: state.message ?? LocaleKeys.error_message_generic.tr(),
                    suggestion: state.suggestion,
                  );
                }

                return MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: RawScrollbar(
                    controller: scrollController,
                    interactive: true,
                    thumbColor: Theme.of(context).colorScheme.onSurface,
                    thickness: 8,
                    radius: const Radius.circular(4),
                    minThumbLength: 48,
                    timeToFade: const Duration(seconds: 1),
                    child: GridView.count(
                      padding: EdgeInsets.fromLTRB(8, 0, 8, MediaQuery.paddingOf(context).bottom),
                      controller: scrollController,
                      // Bouncing physics let a drag on the thumb scroll far past the ends.
                      physics: const ClampingScrollPhysics(),
                      crossAxisCount: screenWidth > 1000
                          ? 9
                          : screenWidth > 580
                          ? 6
                          : 3,
                      childAspectRatio:
                          [
                            SectionType.artist,
                            SectionType.playlist,
                            SectionType.photo,
                          ].contains(widget.libraryTableModel.sectionType)
                          ? 1
                          : 2 / 3,
                      children: state.libraryItems
                          .map(
                            (item) => Padding(
                              padding: const EdgeInsets.all(4),
                              child: MaterialStyleMediaListPoster(
                                mediaType: item.mediaType,
                                title: item.title,
                                posterUri: item.posterUri,
                                onTap: () async {
                                  final media = MediaModel(
                                    grandparentRatingKey: item.grandparentRatingKey,
                                    // grandparentTitle: item.grandparentTitle,
                                    imageUri: item.posterUri,
                                    // live: item.live,
                                    mediaIndex: item.mediaIndex,
                                    mediaType: item.mediaType,
                                    parentMediaIndex: item.parentMediaIndex,
                                    parentRatingKey: item.parentRatingKey,
                                    parentTitle: widget.libraryTableModel.sectionName,
                                    ratingKey: item.ratingKey,
                                    title: item.title,
                                    year: item.year,
                                  );

                                  if (item.mediaType == MediaType.photoAlbum) {
                                    await Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => MaterialStyleMediaPage(
                                          server: widget.server,
                                          media: media,
                                          disableAncestryNavigation: true,
                                        ),
                                      ),
                                    );
                                  } else {
                                    await Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => MaterialStyleMediaPage(
                                          server: widget.server,
                                          media: media,
                                          disableAncestryNavigation: true,
                                          disableAppBarActions: item.mediaType == MediaType.photo,
                                        ),
                                      ),
                                    );
                                  }
                                },
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
