import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../../translations/locale_keys.g.dart';
import '../../error/failure.dart';
import '../../helpers/docs_links_helper.dart';
import '../../helpers/failure_helper.dart';
import '../../widgets/material/material_style_refresh_indicator.dart';
import 'material_style_status_page.dart';

class MaterialStyleFailurePage extends StatelessWidget {
  final Failure? failure;

  /// Whether another try is running while the error stays on the screen.
  final bool loading;

  /// Defaults to the refresh of the [MaterialStyleRefreshIndicator] around this page.
  final VoidCallback? onRetry;

  const MaterialStyleFailurePage({super.key, required this.failure, this.loading = false, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final failure = this.failure ?? GenericFailure();
    final onRetry = this.onRetry ?? context.findAncestorWidgetOfExactType<MaterialStyleRefreshIndicator>()?.onRefresh;

    return MaterialStyleStatusPage(
      scrollable: true,
      message: FailureHelper.mapFailureToMessage(failure),
      suggestion: FailureHelper.mapFailureToSuggestion(failure),
      action: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onRetry != null && failure is! MissingServerFailure)
              ElevatedButton(
                style: ElevatedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.onSurface),
                onPressed: loading ? () {} : onRetry,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Visibility.maintain(
                      visible: !loading,
                      child: const Text(LocaleKeys.retry_title).tr(),
                    ),
                    if (loading)
                      SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                  ],
                ),
              ),
            TextButton(
              onPressed: () => launchUrlString(
                docsErrorUrl(FailureHelper.mapFailureToMessageKey(failure)),
                mode: LaunchMode.externalApplication,
              ),
              child: const Text(LocaleKeys.get_help_title).tr(),
            ),
          ],
        ),
      ),
    );
  }
}
