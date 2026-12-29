import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import '../models/player_models.dart';
import '../services/subtitle_service.dart';
import '../services/supabase_service.dart';
import '../widgets/player_controls.dart';
import '../widgets/player_settings_sheet.dart';
import '../widgets/subtitle_tools_sheet.dart';

class BloodMoviePlayerScreen extends StatefulWidget {
  final MoviePlayerArgs args;
  const BloodMoviePlayerScreen({super.key, required this.args});
  @override
  State<BloodMoviePlayerScreen> createState() => _BloodMoviePlayerScreenState();
}

class _BloodMoviePlayerScreenState extends State<BloodMoviePlayerScreen> {
  late final Player _player;
  late final VideoController _controller;
  final _supa = SupabaseService();
  late MoviePlayerArgs _args;
  int _srcIdx = 0;
  List<SubtitleItem> _subs = [];
  String _activeSubId = '';
  final SubtitleStyleConfig _subStyle = SubtitleStyleConfig();
  Duration _pos = Duration.zero, _dur = Duration.zero;
  bool _playing = true, _buffering = true, _showControls = true, _locked = false, _isLandscape = true, _autoNext = true, _showVolBar = false, _offline = false;
  double _volume = 100.0, _brightness = 1.0, _rate = 1.0, _audioDelay = 0.0;
  String? _errorMsg;
  Timer? _hideTimer, _saveTimer;
  StreamSubscription? _netSub;

  @override
  void initState() {
    super.initState();
    _args = widget.args; _subs = List.from(_args.subtitles);
    _player = Player(); _controller = VideoController(_player);
    _setOrientation(true); _initStreams(); _openMedia(_srcIdx);
  }

  void _initStreams() {
    _player.stream.position.listen((p) => mounted ? setState(() => _pos = p) : null);
    _player.stream.duration.listen((d) => mounted ? setState(() => _dur = d) : null);
    _player.stream.playing.listen((v) => mounted ? setState(() => _playing = v) : null);
    _player.stream.buffering.listen((v) => mounted ? setState(() => _buffering = v) : null);
    _player.stream.error.listen((e) { if (e.isNotEmpty && mounted) setState(() => _errorMsg = 'خطا در پخش: $e'); });
    _player.stream.completed.listen((done) {
      if (done && _autoNext && _args.isSeries && _args.currentEpisodeIndex + 1 < _args.episodes.length) _playEpisode(_args.currentEpisodeIndex + 1);
    });
    _netSub = Connectivity().onConnectivityChanged.listen((res) {
      final off = res.contains(ConnectivityResult.none);
      if (mounted) setState(() => _offline = off);
      if (!off && _errorMsg != null) _openMedia(_srcIdx);
    });
    _saveTimer = Timer.periodic(const Duration(seconds: 6), (_) => _supa.savePos('${_args.titleId}_${_args.episodeId ?? 'movie'}', _pos.inSeconds));
    _resetHide();
  }

  Future<void> _openMedia(int index) async {
    if (_args.sources.isEmpty) { setState(() => _errorMsg = 'هیچ لینک پخشی ثبت نشده است'); return; }
    setState(() { _srcIdx = index; _errorMsg = null; _buffering = true; });
    final oldPos = _pos;
    await _player.open(Media(_args.sources[index].url));
    await _player.setRate(_rate); await _player.setVolume(_volume);
    if (oldPos.inSeconds > 3) await _player.seek(oldPos);
    else { final saved = await _supa.getPos('${_args.titleId}_${_args.episodeId ?? 'movie'}'); if (saved > 5) await _player.seek(Duration(seconds: saved)); }
    if (_subs.isNotEmpty && _activeSubId.isEmpty) await _applySub(_subs.first);
  }

  void _playEpisode(int idx) {
    final ep = _args.episodes[idx];
    setState(() {
      _pos = Duration.zero; _subs = List.from(ep.subtitles); _activeSubId = '';
      _args = MoviePlayerArgs(titleId: _args.titleId, titleFa: _args.titleFa, titleEn: _args.titleEn, releaseYear: _args.releaseYear, imdbId: _args.imdbId, tmdbId: _args.tmdbId, isSeries: true, seasonNumber: ep.seasonNumber, episodeNumber: ep.episodeNumber, episodeId: ep.id, sources: ep.sources, subtitles: ep.subtitles, episodes: _args.episodes, currentEpisodeIndex: idx);
    });
    _openMedia(0);
  }

  Future<void> _applySub(SubtitleItem? sub) async {
    if (sub == null) { setState(() { _subStyle.enabled = false; _activeSubId = ''; }); await _player.setSubtitleTrack(SubtitleTrack.no()); return; }
    try {
      final path = await SubtitleService.prepareSubtitleFile(sub);
      await _player.setSubtitleTrack(SubtitleTrack.uri(path, title: sub.title, language: sub.language));
      setState(() { _subStyle.enabled = true; _activeSubId = sub.id; if (!_subs.any((s) => s.id == sub.id)) _subs.add(sub); });
    } catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطا در زیرنویس: $e'))); }
  }

