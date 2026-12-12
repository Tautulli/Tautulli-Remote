import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:gap/gap.dart';

import '../../../translations/locale_keys.g.dart';

/// Shown in the detail pane of a list and detail layout until an item is selected.
class CupertinoStyleDetailPlaceholder extends StatelessWidget {
  final IconData icon;

  const CupertinoStyleDetailPlaceholder({super.key, required this.icon});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: CupertinoColors.systemGrey),
              const Gap(12),
              Text(
                LocaleKeys.list_detail_empty_message.tr(),
                style: const TextStyle(color: CupertinoColors.systemGrey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
