import 'package:flutter/material.dart';
import '../models/player_models.dart';
import '../services/subtitle_service.dart';

class OnlineSubtitleSearchDialog extends StatefulWidget {
  final MoviePlayerArgs args;
  final Function(SubtitleItem) onSelectSubtitle;
  const OnlineSubtitleSearchDialog({super.key, required this.args, required this.onSelectSubtitle});
  @override
  State<OnlineSubtitleSearchDialog> createState() => _OnlineSubtitleSearchDialogState();
}

class _OnlineSubtitleSearchDialogState extends State<OnlineSubtitleSearchDialog> {
  late TextEditingController _nameC, _imdbC, _tmdbC, _yearC, _seasonC, _epC;
  final _keyC = TextEditingController();
  String _lang = 'ALL';
  bool _loading = false;
  String? _error;
  List<SubtitleItem> _results = [];

  @override
  void initState() {
    super.initState();
    _nameC = TextEditingController(text: widget.args.titleEn.isNotEmpty ? widget.args.titleEn : widget.args.titleFa);
    _imdbC = TextEditingController(text: widget.args.imdbId ?? '');
    _tmdbC = TextEditingController(text: widget.args.tmdbId ?? '');
    _yearC = TextEditingController(text: widget.args.releaseYear?.toString() ?? '');
    _seasonC = TextEditingController(text: widget.args.seasonNumber?.toString() ?? '');
    _epC = TextEditingController(text: widget.args.episodeNumber?.toString() ?? '');
  }

  Future<void> _search() async {
    setState(() { _loading = true; _error = null; _results = []; });
    try {
      final list = await SubtitleService.searchOnline(
        filmName: _nameC.text, imdbId: _imdbC.text, tmdbId: _tmdbC.text,
        year: int.tryParse(_yearC.text), season: int.tryParse(_seasonC.text),
        episode: int.tryParse(_epC.text), language: _lang, subdlApiKey: _keyC.text,
      );
      setState(() {
        _results = list;
        if (list.isEmpty) _error = 'زیرنویسی پیدا نشد (IMDb ID با tt یا کلید SubDL را چک کنید).';
      });
    } catch (e) { setState(() => _error = 'خطا در اتصال به سرویس زیرنویس'); }
    finally { setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(color: Color(0xFF111115), borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        height: MediaQuery.of(context).size.height * 0.85,
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('جست‌وجوی زیرنویس آنلاین', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
            IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close, color: Colors.white)),
          ]),
          Expanded(child: ListView(children: [
            Row(children: [Expanded(child: _f(_nameC, 'نام فیلم / سریال')), const SizedBox(width: 8), SizedBox(width: 85, child: _f(_yearC, 'سال'))]),
            const SizedBox(height: 8),
            Row(children: [Expanded(child: _f(_imdbC, 'IMDb ID (tt...)')), const SizedBox(width: 8), Expanded(child: _f(_tmdbC, 'TMDB ID'))]),
            if (widget.args.isSeries) ...[
              const SizedBox(height: 8),
              Row(children: [Expanded(child: _f(_seasonC, 'فصل')), const SizedBox(width: 8), Expanded(child: _f(_epC, 'قسمت'))]),
            ],
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: _f(_keyC, 'کلید رایگان SubDL (اختیاری)')),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: _lang, dropdownColor: const Color(0xFF1B1B22), style: const TextStyle(color: Colors.white, fontSize: 12),
                items: const [DropdownMenuItem(value: 'ALL', child: Text('همه زبان‌ها')), DropdownMenuItem(value: 'FA', child: Text('فارسی')), DropdownMenuItem(value: 'EN', child: Text('انگلیسی'))],
                onChanged: (v) => setState(() => _lang = v ?? 'ALL'),
              ),
            ]),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: _loading ? null : _search, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914), foregroundColor: Colors.white), child: Text(_loading ? 'در حال جست‌وجو...' : 'جست‌وجو')),
            if (_error != null) Padding(padding: const EdgeInsets.all(10), child: Text(_error!, style: const TextStyle(color: Colors.amber, fontSize: 12))),
            ..._results.map((s) => ListTile(
              title: Text(s.title, style: const TextStyle(color: Colors.white, fontSize: 13)),
              subtitle: Text('زبان: ${s.language}', style: const TextStyle(color: Colors.grey, fontSize: 11)),
              trailing: const Icon(Icons.download_rounded, color: Color(0xFFE50914)),
              onTap: () { Navigator.pop(context); widget.onSelectSubtitle(s); },
            )),
          ])),
        ]),
      ),
    );
  }

  Widget _f(TextEditingController c, String h) => TextField(
    controller: c, style: const TextStyle(color: Colors.white, fontSize: 12),
    decoration: InputDecoration(labelText: h, labelStyle: const TextStyle(color: Colors.grey, fontSize: 11), filled: true, fillColor: Colors.black54, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
  );
}
