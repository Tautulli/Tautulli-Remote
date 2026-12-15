import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Lets the visible page hand its back action to the vertical rail while the system bars sit in a side strip.
class VerticalBarActionsController extends ChangeNotifier {
  Object? _owner;
  VoidCallback? _onBack;

  bool _disposed = false;

  /// True when nothing renders the published action, so pages must keep their own back button.
  final bool detached;

  VerticalBarActionsController({this.detached = false});

  VoidCallback? get onBack => _onBack;

  // A page popped by a gesture is disposed during finalizeTree (persistentCallbacks), where marking dependents dirty
  // schedules no frame. Notifying after the frame lets the rail rebuild in a new one.
  void _notify() {
    final SchedulerBinding binding = SchedulerBinding.instance;
    if (binding.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      binding.addPostFrameCallback((_) {
        if (!_disposed) notifyListeners();
      });
    } else {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  /// Publishes [onBack] for [owner]. Listeners are notified only when the owner changes or the action appears.
  void publishBack(Object owner, VoidCallback onBack) {
    final bool ownerChanged = !identical(_owner, owner);
    final bool wasEmpty = _onBack == null;
    _owner = owner;
    _onBack = onBack;
    if (ownerChanged || wasEmpty) _notify();
  }

  /// Clears the action, but only if [owner] is the one that published it.
  void clear(Object owner) {
    if (!identical(_owner, owner)) return;
    _owner = null;
    _onBack = null;
    _notify();
  }
}

class VerticalBarActionsScope extends InheritedNotifier<VerticalBarActionsController> {
  const VerticalBarActionsScope({
    super.key,
    required VerticalBarActionsController controller,
    required super.child,
  }) : super(notifier: controller);

  /// Non-listening lookup for publishers.
  static VerticalBarActionsController? maybeOf(BuildContext context) {
    return context.getInheritedWidgetOfExactType<VerticalBarActionsScope>()?.notifier;
  }

  /// Listening lookup for the rail.
  static VerticalBarActionsController? watch(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<VerticalBarActionsScope>()?.notifier;
  }
}
