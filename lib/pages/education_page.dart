import 'package:flutter/material.dart';
import '../models.dart';
import '../services/api_service.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'article_detail_page.dart';

class EducationPage extends StatefulWidget {
  const EducationPage({super.key});

  @override
  State<EducationPage> createState() => _EducationPageState();
}

class _EducationPageState extends State<EducationPage> {
  final _searchCtl = TextEditingController();
  List<Article> _topics = [];
  List<Article>? _results; // hasil pencarian (null = tidak sedang mencari)
  bool _loading = true;
  String? _error;
  String _category = 'Semua';
  int _tab = 0;

  static const _categories = [
    'Semua',
    'Siklus',
    'Keluhan',
    'Pencegahan',
    'Kehamilan'
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ApiService.fetchTopics();
      if (!mounted) return;
      setState(() {
        _topics = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _search(String q) async {
    q = q.trim();
    if (q.isEmpty) {
      setState(() => _results = null);
      return;
    }
    FocusScope.of(context).unfocus();
    await AppState.instance.addSearch(q);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ApiService.search(q);
      if (!mounted) return;
      setState(() {
        _results = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _clearSearch() {
    _searchCtl.clear();
    setState(() {
      _results = null;
      _error = null;
    });
  }

  void _open(Article a) {
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => ArticleDetailPage(article: a)));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final s = AppState.instance;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              const PageHeader(
                  'Edukasi Kesehatan', 'Artikel terpercaya seputar kesehatan wanita'),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<int>(
                  segments: [
                    const ButtonSegment(
                        value: 0,
                        icon: Icon(Icons.explore_outlined),
                        label: Text('Jelajahi')),
                    ButtonSegment(
                        value: 1,
                        icon: const Icon(Icons.favorite_border),
                        label: Text('Tersimpan (${s.bookmarks.length})')),
                  ],
                  selected: {_tab},
                  onSelectionChanged: (v) => setState(() => _tab = v.first),
                ),
              ),
              const SizedBox(height: 14),
              if (_tab == 1) ..._savedTab(s) else ..._exploreTab(s),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _savedTab(AppState s) {
    if (s.bookmarks.isEmpty) {
      return const [
        PinkCard(
          padding: EdgeInsets.all(28),
          child: Column(children: [
            Text('💗', style: TextStyle(fontSize: 44)),
            SizedBox(height: 8),
            Text('Belum ada artikel tersimpan',
                style: TextStyle(
                    fontWeight: FontWeight.w700, color: AppColors.text)),
            SizedBox(height: 4),
            Text('Ketuk ikon hati pada artikel untuk menyimpannya.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted)),
          ]),
        ),
      ];
    }
    return s.bookmarks.map((a) => _ArticleCard(article: a, onTap: () => _open(a))).toList();
  }

  List<Widget> _exploreTab(AppState s) {
    final shown = _results ??
        (_category == 'Semua'
            ? _topics
            : _topics.where((a) => a.category == _category).toList());

    return [
      TextField(
        controller: _searchCtl,
        textInputAction: TextInputAction.search,
        onSubmitted: _search,
        decoration: pinkInput('Cari topik (mis. anemia, PCOS)...',
                prefix: const Icon(Icons.search, color: AppColors.pink))
            .copyWith(
          suffixIcon: _results != null
              ? IconButton(
                  icon: const Icon(Icons.close), onPressed: _clearSearch)
              : null,
        ),
      ),
      if (s.searchHistory.isNotEmpty && _results == null) ...[
        const SizedBox(height: 10),
        Row(
          children: [
            const Text('Riwayat pencarian',
                style: TextStyle(fontSize: 12, color: AppColors.muted)),
            const Spacer(),
            GestureDetector(
              onTap: s.clearSearchHistory,
              child: const Text('Hapus',
                  style: TextStyle(fontSize: 12, color: AppColors.deepPink)),
            ),
          ],
        ),
        Wrap(
          spacing: 6,
          children: s.searchHistory
              .map((q) => ActionChip(
                    avatar: const Icon(Icons.history, size: 16),
                    label: Text(q),
                    backgroundColor: Colors.white,
                    onPressed: () {
                      _searchCtl.text = q;
                      _search(q);
                    },
                  ))
              .toList(),
        ),
      ],
      const SizedBox(height: 10),
      if (_results == null)
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: _categories
                .map((c) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c),
                        selected: _category == c,
                        selectedColor: AppColors.softPink,
                        onSelected: (_) => setState(() => _category = c),
                      ),
                    ))
                .toList(),
          ),
        ),
      const SizedBox(height: 12),
      if (_loading)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator(color: AppColors.pink)),
        )
      else if (_error != null)
        PinkCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.wifi_off_rounded,
                  size: 42, color: AppColors.pink),
              const SizedBox(height: 8),
              Text(_error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.text)),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _results != null || _searchCtl.text.isNotEmpty
                    ? () => _search(_searchCtl.text)
                    : _load,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba lagi'),
              ),
            ],
          ),
        )
      else if (shown.isEmpty)
        const PinkCard(
            child: Text('Artikel tidak ditemukan. Coba kata kunci lain.',
                style: TextStyle(color: AppColors.muted)))
      else
        ...shown.map((a) => _ArticleCard(article: a, onTap: () => _open(a))),
      const SizedBox(height: 4),
      const Text('Sumber: Wikipedia Indonesia (CC BY-SA). Bukan pengganti nasihat dokter.',
          style: TextStyle(fontSize: 11.5, color: AppColors.muted)),
    ];
  }
}

class _ArticleCard extends StatelessWidget {
  final Article article;
  final VoidCallback onTap;
  const _ArticleCard({required this.article, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final text = article.extract.isNotEmpty ? article.extract : article.description;
    return PinkCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 76,
              height: 76,
              child: article.thumbnail == null
                  ? const _ThumbPlaceholder()
                  : Image.network(article.thumbnail!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const _ThumbPlaceholder()),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (article.category.isNotEmpty)
                  Text(article.category.toUpperCase(),
                      style: const TextStyle(
                          fontSize: 10.5,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w700,
                          color: AppColors.pink)),
                Text(article.title,
                    style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text)),
                const SizedBox(height: 2),
                Text(text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 12.5, color: AppColors.muted, height: 1.3)),
              ],
            ),
          ),
          ListenableBuilder(
            listenable: AppState.instance,
            builder: (context, _) {
              final saved = AppState.instance.isBookmarked(article.title);
              return IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => AppState.instance.toggleBookmark(article),
                icon: Icon(saved ? Icons.favorite : Icons.favorite_border,
                    color: AppColors.pink),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ThumbPlaceholder extends StatelessWidget {
  const _ThumbPlaceholder();
  @override
  Widget build(BuildContext context) => Container(
        color: AppColors.softPink,
        child: const Icon(Icons.local_florist, color: AppColors.pink, size: 32),
      );
}
