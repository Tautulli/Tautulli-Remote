import '../database/data/models/server_model.dart';
import 'ip_address_helper.dart';

/// Build with `--dart-define=DEMO_DATA=true` to show stand-ins for the people, places and servers
/// in real data, so store screenshots can come from a live server. Replies are rewritten by
/// `lib/core/demo/`; the functions here cover what the app stores itself.
const demoDataEnabled = bool.fromEnvironment('DEMO_DATA');

const _demoServerNames = ['Server One', 'Server Two', 'Server Three', 'Server Four', 'Server Five'];

/// [server]'s name as the app should show it.
String serverDisplayName(ServerModel server) {
  if (!demoDataEnabled) return server.plexName;
  final index = server.sortIndex;
  return index >= 0 && index < _demoServerNames.length ? _demoServerNames[index] : 'Server ${index + 1}';
}

/// A connection [address] as the app should show it. Stand-ins keep a local address local.
String connectionDisplayAddress(String address) {
  if (!demoDataEnabled) return address;
  var public = true;
  try {
    public = IpAddressHelper.isPublic(Uri.tryParse(address)?.host ?? '');
  } catch (_) {}
  return public ? 'https://tautulli.example.com' : 'http://192.168.1.10:8181';
}

/// A device token or header value as the app should show it.
String secretDisplayValue(String value) => demoDataEnabled ? '•' * 32 : value;
