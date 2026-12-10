import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../widgets/base/sensitive_text.dart';
import '../../helpers/theme_helper.dart';

const double _panelRadius = 16;

class MaterialStyleTabbedIconDetailsPage extends StatelessWidget {
  final bool sensitive;
  final List<Widget>? appBarActions;
  final Widget Function(double meshHeight)? backgroundBuilder;
  final Widget? icon;
  final String title;
  final Widget subtitle;
  final List<Widget> tabs;
  final List<Widget> tabChildren;

  const MaterialStyleTabbedIconDetailsPage({
    super.key,
    this.sensitive = false,
    this.appBarActions,
    this.backgroundBuilder,
    this.icon,
    required this.title,
    required this.subtitle,
    required this.tabs,
    required this.tabChildren,
  });

  @override
  Widget build(BuildContext context) {
    final EdgeInsets padding = MediaQuery.paddingOf(context);
    final double topAreaHeight = padding.top + kToolbarHeight + 4;
    final double panelTop = topAreaHeight + 30;
    // Reaches under the panel's rounded corners.
    final double backgroundHeight = panelTop + _panelRadius;
    final bool hasSideInset = padding.left > 0 || padding.right > 0;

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
                          constraints: const BoxConstraints(minHeight: 60),
                          alignment: Alignment.bottomLeft,
                          padding: const EdgeInsets.only(left: 8 + 80 + 8, right: 8, bottom: 15),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: const TextStyle(
                                  fontSize: 18,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ).sensitive(enabled: sensitive),
                              subtitle,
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
          //* Icon
          Positioned(
            left: 8 + padding.left,
            top: topAreaHeight,
            child: icon ?? const SizedBox(),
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
  }
}
