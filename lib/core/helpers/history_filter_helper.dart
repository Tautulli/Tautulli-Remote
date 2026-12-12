class HistoryFilterHelper {
  static const List<List<String>> _groups = [
    ['movie', 'episode', 'track', 'live'],
    ['directPlay', 'directStream', 'transcode'],
  ];

  /// Unchecking every option in a group is the same as no filter, so that group is returned with every option checked.
  static Map<String, bool> normalize(Map<String, bool> filterMap) {
    return {
      for (final group in _groups)
        for (final key in group) key: (filterMap[key] ?? true) || group.every((k) => filterMap[k] == false),
    };
  }
}