  Future<void> _mpv(String k, String v) async { if (_player.platform is NativePlayer) await (_player.platform as NativePlayer).setProperty(k, v); }
  void _setOrientation(bool land) {
    _isLandscape = land; SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations(land ? [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight] : [DeviceOrientation.portraitUp]);
  }
  void _resetHide() { _hideTimer?.cancel(); _hideTimer = Timer(const Duration(seconds: 4), () { if (mounted && _playing && !_showVolBar) setState(() => _showControls = false); }); }

  @override
  void dispose() {
    _hideTimer?.cancel(); _saveTimer?.cancel(); _netSub?.cancel(); _player.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge); SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () { if (!_locked) { setState(() { _showControls = !_showControls; _showVolBar = false; }); if (_showControls) _resetHide(); } },
        child: Stack(fit: StackFit.expand, children: [
          Center(child: Video(
            controller: _controller, controls: NoVideoControls,
            subtitleViewConfiguration: _subStyle.enabled
                ? SubtitleViewConfiguration(style: GoogleFonts.vazirmatn(fontSize: _subStyle.fontSize, color: _subStyle.textColor, backgroundColor: _subStyle.bgColor, height: 1.4), textAlign: TextAlign.center, padding: EdgeInsets.fromLTRB(16, 0, 16, _subStyle.bottomMargin))
                : const SubtitleViewConfiguration(visible: false),
          )),
          if (_brightness < 1.0) IgnorePointer(child: Container(color: Colors.black.withOpacity(1.0 - _brightness))),
          if (_buffering) const Center(child: CircularProgressIndicator(color: Color(0xFFE50914))),
          if (_offline || _errorMsg != null) Center(child: Container(padding: const EdgeInsets.all(16), color: Colors.black87, child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(_offline ? 'اتصال اینترنت قطع است' : _errorMsg!, style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: () => _openMedia(_srcIdx), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914)), child: const Text('تلاش مجدد', style: TextStyle(color: Colors.white))),
          ]))),
          if (_locked) Positioned(top: 24, right: 24, child: IconButton(icon: const Icon(Icons.lock_open, color: Color(0xFFE50914), size: 30), onPressed: () => setState(() { _locked = false; _showControls = true; _resetHide(); }))),
          if (_showControls && !_locked) PlayerControls(
            titleFa: _args.titleFa, isSeries: _args.isSeries, seasonNumber: _args.seasonNumber, episodeNumber: _args.episodeNumber,
            playing: _playing, pos: _pos, dur: _dur, volume: _volume, showVolBar: _showVolBar,
            qualityLabel: _args.sources.isNotEmpty ? _args.sources[_srcIdx].quality : 'HD', rate: _rate, isLandscape: _isLandscape,
            onBack: () => Navigator.pop(context), onOpenSettings: _openSettings,
            onPlayPause: () { _player.playOrPause(); _resetHide(); },
            onReplay10: () { _player.seek(_pos - const Duration(seconds: 10)); _resetHide(); },
            onForward10: () { _player.seek(_pos + const Duration(seconds: 10)); _resetHide(); },
            onToggleVolBar: () => setState(() => _showVolBar = !_showVolBar),
            onVolumeChange: (v) { setState(() => _volume = v); _player.setVolume(v); },
            onSeek: (v) { _player.seek(Duration(milliseconds: v.toInt())); _resetHide(); },
            onToggleFullscreen: () => setState(() => _setOrientation(!_isLandscape)),
          ),
        ]),
      ),
    );
  }

  void _openSettings() {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_) => PlayerSettingsSheet(
      sources: _args.sources, activeSourceIndex: _srcIdx, rate: _rate, subtitles: _subs, activeSubtitleId: _activeSubId, subStyle: _subStyle,
      audioTracks: _player.state.tracks.audio, activeAudio: _player.state.track.audio, audioDelay: _audioDelay, autoNext: _autoNext,
      brightness: _brightness, volume: _volume, onQualityChange: _openMedia,
      onRateChange: (r) { setState(() => _rate = r); _player.setRate(r); }, onSubtitleSelect: _applySub,
      onPickLocalSubtitle: () async { final s = await SubtitleService.pickLocalSubtitle(); if (s != null) await _applySub(s); },
      onSearchOnlineSubtitle: () => showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_) => OnlineSubtitleSearchDialog(args: _args, onSelectSubtitle: _applySub)),
      onSubStyleChange: (st) { setState(() {}); _mpv('sub-delay', st.delaySeconds.toStringAsFixed(1)); },
      onAudioTrackChange: (t) => _player.setAudioTrack(t),
      onAudioDelayChange: (d) { setState(() => _audioDelay = d); _mpv('audio-delay', d.toStringAsFixed(1)); },
      onAutoNextChange: (v) => setState(() => _autoNext = v),
      onToggleLock: () => setState(() { _locked = true; _showControls = false; }),
      onToggleRotate: () => setState(() => _setOrientation(!_isLandscape)),
      onBrightnessChange: (v) => setState(() => _brightness = v),
      onVolumeChange: (v) { setState(() => _volume = v); _player.setVolume(v); },
    ));
  }
}
