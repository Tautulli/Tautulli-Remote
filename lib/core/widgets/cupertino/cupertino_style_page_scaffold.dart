import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import 'cupertino_style_fold_aware.dart';
import '../../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../device_layout/device_layout.dart';
import '../../device_layout/vertical_bar_actions.dart';
import '../../helpers/theme_helper.dart';
import '../../overrides/cupertino/nav_bar_override.dart' as nav;
import '../base/sensitive_text.dart';
import 'bottom_sheets/cupertino_style_server_select_bottom_sheet.dart';
import 'dialogs/cupertino_style_navigation_bar_back_button.dart';

class CupertinoStylePageScaffold extends StatefulWidget {
  final bool showServerSelect;
  final bool loading;
  final bool showBackButton;
  final String? previousPageTitle;
  final Widget? leading;
  final Widget middle;
  final Widget? trailing;
  final Widget child;
  final Future<void> Function()? onBeforePop;

  const CupertinoStylePageScaffold({
    super.key,
    this.showServerSelect = false,
    this.loading = false,
    this.showBackButton = true,
    this.previousPageTitle,
    this.leading,
    required this.middle,
    this.trailing,
    required this.child,
    this.onBeforePop,
  });

  @override
  State<CupertinoStylePageScaffold> createState() => _CupertinoStylePageScaffoldState();
}

class _CupertinoStylePageScaffoldState extends State<CupertinoStylePageScaffold> {
  VerticalBarActionsController? _verticalBarActions;
  bool _disposed = false;

  /// Whether this state has a back action published that it must be able to clear.
  bool _published = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = VerticalBarActionsScope.maybeOf(context);
    if (!identical(controller, _verticalBarActions)) {
      _clearBack();
      _verticalBarActions = controller;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _clearBack();
    super.dispose();
  }

  void _clearBack() {
    _verticalBarActions?.clear(this);
    _published = false;
  }

  // Mirrors CupertinoStyleNavigationBarBackButton: run onBeforePop, then pop if still mounted.
  Future<void> _handleBack() async {
    await widget.onBeforePop?.call();
    if (!mounted) return;
    // Hide the rail button right away instead of waiting for the route change to rebuild.
    _clearBack();
    Navigator.of(context).pop();
  }

  void _syncVerticalBarBack() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_disposed || !mounted) return;
      final controller = _verticalBarActions;
      if (controller == null) return;
      final bool backInRail =
          widget.showBackButton &&
          DeviceLayout.of(context).hasVerticalBar &&
          VerticalBarActionsScope.maybeOf(context)?.detached == false;
      final bool visible = ModalRoute.of(context)?.isCurrent == true && TickerMode.valuesOf(context).enabled;
      if (visible && backInRail) {
        controller.publishBack(this, _handleBack);
        _published = true;
      } else {
        _clearBack();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool backInRail =
        widget.showBackButton &&
        DeviceLayout.of(context).hasVerticalBar &&
        VerticalBarActionsScope.maybeOf(context)?.detached == false;
    // Both lookups register rebuild dependencies; the callback re-reads them when it runs.
    ModalRoute.of(context);
    TickerMode.valuesOf(context);
    // A page that never had a vertical bar has nothing to publish or clear, so it skips the frame callback.
    if (DeviceLayout.of(context).hasVerticalBar || _published) _syncVerticalBarBack();

    return CupertinoPageScaffold(
      navigationBar: nav.CupertinoNavigationBar(
        padding: const EdgeInsetsDirectional.only(end: 16),
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.showBackButton && !backInRail)
              BlocBuilder<SettingsBloc, SettingsState>(
                builder: (context, state) {
                  state as SettingsSuccess;

                  return CupertinoStyleNavigationBarBackButton(
                    previousPageTitle: state.serverList.length > 1 && widget.showServerSelect
                        ? null
                        : widget.previousPageTitle,
                    onBeforePop: widget.onBeforePop,
                  );
                },
              ),
            if (widget.showServerSelect)
              BlocBuilder<SettingsBloc, SettingsState>(
                builder: (context, state) {
                  if (state is SettingsSuccess && state.serverList.length > 1) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CupertinoButton(
                          padding: EdgeInsets.only(
                            left: widget.showBackButton && !backInRail ? 0 : 16,
                            right: 16,
                          ),
                          child: Row(
                            children: [
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 80),
                                child: Text(
                                  state.appSettings.activeServer.plexName.sensitive(context, length: 8),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: ThemeHelper.cupertinoNavigationBarItemColor,
                                  ),
                                ),
                              ),
                              const Gap(4),
                              const Icon(
                                CupertinoIcons.chevron_down,
                                size: 18,
                                color: ThemeHelper.cupertinoNavigationBarItemColor,
                              ),
                            ],
                          ),
                          onPressed: () => showCupertinoStylePopup(
                            context: context,
                            builder: (context) => CupertinoStyleServerSelectBottomSheet(
                              activeServer: state.appSettings.activeServer,
                              servers: state.serverList,
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  return const Gap(8);
                },
              ),
            const Gap(8),
            if (widget.loading) const CupertinoActivityIndicator(),
            if (widget.showBackButton == false) ?widget.leading,
          ],
        ),
        middle: Semantics(headingLevel: 1, child: widget.middle),
        trailing: widget.trailing,
      ),
      child: SafeArea(
        bottom: false,
        child: widget.child,
      ),
    );
  }
}
