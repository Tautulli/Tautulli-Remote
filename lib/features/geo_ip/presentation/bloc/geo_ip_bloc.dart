import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/database/data/models/server_model.dart';
import '../../../logging/domain/usecases/logging.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../../data/models/geo_ip_model.dart';
import '../../domain/usecases/geo_ip.dart';

part 'geo_ip_event.dart';
part 'geo_ip_state.dart';

class GeoIpBloc extends Bloc<GeoIpEvent, GeoIpState> {
  final GeoIp geoIp;
  final Logging logging;
  final SettingsBloc settingsBloc;

  GeoIpBloc({
    required this.geoIp,
    required this.logging,
    required this.settingsBloc,
  }) : super(const GeoIpState()) {
    on<GeoIpFetched>(_onGeoIpFetched);
  }

  void _onGeoIpFetched(
    GeoIpFetched event,
    Emitter<GeoIpState> emit,
  ) async {
    if (state.geoIpMap.containsKey(event.ipAddress)) return;

    emit(
      state.copyWith(failedIpAddresses: {...state.failedIpAddresses}..remove(event.ipAddress)),
    );

    final failureOrGeoIp = await geoIp.lookup(
      tautulliId: event.server.tautulliId,
      ipAddress: event.ipAddress,
    );

    failureOrGeoIp.fold(
      (failure) {
        logging.error('GeoIP :: Failed to lookup ${event.ipAddress} [$failure]');

        return emit(
          state.copyWith(failedIpAddresses: {...state.failedIpAddresses, event.ipAddress}),
        );
      },
      (geoIp) {
        settingsBloc.add(
          SettingsUpdatePrimaryActive(
            tautulliId: event.server.tautulliId,
            primaryActive: geoIp.value2,
          ),
        );

        return emit(
          state.copyWith(geoIpMap: {...state.geoIpMap, event.ipAddress: geoIp.value1}),
        );
      },
    );
  }
}
