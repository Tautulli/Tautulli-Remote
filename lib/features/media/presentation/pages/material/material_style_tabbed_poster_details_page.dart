import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/base/sensitive_text.dart';
import '../../../../../core/widgets/material/material_style_poster.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';

const double _expandedHeight = 266;

class MaterialStyleTabbedPosterDetailsPage extends StatefulWidget {
  final bool sensitive;
  final Widget? background;
  final List<Widget>? appBarActions;
  final MaterialStylePoster? poster;
  final String? pageTitle;
  final String? itemTitle;
  final String? itemSubtitle;
  final String? itemDetail;
  final List<Widget> tabs;
  final List<Widget> tabChildren;

  const MaterialStyleTabbedPosterDetailsPage({
    super.key,
    this.sensitive = false,
    this.background,
    this.appBarActions,
    this.poster,
    required this.pageTitle,
    required this.itemTitle,
    this.itemSubtitle,
    this.itemDetail,
    required this.tabs,
    required this.tabChildren,
  });

  @override
  State<MaterialStyleTabbedPosterDetailsPage> createState() => _MediaSliverTabbedDetailsStatePage();
}

class _MediaSliverTabbedDetailsStatePage extends State<MaterialStyleTabbedPosterDetailsPage> {
  final ScrollController _scrollController = ScrollController();
  double titleOpacity = 0;
  double radius = 16;
  double detailsOpacity = 1;
  double backgroundCoverOpacity = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final TextStyle textStyle = DefaultTextStyle.of(context).style;
        final tpItemTitle = TextPainter(
          text: TextSpan(text: widget.itemTitle ?? '', style: textStyle.copyWith(fontSize: 18)),
          maxLines: 1,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        );
        final tpItemSubtitle = TextPainter(
          text: TextSpan(text: widget.itemSubtitle ?? '', style: textStyle),
          maxLines: 1,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        );
        final double textWidth = constraints.maxWidth - 127 - MediaQuery.paddingOf(context).horizontal;
        tpItemTitle.layout(maxWidth: textWidth);
        tpItemSubtitle.layout(maxWidth: textWidth);

