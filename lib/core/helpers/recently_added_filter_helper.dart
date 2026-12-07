import '../../translations/locale_keys.g.dart';
import '../types/media_type.dart';

class RecentlyAddedFilterHelper {
  /// Media types that Recently Added can be filtered by, with their translation keys.
  static const Map<MediaType, String> mediaTypes = {
    MediaType.movie: LocaleKeys.movies_title,
    MediaType.show: LocaleKeys.tv_shows_title,
    MediaType.artist: LocaleKeys.music_title,
    MediaType.otherVideo: LocaleKeys.videos_title,
  };

  /// Media types in a stored filter such as `movie,show`. Empty for `all`.
  static Set<MediaType> fromSetting(String value) {
    final values = value.split(',');
    return mediaTypes.keys.where((mediaType) => values.contains(mediaType.value)).toSet();
  }

  static String toSetting(Set<MediaType> selected) {
    return selected.isEmpty ? 'all' : selected.map((mediaType) => mediaType.value).join(',');
  }

  /// Selecting every media type, or none, is the same as no filter, which is an empty set.
  static Set<MediaType> normalize(Set<MediaType> selected) {
    return selected.length == mediaTypes.length ? const {} : selected;
  }
}
