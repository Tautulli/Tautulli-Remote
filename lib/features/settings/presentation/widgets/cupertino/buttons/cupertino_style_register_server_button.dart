import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../../../translations/locale_keys.g.dart';
import '../../../pages/cupertino/cupertino_style_server_registration_page.dart';

class CupertinoStyleRegisterServerButton extends StatelessWidget {
  final bool isWizard;

  const CupertinoStyleRegisterServerButton({
    super.key,
    this.isWizard = false,
  });

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return Padding(
      padding: isWizard ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 20),
      child: CupertinoButton.filled(
        child: const Text(LocaleKeys.register_a_tautulli_server_title).tr(),
        onPressed: () => Navigator.of(context).push(
          CupertinoPageRoute(
            builder: (context) => const CupertinoStyleServerRegistrationPage(),
          ),
        ),
      ),
    );
  }
}