        return DefaultTabController(
          length: widget.tabs.length,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
            ),
            child: NestedScrollView(
              controller: _scrollController,
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  SliverOverlapAbsorber(
                    handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
                    sliver: SliverAppBar(
                      pinned: true,
                      expandedHeight: _expandedHeight,
                      title: Opacity(
                        opacity: titleOpacity,
                        child: Text(
                          widget.pageTitle ?? '',
                        ).sensitive(enabled: widget.sensitive),
                      ),
                      actions: widget.appBarActions,
                      flexibleSpace: FlexibleSpaceBar(
                        collapseMode: CollapseMode.pin,
                        background: Column(
                          children: [
                            Expanded(
                              child: BlocBuilder<SettingsBloc, SettingsState>(
                                builder: (context, state) {
                                  state as SettingsSuccess;

                                  return Stack(
                                    children: [
                                      Positioned.fill(
                                        child: !state.appSettings.disableImageBackgrounds
                                            ? widget.background ??
                                                  DecoratedBox(
                                                    position: DecorationPosition.foreground,
                                                    decoration: BoxDecoration(
                                                      color: Colors.black.withValues(alpha: 0.2),
                                                    ),
                                                  )
                                            : const SizedBox.shrink(),
                                      ),
                                      // Covers the thin line between top of TabBar and the background color
                                      Positioned(
                                        bottom: 0,
                                        child: Container(
                                          height: 5,
                                          width: MediaQuery.of(context).size.width,
                                          color: Theme.of(context).colorScheme.surface,
                                        ),
                                      ),
                                      Positioned.fill(
                                        child: Opacity(
                                          opacity: backgroundCoverOpacity,
                                          child: DecoratedBox(
                                            position: DecorationPosition.foreground,
                                            decoration: BoxDecoration(
                                              color: Theme.of(context).colorScheme.surface,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 0,
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(radius),
                                            topRight: Radius.circular(radius),
                                          ),
                                          child: Container(
                                            height: 100,
                                            width: MediaQuery.of(context).size.width,
                                            decoration: BoxDecoration(
                                              color: Theme.of(context).colorScheme.surface,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        left: 8 + MediaQuery.paddingOf(context).left,
                                        bottom: 10,
                                        child: Opacity(
                                          opacity: detailsOpacity,
                                          child: SizedBox(
                                            height: 150,
                                            child: widget.poster,
                                          ),
                                        ),
                                      ),
                                      Positioned.fill(
                                        child: LayoutBuilder(
                                          builder: (context, constraints) {
                                            return Padding(
                                              padding: EdgeInsets.only(
                                                top: constraints.maxHeight - 97,
                                                left: 116 + MediaQuery.paddingOf(context).left,
                                                right: 8 + MediaQuery.paddingOf(context).right,
                                              ),
                                              child: Opacity(
                                                opacity: detailsOpacity,
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      widget.itemTitle ?? '',
                                                      style: const TextStyle(
                                                        fontSize: 18,
                                                      ),
                                                      maxLines:
                                                          tpItemTitle.didExceedMaxLines &&
                                                              tpItemSubtitle.didExceedMaxLines
                                                          ? 1
                                                          : 2,
                                                      overflow: TextOverflow.ellipsis,
                                                    ).sensitive(enabled: widget.sensitive),
                                                    if (widget.itemSubtitle != null)
                                                      Text(
                                                        widget.itemSubtitle!,
                                                        maxLines: 2,
                                                      ),
                                                    if (widget.itemDetail != null)
                                                      Text(
                                                        widget.itemDetail!,
                                                        maxLines:
                                                            tpItemTitle.didExceedMaxLines ||
                                                                tpItemSubtitle.didExceedMaxLines
                                                            ? 1
                                                            : 2,
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                            Container(
                              height: 46,
                              color: Theme.of(context).colorScheme.surface,
                            ),
                          ],
                        ),
                      ),
                      bottom: TabBar(
                        overlayColor: WidgetStateProperty.resolveWith(
                          (states) {
                            if (states.contains(WidgetState.pressed)) {
                              return Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.12);
                            }
                            return null;
                          },
                        ),
                        labelColor: Theme.of(context).colorScheme.onSurface,
                        labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                        tabs: widget.tabs,
                      ),
                    ),
                  ),
                ];
              },
              body: TabBarView(
                children: widget.tabChildren.indexed.map(
                  (entry) {
                    final (index, tabSliver) = entry;
                    return MediaQuery.removePadding(
                      context: context,
                      removeTop: true,
                      child: Builder(
                        // Keyed by index, not the child instance: callers build new instances on every
                        // rebuild, so an identity key would recreate each tab and its scroll position.
                        key: PageStorageKey(index),
                        builder: (context) {
                          return DecoratedBox(
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                            ),
                            child: Padding(
                              padding: EdgeInsets.only(
                                top: NestedScrollView.sliverOverlapAbsorberHandleFor(
                                  context,
                                ).layoutExtent!,
                              ),
                              child: tabSliver,
                            ),
                          );
                        },
                      ),
                    );
                  },
                ).toList(),
              ),
            ),
          ),
        );
      },
    );
  }

  void _onScroll() {
    double progress = (_scrollController.offset) / (_expandedHeight - 46 - kToolbarHeight);
    double progressDelayed = (_scrollController.offset - 50) / (_expandedHeight - 50 - kToolbarHeight - 50);

    // Using modified easeOutCubic calculation from https://easings.net/#easeOutCubic
    if (progress <= 1) {
      setState(() {
        radius = pow(1 - progress, 3).toDouble() * 16;
      });
    }

    // Using modified easeOutCubic calculation from https://easings.net/#easeOutCubic
    if (progress <= 0 && detailsOpacity != 1) {
      setState(() {
        detailsOpacity = 1;
      });
    } else if (progress > 0 && progress <= 1) {
      setState(() {
        detailsOpacity = pow(1 - progress, 3).toDouble();
      });
    } else if (progress > 1 && detailsOpacity != 0) {
      setState(() {
        detailsOpacity = 0;
      });
    }

    // Using easeOutSine calculation from https://easings.net/#easeOutSine
    if (progress <= 0 && backgroundCoverOpacity != 0) {
      setState(() {
        backgroundCoverOpacity = 0;
      });
    } else if (progress > 0 && progress <= 1) {
      setState(() {
        backgroundCoverOpacity = sin((progress * pi) / 2);
      });
    } else if (progress > 1 && backgroundCoverOpacity != 0) {
      setState(() {
        backgroundCoverOpacity = 1;
      });
    }

    // Using easeInQuad calculation from https://easings.net/#easeInQuad
    if (progressDelayed <= 0 && titleOpacity != 0) {
      setState(() {
        titleOpacity = 0;
      });
    } else if (progressDelayed > 0 && progressDelayed <= 1) {
      setState(() {
        titleOpacity = progressDelayed * progressDelayed;
      });
    } else if (progressDelayed > 1 && titleOpacity != 1) {
      setState(() {
        titleOpacity = 1;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }
}
