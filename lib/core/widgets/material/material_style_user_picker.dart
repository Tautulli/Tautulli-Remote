import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../features/users/presentation/bloc/users_bloc.dart';
import '../../../translations/locale_keys.g.dart';
import '../base/sensitive_text.dart';

/// All Users and the server's users, narrowed by a search field. Reports the chosen user ID, -1 for All Users.
class MaterialStyleUserPicker extends StatefulWidget {
  final int selectedUserId;
  final ValueChanged<int> onSelected;

  const MaterialStyleUserPicker({
    super.key,
    required this.selectedUserId,
    required this.onSelected,
  });

  @override
  State<MaterialStyleUserPicker> createState() => _MaterialStyleUserPickerState();
}

class _MaterialStyleUserPickerState extends State<MaterialStyleUserPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SearchBar(
          hintText: LocaleKeys.search_users_hint.tr(),
          leading: FaIcon(
            FontAwesomeIcons.magnifyingGlass,
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          elevation: const WidgetStatePropertyAll(0),
          backgroundColor: WidgetStatePropertyAll(
            ElevationOverlay.applySurfaceTint(
              Theme.of(context).colorScheme.surface,
              Theme.of(context).colorScheme.surfaceTint,
              1,
            ),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
        ),
        const Gap(8),
        BlocBuilder<UsersBloc, UsersState>(
          builder: (context, state) {
            final users = state.users.where((user) => (user.friendlyName ?? '').toLowerCase().contains(_query));

            return ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _UserTile(
                    title: LocaleKeys.all_users_title.tr(),
                    selected: widget.selectedUserId == -1,
                    onTap: () => widget.onSelected(-1),
                  ),
                  ...users.map(
                    (user) => _UserTile(
                      title: user.friendlyName ?? '',
                      sensitive: true,
                      selected: widget.selectedUserId == user.userId,
                      onTap: () => widget.onSelected(user.userId ?? -1),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _UserTile extends StatelessWidget {
  final String title;
  final bool sensitive;
  final bool selected;
  final VoidCallback onTap;

  const _UserTile({
    required this.title,
    this.sensitive = false,
    required this.selected,
    required this.onTap,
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
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ).sensitive(enabled: sensitive),
        trailing: selected
            ? Icon(
                Icons.check_rounded,
                color: Theme.of(context).colorScheme.primary,
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}
