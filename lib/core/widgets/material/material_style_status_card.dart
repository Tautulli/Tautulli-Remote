import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../translations/locale_keys.g.dart';
import '../../error/failure.dart';
import '../../helpers/failure_helper.dart';
import 'material_style_card.dart';

class MaterialStyleStatusCard extends StatelessWidget {
  final bool isFailure;
  final String message;
  final String? suggestion;

  const MaterialStyleStatusCard({
    super.key,
    this.isFailure = false,
    required this.message,
    this.suggestion,
  });

  MaterialStyleStatusCard.failure(Failure? failure, {super.key})
    : isFailure = true,
      message = FailureHelper.mapFailureToMessage(failure ?? GenericFailure()),
      suggestion = FailureHelper.mapFailureToSuggestion(failure ?? GenericFailure());

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: textScale > 1 ? 100 * textScale : 100),
      child: MaterialStyleCard(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    if (isFailure)
                      TextSpan(
                        text: '${LocaleKeys.failure_title.tr()}: ',
                        style: TextStyle(
                          fontSize: 15,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    TextSpan(
                      text: message,
                      style: TextStyle(
                        fontSize: 15,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              if (suggestion != null && suggestion != '')
                Text(
                  suggestion!,
                  style: TextStyle(
                    fontWeight: FontWeight.w300,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
