import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../features/history/presentation/widgets/cupertino/dialogs/cupertino_style_users_load_issue_dialog.dart';
import '../../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../../features/users/presentation/bloc/users_bloc.dart';
import '../../../translations/locale_keys.g.dart';
import '../../types/bloc_status.dart';
import '../base/sensitive_text.dart';
import 'cupertino_style_notched_cupertino_list_tile.dart';

/// Shows the filtered user and calls [onOpen] to pick another. A tap while the users are still loading waits for them,
/// and one after they failed to load tries again.
class CupertinoStyleUserFilterTile extends StatefulWidget {
  final int userId;
  final VoidCallback onOpen;

  const CupertinoStyleUserFilterTile({
    super.key,
    required this.userId,
    required this.onOpen,
  });

  @override
  State<CupertinoStyleUserFilterTile> createState() => _CupertinoStyleUserFilterTileState();
}

class _CupertinoStyleUserFilterTileState extends State<CupertinoStyleUserFilterTile> {
  bool _waiting = false;

  void _fetchUsers() {
    final settingsState = context.read<SettingsBloc>().state as SettingsSuccess;
    context.read<UsersBloc>().add(UsersFetched(server: settingsState.appSettings.activeServer));
  }

  void _showLoadIssue() {
    showCupertinoDialog<void>(
      context: context,
      builder: (_) => const CupertinoStyleUsersLoadIssueDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UsersBloc, UsersState>(
      listenWhen: (previous, current) => _waiting && previous.status != current.status,
      listener: (context, state) {
        if (state.status == BlocStatus.success) {
          setState(() => _waiting = false);
          widget.onOpen();
        } else if (state.status == BlocStatus.failure) {
          setState(() => _waiting = false);
          _showLoadIssue();
        }
      },
      builder: (context, state) {
        final user = state.users.where((user) => user.userId == widget.userId).firstOrNull;
        final failed = state.status == BlocStatus.failure;

        return CupertinoStyleNotchedCupertinoListTile(
          titleText: LocaleKeys.user_title.tr(),
          additionalInfo: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.5),
            child: Text(
              widget.userId == -1 ? LocaleKeys.all_users_title.tr() : user?.friendlyName ?? '',
              overflow: TextOverflow.ellipsis,
            ).sensitive(enabled: widget.userId != -1),
          ),
          trailing: _waiting
              ? const CupertinoActivityIndicator()
              : failed
              ? const Icon(
                  CupertinoIcons.exclamationmark_triangle_fill,
                  color: CupertinoColors.inactiveGray,
                )
              : const CupertinoListTileChevron(),
          onTap: () {
            if (state.status == BlocStatus.success) {
              widget.onOpen();
            } else {
              setState(() => _waiting = true);
              if (failed) _fetchUsers();
            }
          },
        );
      },
    );
  }
}
