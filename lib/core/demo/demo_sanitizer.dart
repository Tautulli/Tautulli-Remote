import 'dart:math';

import '../helpers/ip_address_helper.dart';
import 'demo_scenario.dart';

class DemoPersona {
  final String name;
  final String letter;
  final int color;

  const DemoPersona(this.name, {required this.letter, required this.color});

  String get username => name.toLowerCase().replaceAll(' ', '');
  String get email => '$username@example.com';
  String get avatarPath => '/$letter/${(color & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}.png';
}

/// Rewrites decoded Tautulli replies for demo builds: drops hidden rows and swaps people, addresses
/// and places for stand-ins. Each real user and address keeps its stand-in for the life of the app,
/// so they match from screen to screen.
class DemoSanitizer {
  static final instance = DemoSanitizer();

  /// Replies the app stores or that carry nothing to show. Stand-ins in stored replies would be
  /// written to the database.
  static const passthroughCommands = {
    'get_server_info',
    'get_tautulli_info',
    'get_date_formats',
    'register_device',
    'terminate_session',
    'delete_image_cache',
    'pms_image_proxy',
  };

  /// Commands that leave out archived users and libraries unless asked for them with
  /// `include_archived`. Graphs also do, but only as totals there is no row to drop from.
  static const archiveFilteredCommands = {
    'get_history',
    'get_home_stats',
    'get_libraries_table',
    'get_library_media_info',
    'get_library_names',
    'get_library_user_stats',
    'get_library_watch_time_stats',
    'get_user',
    'get_user_names',
    'get_user_player_stats',
    'get_user_watch_time_stats',
    'get_users_table',
  };

  final Map<String, String> replacements;
  final Set<String> hiddenPhrases;
  final Set<String> archivedPhrases;

  /// Where [DemoAvatarServer] serves persona avatars. Without it, users keep the default icon.
  String avatarBase = '';

  /// Per server: the request for the user and library lists that stand-ins are assigned from.
  final primed = <String, Future<void>>{};

  final _lowerReplacements = <String, String>{};
  RegExp? _replacePattern;

  final _personaById = <int, DemoPersona>{};
  final _personaByName = <String, DemoPersona>{};
  final _takenPersonas = <String>{};
  final _names = <String, String>{};
  final _hidden = <String, Set<int>>{};
  final _archivedUsers = <int>{};
  final _archivedLibraries = <String, Set<int>>{};
  final _ips = <String, String>{};
  var _publicIps = 0;
  var _privateIps = 0;

  DemoSanitizer({
    Map<String, String>? replacements,
    Set<String>? hiddenPhrases,
    Set<String>? archivedPhrases,
  }) : replacements = replacements ?? demoPrivateReplacements,
       hiddenPhrases = (hiddenPhrases ?? demoPrivateHidden).map((phrase) => phrase.toLowerCase()).toSet(),
       archivedPhrases = (archivedPhrases ?? demoPrivateArchived).map((phrase) => phrase.toLowerCase()).toSet() {
    this.replacements.forEach((real, standIn) => _lowerReplacements[real.toLowerCase()] = standIn);
    if (_lowerReplacements.isNotEmpty) {
      final words = _lowerReplacements.keys.toList()..sort((a, b) => b.length.compareTo(a.length));
      _replacePattern = RegExp(words.map(RegExp.escape).join('|'), caseSensitive: false);
    }
  }

  void addServer(String realName, String standIn) {
    if (realName.isNotEmpty) _names[realName] = standIn;
  }

  /// Assigns personas from `get_user_names` in the real names' alphabetical order, so lists sorted by
  /// name stay sorted and personas don't depend on which screen loads first.
  void learnUsers(Object? users) {
    if (users is! List) return;
    final rows = users.whereType<Map<String, dynamic>>().toList()..sort((a, b) => _sortName(a).compareTo(_sortName(b)));
    for (var i = 0; i < rows.length; i++) {
      _personaFor(rows[i], slot: i * _firstNames.length ~/ rows.length);
      final id = _id(rows[i]['user_id']);
      if (id != null && _archives(_sortName(rows[i]))) _archivedUsers.add(id);
    }
  }

