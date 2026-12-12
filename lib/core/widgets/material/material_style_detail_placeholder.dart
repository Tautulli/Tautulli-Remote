import 'package:easy_localization/easy_localization.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../translations/locale_keys.g.dart';

/// Shown in the detail pane of a list and detail layout until an item is selected.
class MaterialStyleDetailPlaceholder extends StatelessWidget {
  final FaIconData icon;

  const MaterialStyleDetailPlaceholder({super.key, required this.icon});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FaIcon(icon, size: 40, color: color),
              const Gap(12),
              Text(LocaleKeys.list_detail_empty_message.tr(), style: TextStyle(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
