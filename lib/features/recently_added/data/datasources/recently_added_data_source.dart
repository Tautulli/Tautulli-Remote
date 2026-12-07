// ignore_for_file: use_null_aware_elements

import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/api/tautulli_connection_adapter.dart';
import '../../../../core/types/media_type.dart';
import '../models/recently_added_model.dart';

abstract class RecentlyAddedDataSource {
  Future<Tuple2<List<RecentlyAddedModel>, bool>> getRecentlyAdded({
    required String tautulliId,
    required int count,
    int? start,
    Set<MediaType> mediaTypes = const {},
    int? sectionId,
  });
}

class RecentlyAddedDataSourceImpl implements RecentlyAddedDataSource {
  final TautulliConnectionAdapter adapter;

  RecentlyAddedDataSourceImpl({required this.adapter});

  @override
  Future<Tuple2<List<RecentlyAddedModel>, bool>> getRecentlyAdded({
    required String tautulliId,
    required int count,
    int? start,
    Set<MediaType> mediaTypes = const {},
    int? sectionId,
  }) async {
    // Tautulli before 2.19 returns every type when sent a list, so each type is its own request.
    // TODO: When MinimumVersion.tautulliServer is 2.19 or later, send the types as one comma-separated media_type and remove the sort below.
    final results = await Future.wait([
      for (final mediaType in mediaTypes.isEmpty ? const <MediaType?>{null} : mediaTypes)
        adapter.call(
          tautulliId: tautulliId,
          action: (client) => client.execute(
            'get_recently_added',
            params: {
              'count': count,
              if (start != null) 'start': start,
              if (mediaType != null) 'media_type': mediaType.value,
              if (sectionId != null) 'section_id': sectionId,
            },
          ),
        ),
    ]);

    List<RecentlyAddedModel> recentList = [
      for (final result in results)
        for (final item in result.data['data']['recently_added']) RecentlyAddedModel.fromJson(item),
    ];

    if (mediaTypes.length > 1) {
      mergeSort(
        recentList,
        compare: (a, b) => (b.addedAt?.millisecondsSinceEpoch ?? 0).compareTo(a.addedAt?.millisecondsSinceEpoch ?? 0),
      );
      recentList = recentList.take(count).toList();
    }

    return Tuple2(recentList, results.last.primaryActive);
  }
}
