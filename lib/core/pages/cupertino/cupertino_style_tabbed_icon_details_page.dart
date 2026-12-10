import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../helpers/theme_helper.dart';
import '../../overrides/cupertino/nav_bar_override.dart' as nav;
import '../../widgets/base/sensitive_text.dart';

class CupertinoStyleTabbedIconDetailsPage extends StatefulWidget {
  final String? previousPageTitle;
  final Widget? navBarActions;
  final bool sensitive;
  final Widget Function(double meshHeight)? backgroundBuilder;
  final Widget? icon;
  final String title;
  final Widget subtitle;
  final Map<int, Widget> segments;
  final List<Widget> segmentChildren;

  const CupertinoStyleTabbedIconDetailsPage({
    super.key,
    this.previousPageTitle,
    this.navBarActions,
    this.sensitive = false,
    this.backgroundBuilder,
    this.icon,
    required this.title,
    required this.subtitle,
    required this.segments,
    required this.segmentChildren,
  });

  @override
  State<CupertinoStyleTabbedIconDetailsPage> createState() => _CupertinoStyleTabbedIconDetailsPageState();
}

class _CupertinoStyleTabbedIconDetailsPageState extends State<CupertinoStyleTabbedIconDetailsPage> {
  final PageController _pageController = PageController();
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final EdgeInsets padding = MediaQuery.paddingOf(context);
    final double topAreaHeight = padding.top + kMinInteractiveDimensionCupertino + 10;
    final double backgroundHeight = topAreaHeight + 35;
    final bool hasSideInset = padding.left > 0 || padding.right > 0;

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
                        Padding(
                          padding: const EdgeInsets.only(left: 8 + 80 + 8, right: 8 + 80 + 8, top: 4),
                          //* User Info
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(widget.title).sensitive(enabled: widget.sensitive),
                              widget.subtitle,
                            ],
                          ),
                        ),
                        const Gap(12),
                        //* User Details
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
          //* Icon
          Positioned(
            left: 8 + MediaQuery.paddingOf(context).left,
            top: topAreaHeight,
            child: widget.icon ?? const SizedBox(),
          ),
        ],
      ),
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
