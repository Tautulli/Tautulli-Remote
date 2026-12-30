import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../features/history/presentation/widgets/material/dialogs/material_style_users_load_issue_dialog.dart';
import '../../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../../features/users/presentation/bloc/users_bloc.dart';
import '../../../translations/locale_keys.g.dart';
import '../../types/bloc_status.dart';
import '../base/sensitive_text.dart';
import 'material_style_list_tile_chevron.dart';

/// Shows the filtered user and calls [onOpen] to pick another. A tap while the users are still loading waits for them,
/// and one after they failed to load tries again.
class MaterialStyleUserFilterTile extends StatefulWidget {
  final int userId;
  final VoidCallback onOpen;

  const MaterialStyleUserFilterTile({
    super.key,
    required this.userId,
    required this.onOpen,
  });

  @override
  State<MaterialStyleUserFilterTile> createState() => _MaterialStyleUserFilterTileState();
}

class _MaterialStyleUserFilterTileState extends State<MaterialStyleUserFilterTile> {
  bool _waiting = false;

  void _fetchUsers() {
    final settingsState = context.read<SettingsBloc>().state as SettingsSuccess;
    context.read<UsersBloc>().add(UsersFetched(server: settingsState.appSettings.activeServer));
  }

  void _showLoadIssue() {
    showDialog<void>(
      context: context,
      builder: (_) => const MaterialStyleUsersLoadIssueDialog(),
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

        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Material(
            color: ElevationOverlay.applySurfaceTint(
              Theme.of(context).colorScheme.surface,
              Theme.of(context).colorScheme.surfaceTint,
              1,
            ),
            child: ListTile(
              leading: FaIcon(
                failed ? FontAwesomeIcons.userSlash : FontAwesomeIcons.solidUser,
                size: 18,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              title: widget.userId == -1
                  ? const Text(LocaleKeys.all_users_title).tr()
                  : Text(
                      user?.friendlyName ?? LocaleKeys.user_title.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ).sensitive(),
              trailing: _waiting
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    )
                  : failed
                  ? Icon(
                      Icons.warning_rounded,
                      color: Theme.of(context).colorScheme.error,
                    )
                  : const MaterialStyleListTileChevron(),
              onTap: () {
                if (state.status == BlocStatus.success) {
                  widget.onOpen();
                } else {
                  setState(() => _waiting = true);
                  if (failed) _fetchUsers();
                }
              },
            ),
          ),
        );
      },
    );
  }
}
