import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:gap/gap.dart';

import '../../error/failure.dart';
import '../../helpers/failure_helper.dart';
import '../../types/bloc_status.dart';

class CupertinoStyleBottomLoader extends StatelessWidget {
  final BlocStatus status;
  final Failure? failure;
  final Function()? onTap;

  const CupertinoStyleBottomLoader({
    super.key,
    required this.status,
    this.failure,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final failure = this.failure;

    return status != BlocStatus.failure
        ? const SizedBox(
            height: 50,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CupertinoActivityIndicator(),
              ],
            ),
          )
        : ClipRSuperellipse(
            borderRadius: BorderRadius.circular(12),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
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
                          const Icon(
                            CupertinoIcons.goforward,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
  }
}
