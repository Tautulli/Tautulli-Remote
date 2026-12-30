import 'package:flutter/widgets.dart';

/// Lets the settings error screen open pages. The app's own Navigator is only in the tree once settings have loaded,
/// so until then nothing else can hold a route or answer the Android back button.
class SettingsErrorNavigator extends StatefulWidget {
  final Route<dynamic> Function(RouteSettings settings) onGenerateRoute;

  const SettingsErrorNavigator({super.key, required this.onGenerateRoute});

  @override
  State<SettingsErrorNavigator> createState() => _SettingsErrorNavigatorState();
}

class _SettingsErrorNavigatorState extends State<SettingsErrorNavigator> with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Future<bool> didPopRoute() async => await _navigatorKey.currentState?.maybePop() ?? false;

  @override
  Widget build(BuildContext context) {
    return Navigator(key: _navigatorKey, onGenerateRoute: widget.onGenerateRoute);
  }
}
