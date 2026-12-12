import 'dart:async';

import 'package:badges/badges.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:f_logs/model/flog/log.dart';
import 'package:f_logs/model/flog/log_level.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../../../../core/widgets/cupertino/cupertino_style_fold_aware.dart';
import '../../../../../core/helpers/logging_helper.dart';
import '../../../../../core/helpers/theme_helper.dart';
import '../../../../../core/pages/cupertino/cupertino_style_status_page.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_refresh_page.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_page_scaffold.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_sliver_fill_remaining.dart';
import '../../../../../dependency_injection.dart' as di;
import '../../../../../translations/locale_keys.g.dart';
import '../../bloc/logging_bloc.dart';
import '../../bloc/logging_export_bloc.dart';
import '../../widgets/cupertino/bottom_sheets/cupertino_style_logging_actions_bottom_sheet.dart';
import '../../widgets/cupertino/bottom_sheets/cupertino_style_logging_filter_bottom_sheet.dart';
import '../../widgets/cupertino/cupertino_style_logging_table.dart';

class CupertinoStyleLoggingPage extends StatelessWidget {
  final bool showBackButton;
  final String? previousPageTitle;

  const CupertinoStyleLoggingPage({
    super.key,
    this.showBackButton = true,
    this.previousPageTitle,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => di.sl<LoggingBloc>()..add(LoggingLoad()),
        ),
        BlocProvider(
          create: (context) => di.sl<LoggingExportBloc>(),
        ),
      ],
      child: CupertinoStyleLoggingView(
        showBackButton: showBackButton,
        previousPageTitle: previousPageTitle,
      ),
    );
  }
}

class CupertinoStyleLoggingView extends StatefulWidget {
  final bool showBackButton;
  final String? previousPageTitle;

  const CupertinoStyleLoggingView({
    super.key,
    required this.showBackButton,
    this.previousPageTitle,
  });

  @override
  State<CupertinoStyleLoggingView> createState() => _CupertinoStyleLoggingViewState();
}

class _CupertinoStyleLoggingViewState extends State<CupertinoStyleLoggingView> {
  late Completer<void> _refreshCompleter;

  @override
  void initState() {
    super.initState();
    _refreshCompleter = Completer<void>();
  }

  @override
  void dispose() {
    if (!_refreshCompleter.isCompleted) _refreshCompleter.complete();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    onRefresh() async {
      context.read<LoggingBloc>().add(LoggingLoad());

      return _refreshCompleter.future;
    }

    return BlocListener<LoggingExportBloc, LoggingExportState>(
      listener: (context, state) {
        if (state is LoggingExportFailure) {
          Fluttertoast.showToast(
            backgroundColor: CupertinoColors.destructiveRed,
            textColor: CupertinoColors.black,
            toastLength: Toast.LENGTH_LONG,
            msg: LocaleKeys.logs_export_failed_message.tr(),
          );
        }
      },
      child: CupertinoStylePageScaffold(
        showBackButton: widget.showBackButton,
        previousPageTitle: widget.previousPageTitle,
        middle: const Text(LocaleKeys.app_logs_title).tr(),
        trailing: BlocProvider.value(
          value: context.read<LoggingBloc>(),
          child: BlocProvider.value(
            value: context.read<LoggingExportBloc>(),
            child: _navBarActions(),
          ),
        ),
        child: BlocConsumer<LoggingBloc, LoggingState>(
          listener: (context, state) {
            if (state is LoggingSuccess) {
              _refreshCompleter.complete();
              _refreshCompleter = Completer();
            }
          },
          builder: (context, state) {
            if (state is LoggingFailure) {
              return CupertinoStyleRefreshPage(
                onRefresh: onRefresh,
                sliver: CupertinoStyleSliverFillRemaining(
                  child: CupertinoStyleStatusPage(
                    message: LocaleKeys.logs_failed_to_load_message.tr(),
                  ),
                ),
              );
            }
            if (state is LoggingSuccess) {
              if (state.logs.isEmpty) {
                return CupertinoStyleRefreshPage(
                  onRefresh: onRefresh,
                  sliver: CupertinoStyleSliverFillRemaining(
                    child: CupertinoStyleStatusPage(
                      message: LocaleKeys.logs_empty_message.tr(),
                    ),
                  ),
                );
              } else {
                List<Log> filteredLogs = filterLogs(
                  level: state.level,
                  logs: state.logs,
                );

                if (filteredLogs.isEmpty) {
                  return CupertinoStyleRefreshPage(
                    onRefresh: onRefresh,
                    sliver: CupertinoStyleSliverFillRemaining(
                      child: CupertinoStyleStatusPage(
                        message: LocaleKeys.logs_empty_filter_message.tr(),
                      ),
                    ),
                  );
                }

                return CupertinoStyleLoggingTable(
                  refreshCompleter: _refreshCompleter,
                  logs: filteredLogs,
                );
              }
            }
            return const SizedBox(height: 0, width: 0);
          },
        ),
      ),
    );
  }

  Widget _navBarActions() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BlocBuilder<LoggingBloc, LoggingState>(
          builder: (context, state) {
            if (state is LoggingSuccess) {
              return CupertinoButton(
                padding: const EdgeInsets.all(8),
                onPressed: () => showCupertinoStylePopup(
                  context: context,
                  builder: (_) => BlocProvider.value(
                    value: context.read<LoggingBloc>(),
                    child: CupertinoStyleLoggingFilterBottomSheet(
                      initialValue: state.level,
                    ),
                  ),
                ),
                child: Badge(
                  showBadge: state.level != LogLevel.ALL,
                  badgeAnimation: const BadgeAnimation.fade(toAnimate: false),
                  position: BadgePosition.bottomEnd(bottom: -3, end: -3),
                  badgeStyle: BadgeStyle(
                    badgeColor: CupertinoTheme.of(context).primaryColor,
                    borderSide: BorderSide(
                      width: 2,
                      color: CupertinoTheme.of(context).scaffoldBackgroundColor,
                    ),
                  ),
                  child: const Icon(
                    CupertinoIcons.line_horizontal_3_decrease,
                    color: ThemeHelper.cupertinoNavigationBarItemColor,
                  ),
                ),
              );
            }
            return const CupertinoButton(
              padding: EdgeInsets.all(8),
              onPressed: null,
              child: Icon(CupertinoIcons.line_horizontal_3_decrease),
            );
          },
        ),
        CupertinoButton(
          padding: const EdgeInsets.all(8),
          onPressed: () => showCupertinoStylePopup(
            context: context,
            builder: (_) => BlocProvider.value(
              value: context.read<LoggingBloc>(),
              child: BlocProvider.value(
                value: context.read<LoggingExportBloc>(),
                child: const CupertinoStyleLoggingActionsBottomSheet(),
              ),
            ),
          ),
          child: const Icon(
            CupertinoIcons.slider_horizontal_3,
            color: ThemeHelper.cupertinoNavigationBarItemColor,
          ),
        ),
      ],
    );
  }
}
