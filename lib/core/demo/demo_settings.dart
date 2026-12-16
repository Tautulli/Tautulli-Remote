import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'demo_sanitizer.dart';
import 'demo_streams.dart';

/// A demo setting: its name in the env file, its label in the demo panel and an example value.
typedef DemoSetting = ({String key, String label, String hint});

/// The settings of demo builds. Each starts from the env file passed with `--dart-define-from-file`;
/// changes saved in the demo panel are kept on the device and win until reset.
class DemoSettings {
  static final instance = DemoSettings();

  static const sanitizing = <DemoSetting>[
    (key: 'DEMO_REPLACE', label: 'Replace', hint: 'Real words:Stand-in,Other:Another'),
    (key: 'DEMO_HIDE', label: 'Hide', hint: 'Word or phrase,Another'),
    (key: 'DEMO_ARCHIVE', label: 'Archive', hint: 'User or library name,Another'),
  ];

  /// `DEMO_STREAMS` is `overlay`, `replace` or blank for off.
  static const streamMode = 'DEMO_STREAMS';

  static const streams = <DemoSetting>[
    (key: 'DEMO_STREAM_COUNT', label: 'Count', hint: 'Server One:3;Server Two:2'),
    (key: 'DEMO_STREAM_TYPES', label: 'Types', hint: 'movie,episode,track'),
    (key: 'DEMO_STREAM_ITEMS', label: 'Items', hint: 'Server One:12345,,67890;Server Two:555'),
    (key: 'DEMO_STREAM_SEED', label: 'Seed', hint: '7'),
  ];

  static const envFile = {
    'DEMO_REPLACE': String.fromEnvironment('DEMO_REPLACE'),
    'DEMO_HIDE': String.fromEnvironment('DEMO_HIDE'),
    'DEMO_ARCHIVE': String.fromEnvironment('DEMO_ARCHIVE'),
    'DEMO_STREAMS': String.fromEnvironment('DEMO_STREAMS'),
    'DEMO_STREAM_COUNT': String.fromEnvironment('DEMO_STREAM_COUNT'),
    'DEMO_STREAM_TYPES': String.fromEnvironment('DEMO_STREAM_TYPES'),
    'DEMO_STREAM_ITEMS': String.fromEnvironment('DEMO_STREAM_ITEMS'),
    'DEMO_STREAM_SEED': String.fromEnvironment('DEMO_STREAM_SEED'),
  };

  static const _storageKey = 'demo_settings';

  SharedPreferences? _preferences;
  var _saved = <String, String>{};

  void load(SharedPreferences preferences) {
    _preferences = preferences;
    final stored = preferences.getString(_storageKey);
    _saved = stored == null ? {} : Map<String, String>.from(jsonDecode(stored) as Map);
  }

  String operator [](String key) => _saved[key] ?? envFile[key] ?? '';

  /// Every setting with its current value.
  Map<String, String> get values => {for (final key in envFile.keys) key: this[key]};

  /// Keeps the [values] that differ from the env file and starts the demo layer over with them.
  Future<void> save(Map<String, String> values) async {
    _saved = {
      for (final MapEntry(:key, :value) in values.entries)
        if (value.trim() != envFile[key]) key: value.trim(),
    };
    await _preferences?.setString(_storageKey, jsonEncode(_saved));
    _restart();
  }

  /// Goes back to the env file.
  Future<void> reset() async {
    _saved = {};
    await _preferences?.remove(_storageKey);
    _restart();
  }

  /// [values] as the lines of an env file.
  static String envText(Map<String, String> values) => [
    for (final MapEntry(:key, :value) in values.entries)
      if (value.trim().isNotEmpty) '$key=${value.trim()}',
  ].join('\n');

  void _restart() {
    DemoSanitizer.instance = DemoSanitizer();
    DemoStreams.instance = DemoStreams();
  }
}
