import 'dart:io';

import 'package:easy_localization/easy_localization.dart';

import '../../features/geo_ip/data/models/geo_ip_model.dart';
import '../../translations/locale_keys.g.dart';

class IpAddressHelper {
  /// Whether [ipAddress] can have a location. Tautulli sends a blank address when it doesn't know it.
  static bool hasLocation(String? ipAddress) =>
      ipAddress != null && InternetAddress.tryParse(ipAddress) != null && isPublic(ipAddress);

  /// Returns the known parts of [geoIp] as 'City, Region Code', or 'Unknown' if there are none.
  static String location(GeoIpModel geoIp) {
    final place = [?geoIp.city, ?geoIp.region].join(', ');
    final location = [if (place.isNotEmpty) place, ?geoIp.code].join(' ');

    return location.isEmpty ? LocaleKeys.unknown_title.tr() : location;
  }

  /// Returns true if IP address is not a loopback, link local, or private IP.
  ///
  /// Throws a generic exception if [ipAddress] cannot be parsed.
  static bool isPublic(String ipAddress) {
    final parsedAddress = InternetAddress.tryParse(ipAddress);

    if (parsedAddress == null) {
      throw Exception();
    }

    if (parsedAddress.isLinkLocal || parsedAddress.isLoopback) {
      return false;
    }

    if (parsedAddress.type == InternetAddressType.IPv4) {
      List<int> octets =
          parsedAddress.address.split('.').map((e) => int.parse(e)).toList();

      if ((octets[0] == 10) ||
          (octets[0] == 172 && octets[1] >= 16 && octets[1] <= 31) ||
          (octets[0] == 192 && octets[1] == 168)) {
        return false;
      }
    }

    if (parsedAddress.type == InternetAddressType.IPv6) {
      if (parsedAddress.address.startsWith('fe80')) {
        return false;
      }
    }

    return true;
  }
}
