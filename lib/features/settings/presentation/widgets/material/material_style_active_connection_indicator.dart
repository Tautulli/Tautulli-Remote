import 'package:easy_localization/easy_localization.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../translations/locale_keys.g.dart';

class MaterialStyleActiveConnectionIndicator extends StatelessWidget {
  const MaterialStyleActiveConnectionIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return GestureDetector(
      child: Container(
        width: 35,
        height: 35,
        color: Colors.transparent,
        child: Center(
          child: FaIcon(
            FontAwesomeIcons.solidCircle,
            color: Theme.of(context).colorScheme.primary,
            size: 12,
          ),
        ),
      ),
      onTap: () async => await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text(LocaleKeys.active_connection_title).tr(),
          content: const Text(LocaleKeys.active_connection_content).tr(),
          actions: [
            TextButton(
              child: const Text(LocaleKeys.close_title).tr(),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
