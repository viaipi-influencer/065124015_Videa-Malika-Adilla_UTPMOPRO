import 'package:flutter/material.dart';
import '../models.dart';
import '../services/api_service.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets.dart';

/// Halaman ke-6 (detail) yang dibuka dari tab Edukasi.
class ArticleDetailPage extends StatefulWidget {
  final Article article;
  const ArticleDetailPage({super.key, required this.article});

  @override
  State<ArticleDetailPage> createState() => _ArticleDetailPageState();
}

class _ArticleDetailPageState extends State<ArticleDetailPage> {
  late Future<String> _full;

  @override
  void initState() {
    super.initState();
    _full = ApiService.fetchFullText(widget.article.title);
  }

  String _trim(String t) {
    const max = 6000;
    if (t.length <= max) return t;
    final cut = t.lastIndexOf('\n', max);
    return '${t.substring(0, cut > 0 ? cut : max)}\n\n…';
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.article;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        foregroundColor: AppColors.deepPink,
        title: const Text('Artikel',
            style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          ListenableBuilder(
            listenable: AppState.instance,
            builder: (context, _) {
              final saved = AppState.instance.isBookmarked(a.title);
              return IconButton(
                tooltip: saved ? 'Hapus dari tersimpan' : 'Simpan artikel',
                onPressed: () => AppState.instance.toggleBookmark(a),
                icon: Icon(saved ? Icons.favorite : Icons.favorite_border,
                    color: AppColors.pink),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          if (a.thumbnail != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Image.network(a.thumbnail!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink()),
            ),
          const SizedBox(height: 14),
          Text(a.title,
              style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepPink)),
          if (a.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(a.description,
                  style: const TextStyle(color: AppColors.muted)),
            ),
          const SizedBox(height: 14),
          PinkCard(
            child: FutureBuilder<String>(
              future: _full,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.extract,
                          style: const TextStyle(
                              color: AppColors.text, height: 1.55)),
                      const SizedBox(height: 14),
                      const Center(
                          child: CircularProgressIndicator(
                              color: AppColors.pink)),
                    ],
                  );
                }
                if (snap.hasError) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.extract,
                          style: const TextStyle(
                              color: AppColors.text, height: 1.55)),
                      const SizedBox(height: 10),
                      const Text(
                          'Teks lengkap tidak dapat dimuat (offline?). Ringkasan di atas tersimpan di perangkat.',
                          style:
                              TextStyle(fontSize: 12, color: AppColors.muted)),
                    ],
                  );
                }
                return SelectableText(_trim(snap.data!),
                    style: const TextStyle(
                        color: AppColors.text, height: 1.6, fontSize: 14.5));
              },
            ),
          ),
          if (a.url != null)
            Text('Sumber: ${a.url}',
                style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
        ],
      ),
    );
  }
}
