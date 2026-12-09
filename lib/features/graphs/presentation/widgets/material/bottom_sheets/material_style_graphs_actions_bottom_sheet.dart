import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/types/bloc_status.dart';
import '../../../../../../core/types/play_metric_type.dart';
import '../../../../../../core/widgets/material/material_style_bottom_sheet_scaffold.dart';
import '../../../../../../translations/locale_keys.g.dart';
import '../../../../../history/presentation/widgets/material/dialogs/material_style_users_load_issue_dialog.dart';
import '../../../../../users/presentation/bloc/users_bloc.dart';

class MaterialStyleGraphsActionsBottomSheet extends StatelessWidget {
  final int? userId;
  final PlayMetricType yAxis;

  const MaterialStyleGraphsActionsBottomSheet({
    super.key,
    required this.userId,
    required this.yAxis,
  });

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return MaterialStyleBottomSheetScaffold(
      title: LocaleKeys.graphs_action_title.tr(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BlocBuilder<UsersBloc, UsersState>(
              builder: (context, state) {
                final loaded = state.status == BlocStatus.success;
                return _ActionTile(
                  icon: FaIcon(
                    state.status == BlocStatus.failure ? FontAwesomeIcons.userSlash : FontAwesomeIcons.solidUser,
                    size: 18,
                    color: loaded
                        ? Theme.of(context).colorScheme.onSurface
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  title: LocaleKeys.select_user_title.tr(),
                  titleColor: loaded ? null : Theme.of(context).disabledColor,
                  enabled: loaded || state.status == BlocStatus.failure,
                  trailing: Builder(
                    builder: (context) {
                      if (userId != null && userId != -1) {
                        return Icon(
                          Icons.circle,
                          size: 18,
                          color: Theme.of(context).colorScheme.primary,
                        );
                      }
                      if ([BlocStatus.initial, BlocStatus.inProgress].contains(state.status)) {
                        return SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        );
                      }
                      if (state.status == BlocStatus.failure) {
                        return Icon(
                          Icons.warning_rounded,
                          color: Theme.of(context).colorScheme.error,
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                  onTap: () {
                    if (state.status == BlocStatus.success) {
                      Navigator.of(context).pop('user');
                    } else {
                      showDialog<void>(
                        context: context,
                        builder: (_) => const MaterialStyleUsersLoadIssueDialog(),
                      );
                    }
                  },
                );
              },
            ),
            _ActionTile(
              icon: FaIcon(
                yAxis == PlayMetricType.plays ? FontAwesomeIcons.hashtag : FontAwesomeIcons.solidClock,
                size: 18,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              title: LocaleKeys.y_axis_title.tr(),
              onTap: () => Navigator.of(context).pop('yAxis'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final Widget icon;
  final String title;
  final Color? titleColor;
  final Widget? trailing;
  final bool enabled;
  final VoidCallback? onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    this.titleColor,
    this.trailing,
    this.enabled = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ElevationOverlay.applySurfaceTint(
        Theme.of(context).colorScheme.surface,
        Theme.of(context).colorScheme.surfaceTint,
        1,
      ),
      child: ListTile(
        enabled: enabled,
        leading: icon,
        title: Text(
          title,
          style: titleColor != null ? TextStyle(color: titleColor) : null,
        ),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}
