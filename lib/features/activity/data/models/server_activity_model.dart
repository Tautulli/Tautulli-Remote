import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/types/bloc_status.dart';
import 'activity_model.dart';

class ServerActivityModel extends Equatable {
  final int sortIndex;
  final String serverName;
  final String tautulliId;
  final BlocStatus status;

  /// Whether [activityList] is from a load that worked. If not, it being empty does not mean that nothing is playing.
  final bool loaded;
  final List<ActivityModel> activityList;
  final int copyCount;
  final int directPlayCount;
  final int transcodeCount;
  final int lanBandwidth;
  final int wanBandwidth;
  final Failure? failure;

  const ServerActivityModel({
    required this.sortIndex,
    required this.serverName,
    required this.tautulliId,
    required this.status,
    required this.loaded,
    required this.activityList,
    required this.copyCount,
    required this.directPlayCount,
    required this.transcodeCount,
    required this.lanBandwidth,
    required this.wanBandwidth,
    this.failure,
  });

  ServerActivityModel copyWith({
    final int? sortIndex,
    final String? serverName,
    final String? tautulliId,
    final BlocStatus? status,
    final bool? loaded,
    final List<ActivityModel>? activityList,
    final int? copyCount,
    final int? directPlayCount,
    final int? transcodeCount,
    final int? lanBandwidth,
    final int? wanBandwidth,
    final Failure? failure,
  }) {
    return ServerActivityModel(
      sortIndex: sortIndex ?? this.sortIndex,
      serverName: serverName ?? this.serverName,
      tautulliId: tautulliId ?? this.tautulliId,
      status: status ?? this.status,
      loaded: loaded ?? this.loaded,
      activityList: activityList ?? this.activityList,
      copyCount: copyCount ?? this.copyCount,
      directPlayCount: directPlayCount ?? this.directPlayCount,
      transcodeCount: transcodeCount ?? this.transcodeCount,
      lanBandwidth: lanBandwidth ?? this.lanBandwidth,
      wanBandwidth: wanBandwidth ?? this.wanBandwidth,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [
        sortIndex,
        serverName,
        tautulliId,
        status,
        loaded,
        activityList,
        copyCount,
        directPlayCount,
        transcodeCount,
        lanBandwidth,
        wanBandwidth,
        failure,
      ];
}
