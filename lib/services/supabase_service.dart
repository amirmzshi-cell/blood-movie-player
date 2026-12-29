import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/player_models.dart';

class SupabaseService {
  static const String baseUrl = 'https://kspqjyhvammehxvuyova.supabase.co';
  static const String apiKey = 'sb_publishable_4QwLCY7x-_xyFmEX71RT4Q_ZGlNND7x';

  Map<String, String> get _h => {'apikey': apiKey, 'Authorization': 'Bearer $apiKey', 'Content-Type': 'application/json'};

  Future<List<Map<String, dynamic>>> fetchTitles() async {
    final res = await http.get(Uri.parse('$baseUrl/rest/v1/titles?select=*&is_published=eq.true&order=last_content_update.desc'), headers: _h).timeout(const Duration(seconds: 12));
    if (res.statusCode != 200) throw Exception('خطا در دریافت لیست فیلم‌ها');
    return List<Map<String, dynamic>>.from(jsonDecode(res.body));
  }

  Future<MoviePlayerArgs> loadMovieArgs(Map<String, dynamic> title) async {
    final id = title['id'].toString();
    final isSeries = title['type'] == 'series';
    if (!isSeries) {
      final res = await Future.wait([
        http.get(Uri.parse('$baseUrl/rest/v1/video_sources?title_id=eq.$id&select=*'), headers: _h),
        http.get(Uri.parse('$baseUrl/rest/v1/subtitles?title_id=eq.$id&select=*'), headers: _h),
      ]);
      final srcs = (jsonDecode(res[0].body) as List).map((e) => VideoSourceItem.fromJson(e)).where((s) => s.url.isNotEmpty).toList();
      final subs = (jsonDecode(res[1].body) as List).map((e) => SubtitleItem.fromPanel(e)).where((s) => s.url.isNotEmpty).toList();
      return MoviePlayerArgs(
        titleId: id, titleFa: (title['title_fa'] ?? '').toString(), titleEn: (title['title_en'] ?? '').toString(),
        releaseYear: title['release_year'] as int?, posterUrl: title['poster_url']?.toString(),
        imdbId: title['imdb_id']?.toString(), tmdbId: title['tmdb_id']?.toString(),
        sources: srcs, subtitles: subs,
      );
    }
    final seRes = await http.get(Uri.parse('$baseUrl/rest/v1/seasons?title_id=eq.$id&select=*&order=season_number.asc'), headers: _h);
    final seasons = List<Map<String, dynamic>>.from(jsonDecode(seRes.body));
    final List<EpisodeItem> allEps = [];
    for (final s in seasons) {
      final sid = s['id'].toString(), sNum = (s['season_number'] as int?) ?? 1;
      final epRes = await http.get(Uri.parse('$baseUrl/rest/v1/episodes?season_id=eq.$sid&select=*,video_sources(*),subtitles(*)&order=episode_number.asc'), headers: _h);
      for (final e in List<Map<String, dynamic>>.from(jsonDecode(epRes.body))) {
        final srcs = ((e['video_sources'] as List?) ?? []).map((v) => VideoSourceItem.fromJson(v)).where((v) => v.url.isNotEmpty).toList();
        final subs = ((e['subtitles'] as List?) ?? []).map((sb) => SubtitleItem.fromPanel(sb)).where((sb) => sb.url.isNotEmpty).toList();
        allEps.add(EpisodeItem(id: e['id'].toString(), seasonNumber: sNum, episodeNumber: (e['episode_number'] as int?) ?? 1, titleFa: (e['title_fa'] ?? 'قسمت').toString(), sources: srcs, subtitles: subs));
      }
    }
    final first = allEps.isNotEmpty ? allEps.first : null;
    return MoviePlayerArgs(
      titleId: id, titleFa: (title['title_fa'] ?? '').toString(), titleEn: (title['title_en'] ?? '').toString(),
      releaseYear: title['release_year'] as int?, posterUrl: title['poster_url']?.toString(),
      imdbId: title['imdb_id']?.toString(), tmdbId: title['tmdb_id']?.toString(), isSeries: true,
      seasonNumber: first?.seasonNumber, episodeNumber: first?.episodeNumber, episodeId: first?.id,
      sources: first?.sources ?? [], subtitles: first?.subtitles ?? [], episodes: allEps, currentEpisodeIndex: first != null ? 0 : -1,
    );
  }

  Future<void> savePos(String k, int sec) async => (await SharedPreferences.getInstance()).setInt('pos_$k', sec);
  Future<int> getPos(String k) async => (await SharedPreferences.getInstance()).getInt('pos_$k') ?? 0;
}
