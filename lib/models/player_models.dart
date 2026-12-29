import 'package:flutter/material.dart';

class VideoSourceItem {
  final String quality, audioType, url, format;
  const VideoSourceItem({required this.quality, required this.url, this.audioType = 'subbed', this.format = 'mp4'});
  factory VideoSourceItem.fromJson(Map<String, dynamic> j) => VideoSourceItem(
    quality: (j['quality'] ?? '720p').toString(), audioType: (j['audio_type'] ?? 'subbed').toString(),
    url: (j['video_url'] ?? '').toString().trim(), format: (j['format'] ?? 'mp4').toString(),
  );
}

class SubtitleItem {
  final String id, title, language, url;
  final bool isLocal;
  const SubtitleItem({required this.id, required this.title, required this.language, required this.url, this.isLocal = false});
  factory SubtitleItem.fromPanel(Map<String, dynamic> j) => SubtitleItem(
    id: (j['id'] ?? '').toString(), title: (j['label'] ?? j['language'] ?? 'زیرنویس').toString(),
    language: (j['language'] ?? 'fa').toString(), url: (j['subtitle_url'] ?? '').toString().trim(),
  );
}

class EpisodeItem {
  final String id, titleFa;
  final int seasonNumber, episodeNumber;
  final List<VideoSourceItem> sources;
  final List<SubtitleItem> subtitles;
  const EpisodeItem({required this.id, required this.seasonNumber, required this.episodeNumber, required this.titleFa, required this.sources, required this.subtitles});
}

class MoviePlayerArgs {
  final String titleId, titleFa, titleEn;
  final int? releaseYear, seasonNumber, episodeNumber;
  final String? posterUrl, imdbId, tmdbId, episodeId;
  final bool isSeries;
  final List<VideoSourceItem> sources;
  final List<SubtitleItem> subtitles;
  final List<EpisodeItem> episodes;
  final int currentEpisodeIndex;
  const MoviePlayerArgs({
    required this.titleId, required this.titleFa, required this.titleEn,
    this.releaseYear, this.posterUrl, this.imdbId, this.tmdbId,
    this.isSeries = false, this.seasonNumber, this.episodeNumber, this.episodeId,
    required this.sources, this.subtitles = const [], this.episodes = const [], this.currentEpisodeIndex = -1,
  });
}

class SubtitleStyleConfig {
  double fontSize, bottomMargin, delaySeconds;
  Color textColor, bgColor;
  bool enabled;
  SubtitleStyleConfig({
    this.fontSize = 22.0, this.textColor = Colors.white,
    this.bgColor = const Color(0x99000000), this.bottomMargin = 32.0,
    this.delaySeconds = 0.0, this.enabled = true,
  });
}
