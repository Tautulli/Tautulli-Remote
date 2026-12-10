import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../features/users/presentation/bloc/users_bloc.dart';
import '../../../translations/locale_keys.g.dart';
import '../base/sensitive_text.dart';
import 'cupertino_style_list_section.dart';
import 'cupertino_style_notched_cupertino_list_tile.dart';

/// All Users and the server's users, narrowed by a search field. Reports the chosen user ID, -1 for All Users.
class CupertinoStyleUserPicker extends StatefulWidget {
  final int selectedUserId;
  final ValueChanged<int> onSelected;

  const CupertinoStyleUserPicker({
    super.key,
    required this.selectedUserId,
    required this.onSelected,
  });

  @override
  State<CupertinoStyleUserPicker> createState() => _CupertinoStyleUserPickerState();
}

class _CupertinoStyleUserPickerState extends State<CupertinoStyleUserPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: CupertinoSearchTextField(
            placeholder: LocaleKeys.search_users_hint.tr(),
            onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
          ),
        ),
        BlocBuilder<UsersBloc, UsersState>(
          builder: (context, state) {
            final users = state.users.where((user) => (user.friendlyName ?? '').toLowerCase().contains(_query));

            return CupertinoStyleListSection(
              hasLeading: false,
              children: [
                CupertinoStyleNotchedCupertinoListTile(
                  onTap: () => widget.onSelected(-1),
                  titleText: LocaleKeys.all_users_title.tr(),
                  trailing: widget.selectedUserId == -1 ? const Icon(CupertinoIcons.checkmark_alt) : null,
                ),
                ...users.map(
                  (user) => CupertinoStyleNotchedCupertinoListTile(
                    onTap: () => widget.onSelected(user.userId ?? -1),
                    titleText: user.friendlyName.sensitive(context) ?? '',
                    trailing: widget.selectedUserId == user.userId ? const Icon(CupertinoIcons.checkmark_alt) : null,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
