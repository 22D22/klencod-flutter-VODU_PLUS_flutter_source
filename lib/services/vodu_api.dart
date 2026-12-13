import 'package:dio/dio.dart';
import '../models/media_item.dart';

/// Thin client for the legacy VODU v1 API surface recovered from the supplied APK.
/// Endpoint names are present in the APK; request verbs/parameters and response
/// schemas still need confirmation against an authorized API specification.
class VoduApi {
  VoduApi({Dio? dio}) : _dio = dio ?? Dio() {
    _dio.options = BaseOptions(
      baseUrl: const String.fromEnvironment(
        'VODU_API_BASE_URL',
        defaultValue: 'https://isp.vodu.me/api/',
      ),
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 18),
      sendTimeout: const Duration(seconds: 15),
      responseType: ResponseType.json,
      headers: const {
        'Accept': 'application/json',
        'User-Agent': 'VODUPlus/1.0 (Android; Flutter)',
      },
    );
  }

  final Dio _dio;

  Future<dynamic> _get(String path, {Map<String, dynamic>? query}) async {
    final response = await _dio.get<dynamic>(path, queryParameters: query);
    return response.data;
  }

  Future<List<MediaItem>> home() async {
    final data = await _get('v1/home');
    return _extractItems(data);
  }

  Future<List<MediaItem>> movies({int page = 1}) async {
    final data = await _get('v1/movies', query: {'page': page});
    return _extractItems(data);
  }

  Future<List<MediaItem>> series({int page = 1}) async {
    final data = await _get('v1/series', query: {'page': page});
    return _extractItems(data);
  }

  Future<List<MediaItem>> search(String query) async {
    final data = await _get('v1/search', query: {'query': query});
    return _extractItems(data);
  }

  Future<List<MediaItem>> tvList({int page = 1}) async {
    final data = await _get('v1/tvList', query: {'page': page});
    return _extractItems(data);
  }

  Future<dynamic> movieDetails(String id) => _get('v1/getMovie', query: {'id': id});
  Future<dynamic> single(String id) => _get('v1/getSingle', query: {'id': id});
  Future<dynamic> splash() => _get('v1/splash');
  Future<dynamic> genres() => _get('v1/genres');
  Future<dynamic> categories() => _get('v1/getCategories');
  Future<dynamic> slider() => _get('v1/slider');

  List<MediaItem> _extractItems(dynamic payload) {
    final candidates = <dynamic>[];
    void walk(dynamic value, [int depth = 0]) {
      if (depth > 4 || value == null) return;
      if (value is List) {
        if (value.isNotEmpty && value.first is Map) candidates.add(value);
        for (final child in value.take(6)) {
          if (child is Map || child is List) walk(child, depth + 1);
        }
      } else if (value is Map) {
        for (final entry in value.entries) {
          final key = entry.key.toString().toLowerCase();
          final child = entry.value;
          if (child is List && (key.contains('movie') || key.contains('data') || key.contains('result') || key.contains('item') || key.contains('list') || key.contains('slider') || key.contains('series') || key.contains('tv'))) {
            candidates.add(child);
          }
          if (child is Map || child is List) walk(child, depth + 1);
        }
      }
    }
    walk(payload);
    for (final candidate in candidates) {
      final items = candidate.whereType<Map>().map((e) => MediaItem.fromJson(Map<String, dynamic>.from(e))).where((e) => e.title != 'Untitled').toList();
      if (items.isNotEmpty) return items;
    }
    if (payload is List) {
      return payload.whereType<Map>().map((e) => MediaItem.fromJson(Map<String, dynamic>.from(e))).where((e) => e.title != 'Untitled').toList();
    }
    return const [];
  }
}
