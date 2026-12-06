import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/helpers/theme_helper.dart';
import '../../../../../../core/types/bloc_status.dart';
import '../../../../../../core/types/play_metric_type.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_modal_popup_scaffold.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_list_section.dart';
import '../../../../../../core/widgets/cupertino/cupertino_style_notched_cupertino_list_tile.dart';
import '../../../../../../core/widgets/cupertino/buttons/cupertino_style_bottom_sheet_cancel_button.dart';
import '../../../../../../translations/locale_keys.g.dart';
import '../../../../../history/presentation/widgets/cupertino/dialogs/cupertino_style_users_load_issue_dialog.dart';
import '../../../../../users/presentation/bloc/users_bloc.dart';

class CupertinoStyleGraphsActionsBottomSheet extends StatelessWidget {
  final int? userId;
  final PlayMetricType yAxis;

  const CupertinoStyleGraphsActionsBottomSheet({
    super.key,
    required this.userId,
    required this.yAxis,
  });

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return CupertinoStyleModalPopupScaffold(
      leading: const CupertinoStyleBottomSheetCancelButton(),
      middleText: LocaleKeys.graphs_action_title.tr(),
      child: CupertinoStyleListSection(
        children: [
          BlocBuilder<UsersBloc, UsersState>(
            builder: (context, state) {
              return CupertinoStyleNotchedCupertinoListTile(
                inactive: state.status != BlocStatus.success,
                leading: const Icon(
                  CupertinoIcons.person_fill,
                  color: ThemeHelper.cupertinoListTileIconColor,
                ),
                titleText: LocaleKeys.select_user_title.tr(),
                trailing: Builder(
                  builder: (context) {
                    if (userId != -1) {
                      return const Padding(
                        padding: EdgeInsets.only(right: 8),
                        child: Icon(
                          CupertinoIcons.circle_fill,
                          size: 18,
                        ),
                      );
                    }

                    if ([BlocStatus.initial, BlocStatus.inProgress].contains(state.status)) {
                      return const Padding(
                        padding: EdgeInsets.only(right: 8),
                        child: CupertinoActivityIndicator(),
                      );
                    }

                    if (state.status == BlocStatus.failure) {
                      return const Padding(
                        padding: EdgeInsets.only(right: 8),
                        child: Icon(
                          CupertinoIcons.exclamationmark_triangle_fill,
                          color: CupertinoColors.inactiveGray,
                        ),
                      );
                    }

                    return const SizedBox();
                  },
                ),
                onTap: () async {
                  if (state.status == BlocStatus.success) {
                    Navigator.of(context).pop('user');
                  }
                  if (state.status == BlocStatus.failure) {
                    await showCupertinoDialog(
                      context: context,
                      builder: (context) => const CupertinoStyleUsersLoadIssueDialog(),
                    );
                  }
                },
              );
            },
          ),
          CupertinoStyleNotchedCupertinoListTile(
            leading: Icon(
              yAxis == PlayMetricType.plays ? CupertinoIcons.number : CupertinoIcons.clock_fill,
              color: ThemeHelper.cupertinoListTileIconColor,
            ),
            titleText: LocaleKeys.y_axis_title.tr(),
            onTap: () {
              Navigator.of(context).pop('yAxis');
            },
          ),
        ],
      ),
    );
  }
}
