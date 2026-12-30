import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../translations/locale_keys.g.dart';
import '../../error/failure.dart';
import '../../helpers/docs_links_helper.dart';
import '../../helpers/failure_helper.dart';
import 'material_style_status_page.dart';

class MaterialStyleFailurePage extends StatelessWidget {
  final Failure? failure;

  const MaterialStyleFailurePage({super.key, required this.failure});

  @override
  Widget build(BuildContext context) {
    final failure = this.failure ?? GenericFailure();

    return MaterialStyleStatusPage(
      scrollable: true,
      message: FailureHelper.mapFailureToMessage(failure),
      suggestion: FailureHelper.mapFailureToSuggestion(failure),
      action: TextButton(
        onPressed: () => launchUrlString(
          docsErrorUrl(FailureHelper.mapFailureToMessageKey(failure)),
          mode: LaunchMode.externalApplication,
        ),
        child: const Text(LocaleKeys.get_help_title).tr(),
      ),
    );
  }
}
