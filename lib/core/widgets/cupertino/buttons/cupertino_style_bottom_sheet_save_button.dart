import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../translations/locale_keys.g.dart';

class CupertinoStyleBottomSheetSaveButton extends StatelessWidget {
  final Function()? onPressed;

  const CupertinoStyleBottomSheetSaveButton({
    super.key,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return CupertinoButton(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      onPressed: onPressed,
      child: const Text(LocaleKeys.save_title).tr(),
    );
  }
}
