import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../core/database/data/models/server_model.dart';
import '../../../../../../translations/locale_keys.g.dart';
import '../../../bloc/settings_bloc.dart';
import '../dialogs/material_style_delete_dialog.dart';
import '../../../../../../core/widgets/material/material_style_fold_aware.dart';

class MaterialStyleDeleteServerButton extends StatelessWidget {
  final bool isWizard;
  final int serverId;
  final ServerModel server;

  const MaterialStyleDeleteServerButton({
    super.key,
    this.isWizard = false,
    required this.serverId,
    required this.server,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: FaIcon(
        FontAwesomeIcons.solidTrashCan,
        size: 20,
        color: Theme.of(context).colorScheme.onSurface,
      ),
      onPressed: () async {
        final bool? result = await showMaterialStyleDialog<bool>(
          context: context,
          builder: (_) => MaterialStyleDeleteDialog(
            title: const Text(
              LocaleKeys.server_delete_dialog_title,
            ).tr(args: [server.plexName]),
          ),
        );
        if (!context.mounted) return;

        if (result == true) {
          if (!isWizard) Navigator.of(context).pop();

          context.read<SettingsBloc>().add(
            SettingsDeleteServer(
              id: serverId,
              plexName: server.plexName,
            ),
          );
        }
      },
    );
  }
}
