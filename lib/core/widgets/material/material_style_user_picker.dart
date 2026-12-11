import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../features/users/presentation/bloc/users_bloc.dart';
import '../../../translations/locale_keys.g.dart';
import '../base/sensitive_text.dart';
import 'material_style_radio_list_tile.dart';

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
              child: RadioGroup<int>(
                groupValue: widget.selectedUserId,
                onChanged: (value) => widget.onSelected(value!),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MaterialStyleRadioListTile(
                      value: -1,
                      title: Text(
                        LocaleKeys.all_users_title.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ...users.map(
                      (user) => MaterialStyleRadioListTile(
                        value: user.userId ?? -1,
                        title: Text(
                          user.friendlyName ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ).sensitive(),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
