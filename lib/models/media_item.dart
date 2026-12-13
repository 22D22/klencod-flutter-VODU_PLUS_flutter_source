class MediaItem {
  const MediaItem({
    required this.id,
    required this.title,
    this.overview = '',
    this.poster = '',
    this.backdrop = '',
    this.year = '',
    this.rating = '',
    this.type = 'movie',
    this.streamUrl = '',
    this.raw = const {},
  });

  final String id;
  final String title;
  final String overview;
  final String poster;
  final String backdrop;
  final String year;
  final String rating;
  final String type;
  final String streamUrl;
  final Map<String, dynamic> raw;

  static String _string(dynamic value) => value == null ? '' : value.toString();
  static String _first(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      final value = map[key];
      if (value != null && value.toString().trim().isNotEmpty) return value.toString();
    }
    return '';
  }

  factory MediaItem.fromJson(Map<String, dynamic> json) {
    final id = _first(json, ['id', 'movie_id', 'video_id', 'tv_id', 'slug']);
    final title = _first(json, ['title', 'name', 'movie_name', 'original_title', 'label']);
    final poster = _first(json, ['poster', 'poster_url', 'poster_path', 'thumbnail', 'image', 'image_url', 'cover']);
    final backdrop = _first(json, ['backdrop', 'backdrop_path', 'banner', 'banner_url', 'cover_url', 'landscape']);
    final stream = _first(json, ['stream_url', 'video_url', 'url', 'file', 'hls', 'play_url']);
    return MediaItem(
      id: id.isEmpty ? title : id,
      title: title.isEmpty ? 'Untitled' : title,
      overview: _first(json, ['overview', 'description', 'story', 'plot', 'synopsis']),
      poster: _normalizeImage(poster),
      backdrop: _normalizeImage(backdrop.isEmpty ? poster : backdrop),
      year: _first(json, ['year', 'release_year', 'release_date', 'date']),
      rating: _first(json, ['rating', 'imdb_rating', 'vote_average', 'rate']),
      type: _first(json, ['type', 'content_type']).toLowerCase().contains('tv') ? 'tv' : 'movie',
      streamUrl: stream,
      raw: json,
    );
  }

  static String _normalizeImage(String value) {
    if (value.isEmpty) return '';
    if (value.startsWith('//')) return 'https:$value';
    return value;
  }

  factory MediaItem.demo({required String title, required String image, String year = '2025', String rating = '8.4'}) => MediaItem(
    id: title,
    title: title,
    poster: image,
    backdrop: image,
    year: year,
    rating: rating,
  );
}
