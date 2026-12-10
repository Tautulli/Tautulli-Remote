import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/pages/cupertino/cupertino_style_status_page.dart';
import '../../../../../core/types/bloc_status.dart';
import '../../../../../core/types/media_type.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_refresh_page.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_sliver_fill_remaining.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../bloc/children_metadata_bloc.dart';
import '../../pages/cupertino/cupertino_style_media_page.dart';
import 'cupertino_style_media_list_poster.dart';
import 'cupertino_style_media_list_thumbnail.dart';
import 'cupertino_style_media_list_track.dart';
import '../../../../../translations/locale_keys.g.dart';

class CupertinoStyleMediaChildrenTab extends StatefulWidget {
  final ServerModel server;
  final int ratingKey;
  final MediaType mediaType;
  final Uri? parentPosterUri;

  const CupertinoStyleMediaChildrenTab({
    super.key,
    required this.server,
    required this.ratingKey,
    required this.mediaType,
    required this.parentPosterUri,
  });

  @override
  State<CupertinoStyleMediaChildrenTab> createState() => _CupertinoStyleMediaChildrenTabState();
}

class _CupertinoStyleMediaChildrenTabState extends State<CupertinoStyleMediaChildrenTab> {
  final ScrollController _scrollController = ScrollController();
  Completer<void> _refreshCompleter = Completer<void>();
  late ChildrenMetadataBloc _childrenMetadataBloc;

  @override
  void initState() {
    super.initState();

    _childrenMetadataBloc = context.read<ChildrenMetadataBloc>();
  }

  @override
  void dispose() {
    if (!_refreshCompleter.isCompleted) _refreshCompleter.complete();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    final double screenWidth = MediaQuery.of(context).size.width;

    late int crossAxistCount;

    if (widget.mediaType == MediaType.season) {
      if (screenWidth > 1000) {
        crossAxistCount = 6;
      } else if (screenWidth > 580) {
        crossAxistCount = 4;
      } else {
        crossAxistCount = 2;
      }
    } else {
      if (screenWidth > 1000) {
        crossAxistCount = 9;
      } else if (screenWidth > 580) {
        crossAxistCount = 6;
      } else {
        crossAxistCount = 3;
      }
    }

    return CupertinoScrollbar(
      controller: _scrollController,
      child: CupertinoStyleRefreshPage(
        scrollController: _scrollController,
        onRefresh: () {
          _childrenMetadataBloc.add(
            ChildrenMetadataFetched(
              server: widget.server,
              ratingKey: widget.ratingKey,
              freshFetch: true,
            ),
          );

          return _refreshCompleter.future;
        },
        sliver: BlocConsumer<ChildrenMetadataBloc, ChildrenMetadataState>(
          listener: (context, state) {
            if (state.status != BlocStatus.initial) {
              _refreshCompleter.complete();
              _refreshCompleter = Completer();
            }
          },
          builder: (context, state) {
            return SliverPadding(
              padding: const EdgeInsetsGeometry.symmetric(horizontal: 8),
              sliver: BlocBuilder<SettingsBloc, SettingsState>(
                builder: (context, settingsState) {
                  settingsState as SettingsSuccess;

                  if (state.status == BlocStatus.initial && state.children == null) {
                    return const CupertinoStyleSliverFillRemaining(
                      child: Center(
                        child: CupertinoActivityIndicator(),
                      ),
                    );
                  }

                  if (state.status == BlocStatus.failure) {
                    return CupertinoStyleSliverFillRemaining(
                      child: CupertinoStyleStatusPage(
                        message: state.message ?? LocaleKeys.error_message_generic.tr(),
                        suggestion: state.suggestion,
                      ),
                    );
                  }

                  if (widget.mediaType == MediaType.album) {
                    return SliverList.separated(
                      itemCount: state.children?.length ?? 0,
                      separatorBuilder: (context, index) => const Gap(4),
                      itemBuilder: (context, index) {
                        final track = state.children?[index];

                        return CupertinoStyleMediaListTrack(
                          track: track!,
                          onTap: () async {
                            await Navigator.of(context).push(
                              CupertinoPageRoute(
                                builder: (context) => CupertinoStyleMediaPage(
                                  server: widget.server,
                                  disableAncestryNavigation: true,
                                  media: track,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  }

                  return SliverLayoutBuilder(
                    builder: (context, constraints) => SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxistCount,
                        crossAxisSpacing: 0,
                        mainAxisSpacing: 0,
                        mainAxisExtent: _calculateCellHeight(constraints.crossAxisExtent, crossAxistCount),
                      ),
                      delegate: SliverChildBuilderDelegate(
                        childCount: state.children?.length,
                        (context, index) {
                          final item = state.children![index];

                          if (item.mediaType == MediaType.episode) {
                            return Padding(
                              padding: const EdgeInsetsGeometry.all(4),
                              child: CupertinoStyleMediaListThumbnail(
                                title: item.title,
                                mediaIndex: item.mediaIndex,
                                thumbUri: item.imageUri,
                                onTap: () async {
                                  await Navigator.of(context).push(
                                    CupertinoPageRoute(
                                      builder: (context) => CupertinoStyleMediaPage(
                                        server: widget.server,
                                        media: item,
                                        disableAncestryNavigation: true,
                                        parentPosterUri: widget.parentPosterUri,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          }

                          return Padding(
                            padding: const EdgeInsetsGeometry.all(4),
                            child: CupertinoStyleMediaListPoster(
                              mediaType: item.mediaType,
                              title: item.title,
                              year: item.year,
                              posterUri: item.imageUri,
                              onTap: () async {
                                if (item.mediaType == MediaType.photoAlbum) {
                                  await Navigator.of(context).push(
                                    CupertinoPageRoute(
                                      builder: (context) => CupertinoStyleMediaPage(
                                        server: widget.server,
                                        disableAncestryNavigation: true,
                                        media: item,
                                      ),
                                    ),
                                  );
                                } else {
                                  await Navigator.of(context).push(
                                    CupertinoPageRoute(
                                      builder: (context) => CupertinoStyleMediaPage(
                                        server: widget.server,
                                        disableAncestryNavigation: true,
                                        media: item,
                                      ),
                                    ),
                                  );
                                }
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  double _calculateCellHeight(double gridWidth, int crossAxisCount) {
    final double itemWidth = gridWidth / crossAxisCount;
    final bool isSquare = [
      MediaType.album,
      MediaType.artist,
      MediaType.photo,
      MediaType.photoAlbum,
      MediaType.track,
    ].contains(widget.mediaType);

    final double posterHeight = isSquare
        ? itemWidth
        : widget.mediaType == MediaType.season
        ? itemWidth * 2 / 3
        : itemWidth * 3 / 2;

    double textHeight = widget.mediaType == MediaType.season ? 50 : 28;

    return posterHeight + textHeight;
  }
}
