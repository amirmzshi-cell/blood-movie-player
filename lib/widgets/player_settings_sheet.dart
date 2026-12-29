import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import '../models/player_models.dart';

class PlayerSettingsSheet extends StatefulWidget {
  final List<VideoSourceItem> sources;
  final int activeSourceIndex;
  final double rate, audioDelay, brightness, volume;
  final List<SubtitleItem> subtitles;
  final String activeSubtitleId;
  final SubtitleStyleConfig subStyle;
  final List<AudioTrack> audioTracks;
  final AudioTrack activeAudio;
  final bool autoNext;
  final Function(int) onQualityChange;
  final Function(double) onRateChange, onAudioDelayChange, onBrightnessChange, onVolumeChange;
  final Function(SubtitleItem?) onSubtitleSelect;
  final VoidCallback onPickLocalSubtitle, onSearchOnlineSubtitle, onToggleLock, onToggleRotate;
  final Function(SubtitleStyleConfig) onSubStyleChange;
  final Function(AudioTrack) onAudioTrackChange;
  final Function(bool) onAutoNextChange;

  const PlayerSettingsSheet({
    super.key, required this.sources, required this.activeSourceIndex, required this.rate,
    required this.subtitles, required this.activeSubtitleId, required this.subStyle,
    required this.audioTracks, required this.activeAudio, required this.audioDelay,
    required this.autoNext, required this.brightness, required this.volume,
    required this.onQualityChange, required this.onRateChange, required this.onSubtitleSelect,
    required this.onPickLocalSubtitle, required this.onSearchOnlineSubtitle, required this.onSubStyleChange,
    required this.onAudioTrackChange, required this.onAudioDelayChange, required this.onAutoNextChange,
    required this.onToggleLock, required this.onToggleRotate, required this.onBrightnessChange, required this.onVolumeChange,
  });

  @override
  State<PlayerSettingsSheet> createState() => _PlayerSettingsSheetState();
}

class _PlayerSettingsSheetState extends State<PlayerSettingsSheet> {
  late SubtitleStyleConfig _st;
  late double _aDelay, _bright, _vol;
  late bool _autoN;

