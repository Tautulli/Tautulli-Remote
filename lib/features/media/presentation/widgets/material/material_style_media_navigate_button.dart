import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../translations/locale_keys.g.dart';
import '../../../data/models/media_model.dart';
import '../../bloc/metadata_bloc.dart';
import 'bottom_sheets/material_style_media_navigate_bottom_sheet.dart';
import '../../../../../core/widgets/material/material_style_fold_aware.dart';

class MaterialStyleMediaNavigateButton extends StatelessWidget {
  final ServerModel server;
  final MediaModel media;

  const MaterialStyleMediaNavigateButton({
    super.key,
    required this.server,
    required this.media,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: LocaleKeys.navigate_title.tr(),
      color: Theme.of(context).colorScheme.onSurface,
      icon: Transform.flip(
        flipX: true,
        child: const FaIcon(FontAwesomeIcons.arrowTurnUp, size: 20),
      ),
      onPressed: () => showMaterialStyleBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => BlocProvider.value(
          value: context.read<MetadataBloc>(),
          child: MaterialStyleMediaNavigateBottomSheet(
            server: server,
            media: media,
          ),
        ),
      ),
    );
  }
}