  /// Notes the hidden libraries from `get_library_names`, so their items drop out of replies that
  /// don't name the library.
  void learnLibraries(String server, Object? libraries) {
    if (libraries is! List) return;
    for (final row in libraries.whereType<Map<String, dynamic>>()) {
      _isHidden(server, row);
      final id = _id(row['section_id']);
      if (id != null && _archives(_text(row['section_name']) ?? '')) {
        _archivedLibraries.putIfAbsent(server, () => {}).add(id);
      }
    }
  }

  /// Whether [row] from [server] shows at all: it is neither hidden nor archived.
  bool keeps(String server, Map<String, dynamic> row) => !_isHidden(server, row) && !_isArchived(server, row);

  /// Sanitizes the `data` of a reply from [server] in place and returns it. [dropArchived] leaves out
  /// the rows of archived users and libraries, as the server does for [archiveFilteredCommands].
  Object? process(String server, Object? data, {bool dropArchived = false}) => _walk(server, data, dropArchived);

  /// A stand-in for `get_geoip_lookup`, which the server can't answer for a stand-in address.
  Map<String, dynamic> geoLookup(String ip) {
    final last = int.tryParse(ip.split('.').last) ?? 0;
    return {...demoLocations[last % demoLocations.length]};
  }

  /// Where in sanitized [data] a real value still appears, as paths like `.sessions[0].file`, for a
  /// debug warning that doesn't repeat the value. Real names count only as a whole value, since short
  /// ones also turn up in titles and cast lists; private words count anywhere.
  List<String> leaks(Object? data, [String path = '']) {
    if (data is Map) return [for (final entry in data.entries) ...leaks(entry.value, '$path.${entry.key}')];
    if (data is List) return [for (var i = 0; i < data.length; i++) ...leaks(data[i], '$path[$i]')];
    if (data is! String) return const [];
    final text = data.toLowerCase();
    final leaked = _names.containsKey(data) || replacements.keys.any((word) => text.contains(word.toLowerCase()));
    return leaked ? [path] : const [];
  }

  Object? _walk(String server, Object? node, bool dropArchived) {
    if (node is List) {
      node.removeWhere(
        (item) =>
            item is Map<String, dynamic> && (_isHidden(server, item) || (dropArchived && _isArchived(server, item))),
      );
      for (var i = 0; i < node.length; i++) {
        node[i] = _walk(server, node[i], dropArchived);
      }
    } else if (node is Map<String, dynamic>) {
      _sanitize(server, node);
      for (final key in node.keys.toList()) {
        node[key] = _walk(server, node[key], dropArchived);
      }
    } else if (node is String) {
      return _scrub(node);
    }
    return node;
  }

  void _sanitize(String server, Map<String, dynamic> map) {
    final user = _archivedUsers.contains(_id(map['user_id']));
    final library = _archivedLibraries[server]?.contains(_id(map['section_id'])) ?? false;
    if (user) _mark(map, 'user_is_archived');
    if (library) _mark(map, 'library_is_archived');
    if (user || library) _mark(map, 'is_archived');

    if (map.containsKey('friendly_name') || map.containsKey('username')) {
      final persona = _personaFor(map);
      _set(map, 'friendly_name', persona.name);
      _set(map, 'user', persona.username);
      _set(map, 'username', persona.username);
      _set(map, 'email', persona.email);
      if (map.containsKey('user_thumb')) {
        map['user_thumb'] = avatarBase.isEmpty ? '' : '$avatarBase${persona.avatarPath}';
      }
    }

    for (final key in const ['ip_address', 'ip_address_public']) {
      final ip = map[key];
      if (ip is String && ip.isNotEmpty) map[key] = _ips[ip] ??= _standInIp(ip);
    }

    // Players are often named after their owner ("Jane's iPhone").
    final player = _text(map['platform']) ?? _text(map['product']) ?? 'Player';
    _set(map, 'player', player);
    _set(map, 'player_name', player);

    _set(map, 'channel_call_sign', demoChannelCallSign);
    _set(map, 'optimized_version_title', demoOptimizedVersionTitle);
  }

