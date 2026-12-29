import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../models/player_models.dart';

class SubtitleService {
  static Future<SubtitleItem?> pickLocalSubtitle() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['srt', 'ass', 'ssa', 'vtt']);
    if (result == null || result.files.isEmpty || result.files.single.path == null) return null;
    final f = result.files.single;
    return SubtitleItem(id: 'local_${DateTime.now().millisecondsSinceEpoch}', title: f.name, language: 'LOCAL', url: f.path!, isLocal: true);
  }

  static Future<List<SubtitleItem>> searchOnline({
    String? filmName, String? imdbId, String? tmdbId, int? year, int? season, int? episode, String language = 'ALL', String subdlApiKey = '',
  }) async {
    final List<SubtitleItem> found = [];
    if (subdlApiKey.trim().isNotEmpty) {
      final p = <String, String>{'api_key': subdlApiKey.trim()};
      if ((imdbId ?? '').trim().isNotEmpty) p['imdb_id'] = imdbId!.trim();
      if ((tmdbId ?? '').trim().isNotEmpty) p['tmdb_id'] = tmdbId!.trim();
      if ((filmName ?? '').trim().isNotEmpty) p['film_name'] = filmName!.trim();
      if (year != null) p['year'] = year.toString();
      if (season != null) { p['type'] = 'tv'; p['season_number'] = season.toString(); if (episode != null) p['episode_number'] = episode.toString(); }
      if (language != 'ALL') p['languages'] = language;
      final res = await http.get(Uri.https('api.subdl.com', '/api/v1/subtitles', p)).timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        for (final item in ((jsonDecode(res.body)['subtitles'] as List?) ?? [])) {
          final dl = (item['url'] ?? '').toString(); if (dl.isEmpty) continue;
          found.add(SubtitleItem(
            id: 'subdl_${item['sd_id'] ?? dl.hashCode}', title: (item['release_name'] ?? item['name'] ?? 'SubDL').toString(),
            language: (item['lang'] ?? language).toString().toUpperCase(), url: dl.startsWith('http') ? dl : 'https://dl.subdl.com$dl',
          ));
        }
      }
    }
    final cleanImdb = (imdbId ?? '').trim();
    if (cleanImdb.startsWith('tt')) {
      final path = (season != null && episode != null) ? '/subtitles/series/$cleanImdb:$season:$episode.json' : '/subtitles/movie/$cleanImdb.json';
      final res = await http.get(Uri.parse('https://opensubtitles-v3.strem.io$path')).timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        for (final item in ((jsonDecode(res.body)['subtitles'] as List?) ?? [])) {
          final lang = (item['lang'] ?? 'unknown').toString();
          if (language == 'FA' && !lang.toLowerCase().contains('per') && !lang.toLowerCase().contains('fa')) continue;
          if (language == 'EN' && !lang.toLowerCase().contains('eng') && !lang.toLowerCase().contains('en')) continue;
          final u = (item['url'] ?? '').toString(); if (u.isEmpty) continue;
          found.add(SubtitleItem(id: 'os_${item['id'] ?? u.hashCode}', title: 'OpenSubtitles (${lang.toUpperCase()})', language: lang.toUpperCase(), url: u));
        }
      }
    }
    return found;
  }

  static Future<String> prepareSubtitleFile(SubtitleItem sub) async {
    if (sub.isLocal) return sub.url;
    if (!sub.url.contains('dl.subdl.com') && !sub.url.endsWith('.zip')) return sub.url;
    final res = await http.get(Uri.parse(sub.url)).timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) throw Exception('خطا در دانلود زیرنویس');
    final dir = await getTemporaryDirectory();
    if (sub.url.endsWith('.zip') || (res.headers['content-type'] ?? '').contains('zip')) {
      for (final file in ZipDecoder().decodeBytes(res.bodyBytes)) {
        final n = file.name.toLowerCase();
        if (file.isFile && (n.endsWith('.srt') || n.endsWith('.ass') || n.endsWith('.ssa') || n.endsWith('.vtt'))) {
          final out = File('${dir.path}/${DateTime.now().millisecondsSinceEpoch}_${file.name.split('/').last}');
          await out.writeAsBytes(file.content as List<int>); return out.path;
        }
      }
      throw Exception('فایل زیرنویس داخل بسته زیپ پیدا نشد');
    }
    final out = File('${dir.path}/${DateTime.now().millisecondsSinceEpoch}.srt');
    await out.writeAsBytes(res.bodyBytes); return out.path;
  }
}
