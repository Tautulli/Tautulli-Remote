import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../translations/locale_keys.g.dart';
import '../../error/failure.dart';
import '../../helpers/failure_helper.dart';
import 'cupertino_style_card.dart';

class CupertinoStyleStatusCard extends StatelessWidget {
  final bool isFailure;
  final String message;
  final String? suggestion;

  const CupertinoStyleStatusCard({
    super.key,
    this.isFailure = false,
    required this.message,
    this.suggestion,
  });

  CupertinoStyleStatusCard.failure(Failure? failure, {super.key})
    : isFailure = true,
      message = FailureHelper.mapFailureToMessage(failure ?? GenericFailure()),
      suggestion = FailureHelper.mapFailureToSuggestion(failure ?? GenericFailure());

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: textScale > 1 ? 100 * textScale : 100),
      child: CupertinoStyleCard(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    if (isFailure)
                      TextSpan(
                        text: '${LocaleKeys.failure_title.tr()}: ',
                        style: const TextStyle(fontSize: 15),
                      ),
                    TextSpan(
                      text: message,
                      style: const TextStyle(fontSize: 15),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              if (suggestion != null && suggestion != '')
                Text(
                  suggestion!,
                  style: const TextStyle(fontWeight: FontWeight.w300),
                  textAlign: TextAlign.center,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
