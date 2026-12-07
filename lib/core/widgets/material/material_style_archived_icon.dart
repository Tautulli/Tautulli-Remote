import 'package:easy_localization/easy_localization.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../translations/locale_keys.g.dart';

/// Marks a user or library icon as archived in Tautulli.
class MaterialStyleArchivedIcon extends StatelessWidget {
  final double size;

  const MaterialStyleArchivedIcon({
    super.key,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return Stack(
      children: [
        // Fills the handle slot, which is cut out of the icon.
        Positioned(
          left: size * 0.25,
          right: size * 0.25,
          top: size * 0.39,
          bottom: size * 0.40,
          child: ColoredBox(color: Theme.of(context).colorScheme.onSurface),
        ),
        FaIcon(
          FontAwesomeIcons.boxArchive,
          color: Theme.of(context).colorScheme.primaryContainer,
          size: size,
          semanticLabel: LocaleKeys.archived.tr(),
        ),
      ],
    );
  }
}
