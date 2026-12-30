part of 'geo_ip_bloc.dart';

class GeoIpState extends Equatable {
  final Map<String, GeoIpModel> geoIpMap;
  final Set<String> failedIpAddresses;

  const GeoIpState({
    this.geoIpMap = const {},
    this.failedIpAddresses = const {},
  });

  GeoIpState copyWith({
    Map<String, GeoIpModel>? geoIpMap,
    Set<String>? failedIpAddresses,
  }) {
    return GeoIpState(
      geoIpMap: geoIpMap ?? this.geoIpMap,
      failedIpAddresses: failedIpAddresses ?? this.failedIpAddresses,
    );
  }

  @override
  List<Object> get props => [geoIpMap, failedIpAddresses];
}
