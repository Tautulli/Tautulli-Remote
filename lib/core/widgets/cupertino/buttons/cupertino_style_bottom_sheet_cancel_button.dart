import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../translations/locale_keys.g.dart';

class CupertinoStyleBottomSheetCancelButton extends StatelessWidget {
  const CupertinoStyleBottomSheetCancelButton({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return CupertinoButton(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: const Text(LocaleKeys.cancel_title).tr(),
      onPressed: () => Navigator.of(context).pop(),
    );
  }
}
