import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:fluttertoast/fluttertoast.dart';

import 'demo_settings.dart';

/// The state of a demo panel page: a field for each demo setting, filled from [DemoSettings].
mixin DemoPanelForm<T extends StatefulWidget> on State<T> {
  static const modes = {'': 'Off', 'overlay': 'Overlay', 'replace': 'Replace'};

  final fields = {
    for (final setting in [...DemoSettings.sanitizing, ...DemoSettings.streams]) setting.key: TextEditingController(),
  };
  var mode = '';

  @override
  void initState() {
    super.initState();
    _fill();
  }

  @override
  void dispose() {
    for (final field in fields.values) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> save() async {
    await DemoSettings.instance.save(_values);
    setState(_fill);
    Fluttertoast.showToast(msg: 'Saved. Screens use it when they next load or refresh.');
  }

  Future<void> reset() async {
    await DemoSettings.instance.reset();
    setState(_fill);
    Fluttertoast.showToast(msg: 'Back to the env file');
  }

  Future<void> copy() async {
    await Clipboard.setData(ClipboardData(text: DemoSettings.envText(_values)));
    Fluttertoast.showToast(msg: 'Copied as an env file');
  }

  Map<String, String> get _values => {
    for (final key in DemoSettings.envFile.keys) key: key == DemoSettings.streamMode ? mode : fields[key]!.text,
  };

  void _fill() {
    final values = DemoSettings.instance.values;
    fields.forEach((key, field) => field.text = values[key]!);
    final stored = values[DemoSettings.streamMode]!;
    mode = modes.containsKey(stored) ? stored : '';
  }
}
