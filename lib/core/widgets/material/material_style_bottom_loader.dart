import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../error/failure.dart';
import '../../helpers/failure_helper.dart';
import '../../types/bloc_status.dart';

class MaterialStyleBottomLoader extends StatelessWidget {
  final BlocStatus status;
  final Failure? failure;
  final Function()? onTap;

  const MaterialStyleBottomLoader({
    super.key,
    required this.status,
    this.failure,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final failure = this.failure;

    return status != BlocStatus.failure
        ? SizedBox(
            height: 50,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.5,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          )
        : ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 50),
                  padding: const EdgeInsets.all(4.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (failure != null)
                              Text(
                                FailureHelper.mapFailureToMessage(failure),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w200,
                                ),
                              ),
                            if (failure != null) const Gap(4),
                            const FaIcon(
                              FontAwesomeIcons.arrowRotateRight,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
  }
}
