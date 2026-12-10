import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/base/sensitive_text.dart';
import '../../../../../core/widgets/material/material_style_poster.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../../../core/helpers/theme_helper.dart';

const double _panelRadius = 16;

class MaterialStyleTabbedPosterDetailsPage extends StatelessWidget {
  final bool sensitive;
  final Widget Function(double meshHeight)? backgroundBuilder;
  final List<Widget>? appBarActions;
  final MaterialStylePoster? poster;
  final String? itemTitle;
  final String? itemSubtitle;
  final String? itemDetail;
  final List<Widget> tabs;
  final List<Widget> tabChildren;

  const MaterialStyleTabbedPosterDetailsPage({
    super.key,
    this.sensitive = false,
    this.backgroundBuilder,
    this.appBarActions,
    this.poster,
    required this.itemTitle,
    this.itemSubtitle,
    this.itemDetail,
    required this.tabs,
    required this.tabChildren,
  });

  @override
  Widget build(BuildContext context) {
    final EdgeInsets padding = MediaQuery.paddingOf(context);
    final double topAreaHeight = padding.top + kToolbarHeight + 4;
    final double panelTop = topAreaHeight + 60;
    // Reaches under the panel's rounded corners.
    final double backgroundHeight = panelTop + _panelRadius;
    final bool hasSideInset = padding.left > 0 || padding.right > 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final TextStyle textStyle = DefaultTextStyle.of(context).style;
        final tpItemTitle = TextPainter(
          text: TextSpan(text: itemTitle ?? '', style: textStyle.copyWith(fontSize: 18)),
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
        final double textWidth = constraints.maxWidth - 127 - padding.horizontal;
        tpItemTitle.layout(maxWidth: textWidth);
        tpItemSubtitle.layout(maxWidth: textWidth);

        return DefaultTabController(
          length: tabs.length,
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
                  builder: (context, state) {
                    state as SettingsSuccess;

                    return ClipRect(
                      child: ColoredBox(
                        color: ThemeHelper.detailsBackgroundColor(Theme.of(context).colorScheme.surface),
                        child: !state.appSettings.disableImageBackgrounds
                            ? backgroundBuilder?.call(backgroundHeight)
                            : null,
                      ),
                    );
                  },
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: panelTop),
                  Expanded(
                    child: SafeArea(
                      top: false,
                      bottom: false,
                      child: Material(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(_panelRadius)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            //* Item Info
                            Container(
                              constraints: const BoxConstraints(minHeight: 100),
                              padding: const EdgeInsets.only(left: 8 + 100 + 8, right: 8, top: 3),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    itemTitle ?? '',
                                    style: const TextStyle(
                                      fontSize: 18,
                                    ),
                                    maxLines: tpItemTitle.didExceedMaxLines && tpItemSubtitle.didExceedMaxLines ? 1 : 2,
                                    overflow: TextOverflow.ellipsis,
                                  ).sensitive(enabled: sensitive),
                                  if (itemSubtitle != null)
                                    Text(
                                      itemSubtitle!,
                                      maxLines: 2,
                                    ),
                                  if (itemDetail != null)
                                    Text(
                                      itemDetail!,
                                      maxLines: tpItemTitle.didExceedMaxLines || tpItemSubtitle.didExceedMaxLines
                                          ? 1
                                          : 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                ],
                              ),
                            ),
                            TabBar(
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
                              tabs: tabs,
                            ),
                            const Gap(8),
                            //* Tabs
                            Expanded(
                              child: MediaQuery.removePadding(
                                context: context,
                                removeTop: true,
                                removeLeft: true,
                                removeRight: true,
                                child: TabBarView(
                                  children: tabChildren.indexed.map(
                                    (entry) {
                                      final (index, tabChild) = entry;
                                      // Keyed by index, not the child instance: callers build new instances on every
                                      // rebuild, so an identity key would recreate each tab and its scroll position.
                                      return KeyedSubtree(
                                        key: PageStorageKey(index),
                                        child: tabChild,
                                      );
                                    },
                                  ).toList(),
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
                left: 8 + padding.left,
                top: topAreaHeight,
                child: SizedBox(
                  height: 150,
                  child: poster,
                ),
              ),
              Positioned(
                left: 0,
                top: 0,
                right: 0,
                child: AppBar(
                  backgroundColor: Colors.transparent,
                  actions: appBarActions,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