  @override
  void initState() {
    super.initState();
    _st = widget.subStyle; _aDelay = widget.audioDelay; _bright = widget.brightness; _vol = widget.volume; _autoN = widget.autoNext;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.84,
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(color: Color(0xFF0E0E12), borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        child: ListView(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('تنظیمات پیشرفته BLOOD MOVIE PLAYER', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
            IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close, color: Colors.white)),
          ]),
          const Divider(color: Colors.white12),
          _sec('کیفیت تصویر'),
          Wrap(spacing: 6, children: List.generate(widget.sources.length, (i) {
            final s = widget.sources[i];
            return ChoiceChip(label: Text('${s.quality} (${s.audioType == 'dubbed' ? 'دوبله' : 'زیرنویس'})', style: const TextStyle(color: Colors.white, fontSize: 11)), selected: i == widget.activeSourceIndex, selectedColor: const Color(0xFFE50914), backgroundColor: Colors.white10, onSelected: (_) { Navigator.pop(context); widget.onQualityChange(i); });
          })),
          _sec('سرعت پخش (0.25x تا 2x)'),
          Wrap(spacing: 6, children: [0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0].map((r) => ChoiceChip(label: Text('${r}x', style: const TextStyle(color: Colors.white, fontSize: 11)), selected: widget.rate == r, selectedColor: const Color(0xFFE50914), backgroundColor: Colors.white10, onSelected: (_) => widget.onRateChange(r))).toList()),
          _sec('سیستم زیرنویس'),
          Row(children: [
            Expanded(child: ElevatedButton.icon(onPressed: () { Navigator.pop(context); widget.onPickLocalSubtitle(); }, icon: const Icon(Icons.folder_open, size: 15), label: const Text('آپلود زیرنویس', style: TextStyle(fontSize: 11)), style: ElevatedButton.styleFrom(backgroundColor: Colors.white12, foregroundColor: Colors.white))),
            const SizedBox(width: 8),
            Expanded(child: ElevatedButton.icon(onPressed: () { Navigator.pop(context); widget.onSearchOnlineSubtitle(); }, icon: const Icon(Icons.search, size: 15), label: const Text('جست‌وجوی زیرنویس آنلاین', style: TextStyle(fontSize: 11)), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914), foregroundColor: Colors.white))),
          ]),
          const SizedBox(height: 6),
          Wrap(spacing: 6, children: [
            ChoiceChip(label: const Text('خاموش', style: TextStyle(color: Colors.white, fontSize: 11)), selected: !_st.enabled, selectedColor: const Color(0xFFE50914), backgroundColor: Colors.white10, onSelected: (_) { setState(() => _st.enabled = false); widget.onSubtitleSelect(null); }),
            ...widget.subtitles.map((sub) => ChoiceChip(label: Text('${sub.title} (${sub.language})', style: const TextStyle(color: Colors.white, fontSize: 11)), selected: _st.enabled && widget.activeSubtitleId == sub.id, selectedColor: const Color(0xFFE50914), backgroundColor: Colors.white10, onSelected: (_) { setState(() => _st.enabled = true); widget.onSubtitleSelect(sub); })),
          ]),
          _sec('تأخیر زیرنویس (دقت 0.1 ثانیه): ${_st.delaySeconds.toStringAsFixed(1)}s'),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton(onPressed: () { setState(() => _st.delaySeconds -= 0.1); widget.onSubStyleChange(_st); }, icon: const Icon(Icons.remove_circle_outline, color: Colors.white)),
            Text('${_st.delaySeconds >= 0 ? '+' : ''}${_st.delaySeconds.toStringAsFixed(1)}s', style: const TextStyle(color: Color(0xFFE50914), fontWeight: FontWeight.bold)),
            IconButton(onPressed: () { setState(() => _st.delaySeconds += 0.1); widget.onSubStyleChange(_st); }, icon: const Icon(Icons.add_circle_outline, color: Colors.white)),
            TextButton(onPressed: () { setState(() => _st.delaySeconds = 0); widget.onSubStyleChange(_st); }, child: const Text('صفر')),
          ]),
          _sec('اندازه، رنگ، پس‌زمینه و محل زیرنویس'),
          Slider(value: _st.fontSize, min: 14, max: 38, activeColor: const Color(0xFFE50914), onChanged: (v) { setState(() => _st.fontSize = v); widget.onSubStyleChange(_st); }),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _dot(Colors.white, () { setState(() => _st.textColor = Colors.white); widget.onSubStyleChange(_st); }),
            _dot(Colors.yellowAccent, () { setState(() => _st.textColor = Colors.yellowAccent); widget.onSubStyleChange(_st); }),
            _dot(Colors.greenAccent, () { setState(() => _st.textColor = Colors.greenAccent); widget.onSubStyleChange(_st); }),
            const Text('کادر:', style: TextStyle(color: Colors.grey, fontSize: 11)),
            _dot(const Color(0x99000000), () { setState(() => _st.bgColor = const Color(0x99000000)); widget.onSubStyleChange(_st); }),
            _dot(Colors.transparent, () { setState(() => _st.bgColor = Colors.transparent); widget.onSubStyleChange(_st); }),
          ]),
          Slider(value: _st.bottomMargin, min: 10, max: 140, activeColor: Colors.white, onChanged: (v) { setState(() => _st.bottomMargin = v); widget.onSubStyleChange(_st); }),
          _sec('فایل صوتی و تأخیر صدا (${_aDelay.toStringAsFixed(1)}s)'),
          Wrap(spacing: 6, children: widget.audioTracks.where((a) => a.id != 'no').map((a) => ChoiceChip(label: Text(a.title ?? a.language ?? a.id, style: const TextStyle(color: Colors.white, fontSize: 11)), selected: widget.activeAudio.id == a.id, selectedColor: const Color(0xFFE50914), backgroundColor: Colors.white10, onSelected: (_) => widget.onAudioTrackChange(a))).toList()),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton(onPressed: () { setState(() => _aDelay -= 0.1); widget.onAudioDelayChange(_aDelay); }, icon: const Icon(Icons.remove, color: Colors.white)),
            Text('${_aDelay.toStringAsFixed(1)}s', style: const TextStyle(color: Colors.white, fontSize: 12)),
            IconButton(onPressed: () { setState(() => _aDelay += 0.1); widget.onAudioDelayChange(_aDelay); }, icon: const Icon(Icons.add, color: Colors.white)),
          ]),
          _sec('روشنایی و صدا'),
          Slider(value: _bright, min: 0.2, max: 1.0, activeColor: Colors.amber, onChanged: (v) { setState(() => _bright = v); widget.onBrightnessChange(v); }),
          Slider(value: _vol, min: 0.0, max: 100.0, activeColor: const Color(0xFFE50914), onChanged: (v) { setState(() => _vol = v); widget.onVolumeChange(v); }),
          SwitchListTile(title: const Text('پخش خودکار قسمت بعدی', style: TextStyle(color: Colors.white, fontSize: 12)), activeColor: const Color(0xFFE50914), value: _autoN, onChanged: (v) { setState(() => _autoN = v); widget.onAutoNextChange(v); }),
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: () { Navigator.pop(context); widget.onToggleLock(); }, icon: const Icon(Icons.lock, color: Colors.white, size: 15), label: const Text('قفل صفحه', style: TextStyle(color: Colors.white, fontSize: 12)))),
            const SizedBox(width: 8),
            Expanded(child: OutlinedButton.icon(onPressed: () { Navigator.pop(context); widget.onToggleRotate(); }, icon: const Icon(Icons.screen_rotation, color: Colors.white, size: 15), label: const Text('چرخش صفحه', style: TextStyle(color: Colors.white, fontSize: 12)))),
          ]),
        ]),
      ),
    );
  }
  Widget _sec(String t) => Padding(padding: const EdgeInsets.only(top: 10, bottom: 4), child: Text(t, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)));
  Widget _dot(Color c, VoidCallback fn) => GestureDetector(onTap: fn, child: Container(width: 24, height: 24, decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: Colors.white54))));
}
