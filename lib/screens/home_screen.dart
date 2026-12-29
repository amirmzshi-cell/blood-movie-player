import 'package:flutter/material.dart';
import '../models/player_models.dart';
import '../services/supabase_service.dart';
import 'player_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _supa = SupabaseService();
  final _urlCtrl = TextEditingController();
  final _nameCtrl = TextEditingController(text: 'پخش لینک مستقیم');
  List<Map<String, dynamic>> _titles = [];
  bool _loading = true;
  String? _err;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _err = null; });
    try { final list = await _supa.fetchTitles(); setState(() => _titles = list); }
    catch (e) { setState(() => _err = e.toString()); }
    finally { setState(() => _loading = false); }
  }

  void _playDirectUrl() {
    final u = _urlCtrl.text.trim(); if (u.isEmpty) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => BloodMoviePlayerScreen(args: MoviePlayerArgs(
      titleId: 'direct_${u.hashCode}', titleFa: _nameCtrl.text.trim().isEmpty ? 'BLOOD MOVIE' : _nameCtrl.text.trim(),
      titleEn: _nameCtrl.text.trim(), sources: [VideoSourceItem(quality: '1080p', url: u, format: u.contains('.m3u8') ? 'hls' : 'mp4')],
    ))));
  }

  Future<void> _openTitle(Map<String, dynamic> t) async {
    showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator(color: Color(0xFFE50914))));
    try {
      final args = await _supa.loadMovieArgs(t);
      if (!mounted) return;
      Navigator.pop(context);
      Navigator.push(context, MaterialPageRoute(builder: (_) => BloodMoviePlayerScreen(args: args)));
    } catch (e) {
      if (mounted) { Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطا: $e'))); }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF07070B),
        appBar: AppBar(backgroundColor: const Color(0xFF101016), title: const Text('BLOOD MOVIE', style: TextStyle(color: Color(0xFFE50914), fontWeight: FontWeight.w900)), actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh, color: Colors.white))]),
        body: ListView(padding: const EdgeInsets.all(14), children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFF14141C), borderRadius: BorderRadius.circular(14)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Text('پخش لینک مستقیم واقعی (MP4 / M3U8)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 8),
              TextField(controller: _nameCtrl, style: const TextStyle(color: Colors.white, fontSize: 12), decoration: const InputDecoration(hintText: 'نام فیلم', hintStyle: TextStyle(color: Colors.grey))),
              TextField(controller: _urlCtrl, style: const TextStyle(color: Colors.white, fontSize: 12), decoration: const InputDecoration(hintText: 'https://.../movie.mp4', hintStyle: TextStyle(color: Colors.grey))),
              const SizedBox(height: 8),
              ElevatedButton(onPressed: _playDirectUrl, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914), foregroundColor: Colors.white), child: const Text('اجرا در BLOOD MOVIE PLAYER')),
            ]),
          ),
          const SizedBox(height: 18),
          const Text('فیلم‌ها و سریال‌های پنل مدیریت', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 10),
          if (_loading) const Center(child: Padding(padding: EdgeInsets.all(30), child: CircularProgressIndicator(color: Color(0xFFE50914)))),
          if (_err != null) Text(_err!, style: const TextStyle(color: Colors.redAccent)),
          GridView.builder(
            shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: _titles.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 0.62, crossAxisSpacing: 10, mainAxisSpacing: 10),
            itemBuilder: (_, i) {
              final t = _titles[i];
              return GestureDetector(
                onTap: () => _openTitle(t),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(12), child: t['poster_url'] != null && t['poster_url'].toString().isNotEmpty ? Image.network(t['poster_url'], fit: BoxFit.cover) : Container(color: Colors.white10))),
                  const SizedBox(height: 4),
                  Text((t['title_fa'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                ]),
              );
            },
          ),
        ]),
      ),
    );
  }
}
