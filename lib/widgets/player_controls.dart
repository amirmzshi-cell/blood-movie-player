import 'package:flutter/material.dart';

class PlayerControls extends StatelessWidget {
  final String titleFa, qualityLabel;
  final bool isSeries, playing, showVolBar, isLandscape;
  final int? seasonNumber, episodeNumber;
  final Duration pos, dur;
  final double volume, rate;
  final VoidCallback onBack, onOpenSettings, onPlayPause, onReplay10, onForward10, onToggleVolBar, onToggleFullscreen;
  final Function(double) onVolumeChange, onSeek;

  const PlayerControls({
    super.key, required this.titleFa, required this.isSeries, this.seasonNumber, this.episodeNumber,
    required this.playing, required this.pos, required this.dur, required this.volume,
    required this.showVolBar, required this.qualityLabel, required this.rate, required this.isLandscape,
    required this.onBack, required this.onOpenSettings, required this.onPlayPause, required this.onReplay10,
    required this.onForward10, required this.onToggleVolBar, required this.onVolumeChange,
    required this.onSeek, required this.onToggleFullscreen,
  });

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return d.inHours > 0 ? '${d.inHours}:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final rem = (dur - pos).isNegative ? Duration.zero : (dur - pos);
    final maxMs = dur.inMilliseconds > 0 ? dur.inMilliseconds.toDouble() : 1.0;

    return Stack(children: [
      // ۲. نوار بالایی
      Positioned(
        top: 0, left: 0, right: 0,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black87, Colors.transparent])),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Row(children: [
              IconButton(icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20), onPressed: onBack),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(titleFa, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14), overflow: TextOverflow.ellipsis),
                if (isSeries) Text('فصل ${seasonNumber ?? 1} - قسمت ${episodeNumber ?? 1}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
              ])),
              IconButton(icon: const Icon(Icons.settings, color: Colors.white), onPressed: onOpenSettings),
            ]),
          ),
        ),
      ),
      // ۳. کنترل‌های وسط صفحه
      Center(
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(iconSize: 38, icon: const Icon(Icons.replay_10, color: Colors.white), onPressed: onReplay10),
          const SizedBox(width: 28),
          GestureDetector(
            onTap: onPlayPause,
            child: Container(
              width: 68, height: 68,
              decoration: BoxDecoration(color: Colors.black54, shape: BoxShape.circle, border: Border.all(color: Colors.white60, width: 1.5)),
              child: Icon(playing ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 40),
            ),
          ),
          const SizedBox(width: 28),
          IconButton(iconSize: 38, icon: const Icon(Icons.forward_10, color: Colors.white), onPressed: onForward10),
        ]),
      ),
      // ۴. نوار کنترل پایین
      Positioned(
        bottom: 0, left: 0, right: 0,
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
          decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Colors.black, Colors.transparent])),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (showVolBar) SizedBox(width: 180, child: Slider(value: volume, min: 0, max: 100, activeColor: const Color(0xFFE50914), onChanged: onVolumeChange)),
            Row(children: [
              IconButton(icon: Icon(playing ? Icons.pause : Icons.play_arrow, color: Colors.white), onPressed: onPlayPause),
              IconButton(icon: Icon(volume == 0 ? Icons.volume_off : Icons.volume_up, color: Colors.white, size: 20), onPressed: onToggleVolBar),
              Text(_fmt(pos), style: const TextStyle(color: Colors.white, fontSize: 11)),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6), trackHeight: 3),
                  child: Slider(value: pos.inMilliseconds.toDouble().clamp(0, maxMs), min: 0, max: maxMs, activeColor: const Color(0xFFE50914), inactiveColor: Colors.white24, onChanged: onSeek),
                ),
              ),
              Text('-${_fmt(rem)}', style: const TextStyle(color: Colors.white70, fontSize: 11)),
              TextButton(onPressed: onOpenSettings, style: TextButton.styleFrom(minimumSize: Size.zero, padding: const EdgeInsets.symmetric(horizontal: 6)), child: Text(qualityLabel, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))),
              TextButton(onPressed: onOpenSettings, style: TextButton.styleFrom(minimumSize: Size.zero, padding: const EdgeInsets.symmetric(horizontal: 6)), child: Text('${rate}x', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))),
              IconButton(icon: Icon(isLandscape ? Icons.fullscreen_exit : Icons.fullscreen, color: Colors.white), onPressed: onToggleFullscreen),
            ]),
          ]),
        ),
      ),
    ]);
  }
}
