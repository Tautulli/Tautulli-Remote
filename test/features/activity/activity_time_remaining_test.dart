import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/features/activity/data/models/activity_model.dart';

void main() {
  const twoHours = Duration(hours: 2);
  const twentyMinutes = Duration(minutes: 20);

  test('time remaining counts from the exact position against the stream length, or else the item length', () {
    expect(
      const ActivityModel(
        duration: twoHours,
        streamDuration: Duration(minutes: 150),
        viewOffset: 7800000,
      ).timeRemaining,
      twentyMinutes,
    );
    expect(const ActivityModel(duration: twoHours, viewOffset: 6000000).timeRemaining, twentyMinutes);
    expect(
      const ActivityModel(duration: twoHours, streamDuration: Duration.zero, viewOffset: 7800000).timeRemaining,
      Duration.zero,
    );
    expect(const ActivityModel(duration: twoHours).timeRemaining, isNull);
  });
}