  String _scrub(String value) {
    final standIn = _names[value];
    if (standIn != null) return standIn;
    final pattern = _replacePattern;
    if (pattern == null) return value;
    return value.replaceAllMapped(pattern, (match) => _lowerReplacements[match[0]!.toLowerCase()]!);
  }

  DemoPersona _personaFor(Map<String, dynamic> row, {int? slot}) {
    final id = _id(row['user_id']);
    final name = _text(row['friendly_name']) ?? _text(row['username']) ?? '';
    final seed = id ?? name.codeUnits.fold<int>(0, (sum, unit) => sum + unit);
    final persona = id != null
        ? _personaById[id] ??= _personaByName[name] ?? _newPersona(seed, slot ?? seed)
        : _personaByName[name] ?? _newPersona(seed, slot ?? seed);
    if (name.isNotEmpty) _personaByName[name] = persona;

    for (final (key, standIn) in [
      ('friendly_name', persona.name),
      ('username', persona.username),
      ('user', persona.username),
      ('email', persona.email),
    ]) {
      final real = _text(row[key]);
      if (real != null) _names.putIfAbsent(real, () => standIn);
    }
    return persona;
  }

  DemoPersona _newPersona(int seed, int slot) {
    final random = Random(seed);
    final letter = String.fromCharCode(0x41 + random.nextInt(26));
    final color = demoAvatarColors[random.nextInt(demoAvatarColors.length)];
    final size = _firstNames.length;
    for (var round = 1; ; round++) {
      for (var i = 0; i < size; i++) {
        final first = _firstNames[(slot.abs() + i) % size];
        final name = round == 1 ? '$first $demoLastName' : '$first $demoLastName $round';
        if (_takenPersonas.add(name)) return DemoPersona(name, letter: letter, color: color);
      }
    }
  }

  /// A row is hidden when one of its own text values contains a hidden phrase. A hidden library
  /// takes every row with its section id along with it.
  bool _isHidden(String server, Map<String, dynamic> row) {
    final hidden = _hidden.putIfAbsent(server, () => {});
    final id = _id(row['section_id']);
    if (id != null && hidden.contains(id)) return true;
    final library = _text(row['section_name']) ?? _text(row['library_name']);
    if (id != null && (demoHidesLibraryType(row) || (library != null && _hides(library)))) {
      hidden.add(id);
      return true;
    }
    return row.values.any((value) => value is String && _hides(value));
  }

  bool _isArchived(String server, Map<String, dynamic> row) =>
      _archivedUsers.contains(_id(row['user_id'])) ||
      (_archivedLibraries[server]?.contains(_id(row['section_id'])) ?? false);

  bool _archives(String name) {
    final lower = name.toLowerCase();
    return lower.isNotEmpty && archivedPhrases.any(lower.contains);
  }

  bool _hides(String text) {
    final lower = text.toLowerCase();
    return hiddenPhrases.any(lower.contains);
  }

  String _standInIp(String ip) {
    var public = false;
    try {
      public = IpAddressHelper.isPublic(ip);
    } catch (_) {}
    // 203.0.113.0/24 is reserved for documentation.
    return public ? '203.0.113.${10 + _publicIps++ % 240}' : '192.168.1.${20 + _privateIps++ % 230}';
  }

  static void _mark(Map<String, dynamic> map, String key) {
    if (map.containsKey(key)) map[key] = 1;
  }

  static void _set(Map<String, dynamic> map, String key, String value) {
    if (_text(map[key]) != null) map[key] = value;
  }

  static final _firstNames = [...demoFirstNames]..sort();

  static String _sortName(Map<String, dynamic> row) =>
      (_text(row['friendly_name']) ?? _text(row['username']) ?? '').toLowerCase();

  static String? _text(Object? value) => value is String && value.isNotEmpty ? value : null;

  static int? _id(Object? value) => value is int ? value : int.tryParse('$value');
}
