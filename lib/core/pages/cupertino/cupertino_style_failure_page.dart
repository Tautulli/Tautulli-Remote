import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../translations/locale_keys.g.dart';
import '../../error/failure.dart';
import '../../helpers/docs_links_helper.dart';
import '../../helpers/failure_helper.dart';
import '../../widgets/cupertino/cupertino_style_refresh_page.dart';
import 'cupertino_style_status_page.dart';

class CupertinoStyleFailurePage extends StatelessWidget {
  final Failure? failure;

  /// Whether another try is running while the error stays on the screen.
  final bool loading;

  /// Defaults to the refresh of the [CupertinoStyleRefreshPage] around this page.
  final VoidCallback? onRetry;

  const CupertinoStyleFailurePage({super.key, required this.failure, this.loading = false, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final failure = this.failure ?? GenericFailure();
    final onRetry = this.onRetry ?? context.findAncestorWidgetOfExactType<CupertinoStyleRefreshPage>()?.onRefresh;

    return CupertinoStyleStatusPage(
      message: FailureHelper.mapFailureToMessage(failure),
      suggestion: FailureHelper.mapFailureToSuggestion(failure),
      action: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (onRetry != null && failure is! MissingServerFailure)
            CupertinoButton.filled(
              // Looks the same while loading, but tells screen readers that it can't be tapped.
              disabledColor: CupertinoTheme.of(context).primaryColor,
              onPressed: loading ? null : onRetry,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Visibility.maintain(
                    visible: !loading,
                    child: const Text(LocaleKeys.retry_title).tr(),
                  ),
                  if (loading)
                    CupertinoActivityIndicator(radius: 8, color: CupertinoTheme.of(context).primaryContrastingColor),
                ],
              ),
            ),
          CupertinoButton(
            onPressed: () => launchUrlString(
              docsErrorUrl(FailureHelper.mapFailureToMessageKey(failure)),
              mode: LaunchMode.externalApplication,
            ),
            child: const Text(LocaleKeys.get_help_title).tr(),
          ),
        ],
      ),
    );
  }
}
