import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../translations/locale_keys.g.dart';
import '../../helpers/theme_helper.dart';

/// Marks a user or library icon as archived in Tautulli.
class CupertinoStyleArchivedIcon extends StatelessWidget {
  final double size;

  const CupertinoStyleArchivedIcon({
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
          child: const ColoredBox(color: ThemeHelper.cupertinoCardIconColor),
        ),
        Icon(
          CupertinoIcons.archivebox_fill,
          color: CupertinoTheme.of(context).primaryColor,
          size: size,
          semanticLabel: LocaleKeys.archived.tr(),
        ),
      ],
    );
  }
}
