import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../../../../../core/helpers/theme_helper.dart';
import '../../../../../core/overrides/cupertino/nav_bar_override.dart' as nav;
import '../../../../../core/widgets/base/sensitive_text.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_poster.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';

class CupertinoStyleTabbedPosterDetailsPage extends StatefulWidget {
  final String? previousPageTitle;
  final bool sensitive;
  final Widget Function(double meshHeight)? backgroundBuilder;
  final Widget? navBarActions;
  final CupertinoStylePoster? poster;
  final String? itemTitle;
  final String? itemSubtitle;
  final String? itemDetail;
  final Map<int, Widget> segments;
  final List<Widget> segmentChildren;

  const CupertinoStyleTabbedPosterDetailsPage({
    super.key,
    this.previousPageTitle,
    this.sensitive = false,
    this.backgroundBuilder,
    this.navBarActions,
    this.poster,
    required this.itemTitle,
    this.itemSubtitle,
    this.itemDetail,
    required this.segments,
    required this.segmentChildren,
  });

  @override
  State<CupertinoStyleTabbedPosterDetailsPage> createState() => _CupertinoStyleTabbedPosterDetailsPageState();
}

class _CupertinoStyleTabbedPosterDetailsPageState extends State<CupertinoStyleTabbedPosterDetailsPage> {
  final PageController _pageController = PageController();
  int _selectedIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final EdgeInsets padding = MediaQuery.paddingOf(context);
    final double topAreaHeight = padding.top + kMinInteractiveDimensionCupertino + 10;
    final double backgroundHeight = topAreaHeight + 60;
    final bool hasSideInset = padding.left > 0 || padding.right > 0;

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

        return CupertinoPageScaffold(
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
            trailing: widget.navBarActions,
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
                  builder: (context, state) {
                    state as SettingsSuccess;

                    return ClipRect(
                      child: ColoredBox(
                        color: CupertinoTheme.of(context).scaffoldBackgroundColor,
                        child: !state.appSettings.disableImageBackgrounds
                            ? widget.backgroundBuilder?.call(backgroundHeight)
                            : DecoratedBox(
                                position: DecorationPosition.foreground,
                                decoration: BoxDecoration(
                                  color: CupertinoColors.black.withValues(alpha: 0.2),
                                ),
                              ),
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
                            Container(
                              constraints: const BoxConstraints(minHeight: 97),
                              padding: const EdgeInsets.only(left: 8 + 100 + 8, right: 8, top: 4),
                              //* Item Info
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.itemTitle ?? '',
                                    style: const TextStyle(
                                      fontSize: 18,
                                    ),
                                    maxLines: tpItemTitle.didExceedMaxLines && tpItemSubtitle.didExceedMaxLines ? 1 : 2,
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
                                      maxLines: tpItemTitle.didExceedMaxLines || tpItemSubtitle.didExceedMaxLines
                                          ? 1
                                          : 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                ],
                              ),
                            ),
                            //* Item Details
                            if (widget.segments.keys.length >= 2)
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: Center(
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: CupertinoSlidingSegmentedControl(
                                      groupValue: _selectedIndex,
                                      onValueChanged: _onSegmentChanged,
                                      children: widget.segments,
                                    ),
                                  ),
                                ),
                              ),
                            if (widget.segments.keys.length >= 2) const Gap(8),
                            Expanded(
                              // PageView starts partway down the screen inside the SafeArea, so remove all padding to keep the scrollbar from offsetting for it.
                              child: MediaQuery.removePadding(
                                context: context,
                                removeTop: true,
                                removeBottom: true,
                                removeLeft: true,
                                removeRight: true,
                                child: PageView(
                                  physics: const NeverScrollableScrollPhysics(),
                                  controller: _pageController,
                                  children: widget.segmentChildren,
                                ),
                              ),
                            ),
                            // Leaves space for the tab bar and below
                            SizedBox(
                              height: MediaQuery.paddingOf(context).bottom,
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
                  child: widget.poster,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _onSegmentChanged(int? value) {
    if (value == null) return;

    setState(() {
      _selectedIndex = value;
    });

    _pageController.animateToPage(
      value,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }
}
