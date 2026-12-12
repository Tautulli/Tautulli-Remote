import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/widgets/cupertino/cupertino_style_fold_aware.dart';
import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/helpers/theme_helper.dart';
import '../../../data/models/media_model.dart';
import '../../bloc/metadata_bloc.dart';
import 'bottom_sheets/cupertino_style_media_navigate_bottom_sheet.dart';

class CupertinoStyleMediaNavigateButton extends StatelessWidget {
  final ServerModel server;
  final MediaModel media;

  const CupertinoStyleMediaNavigateButton({
    super.key,
    required this.server,
    required this.media,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: const EdgeInsets.all(8),
      child: const Icon(
        CupertinoIcons.arrow_turn_left_up,
        color: ThemeHelper.cupertinoNavigationBarItemColor,
      ),
      onPressed: () => showCupertinoStylePopup(
        context: context,
        builder: (_) => BlocProvider.value(
          value: context.read<MetadataBloc>(),
          child: CupertinoStyleMediaNavigateBottomSheet(
            mediaType: media.mediaType,
            server: server,
            media: media,
          ),
        ),
      ),
    );
  }
}
