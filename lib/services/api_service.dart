import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class Topic {
  final String title;
  final String category;
  const Topic(this.title, this.category);
}

/// Daftar topik edukasi (judul artikel Wikipedia Indonesia).
const List<Topic> eduTopics = [
  Topic('Menstruasi', 'Siklus'),
  Topic('Siklus menstruasi', 'Siklus'),
  Topic('Ovulasi', 'Siklus'),
  Topic('Pubertas', 'Siklus'),
  Topic('Menopause', 'Siklus'),
  Topic('Sindrom pramenstruasi', 'Keluhan'),
  Topic('Dismenore', 'Keluhan'),
  Topic('Endometriosis', 'Keluhan'),
  Topic('Sindrom ovarium polikistik', 'Keluhan'),
  Topic('Anemia', 'Keluhan'),
  Topic('Kanker serviks', 'Pencegahan'),
  Topic('Kanker payudara', 'Pencegahan'),
  Topic('Kontrasepsi', 'Pencegahan'),
  Topic('Kesehatan reproduksi', 'Pencegahan'),
  Topic('Kehamilan', 'Kehamilan'),
  Topic('Persalinan', 'Kehamilan'),
  Topic('Menyusui', 'Kehamilan'),
];

/// Public REST API: Wikipedia Indonesia (gratis, tanpa API key).
class ApiService {
  static const _host = 'id.wikipedia.org';
  static const _timeout = Duration(seconds: 12);
  static const _headers = {
    'User-Agent': 'HaidKuApp/1.0 (tugas praktikum mobile programming)',
    'Accept': 'application/json',
  };

  static dynamic _decode(http.Response res) {
    if (res.statusCode != 200) {
      throw ApiException('Server mengembalikan kode ${res.statusCode}');
    }
    return jsonDecode(utf8.decode(res.bodyBytes));
  }

  static Future<http.Response> _get(Uri uri) async {
    try {
      return await http.get(uri, headers: _headers).timeout(_timeout);
    } on TimeoutException {
      throw ApiException('Koneksi terlalu lama. Coba lagi.');
    } catch (_) {
      throw ApiException('Tidak dapat terhubung. Periksa koneksi internetmu.');
    }
  }

  /// GET /api/rest_v1/page/summary/{judul}
  static Future<Article> fetchSummary(String title) async {
    final uri = Uri.https(
        _host, '/api/rest_v1/page/summary/${title.replaceAll(' ', '_')}');
    final data = _decode(await _get(uri)) as Map<String, dynamic>;
    return Article.fromSummary(data);
  }

  /// Ambil semua topik secara paralel. Topik yang gagal dilewati.
  static Future<List<Article>> fetchTopics() async {
    final results = await Future.wait(eduTopics.map((t) async {
      try {
        final a = await fetchSummary(t.title);
        a.category = t.category;
        return a;
      } catch (_) {
        return null;
      }
    }));
    final list = results.whereType<Article>().toList();
    if (list.isEmpty) {
      throw ApiException('Tidak dapat memuat artikel. Periksa koneksi internetmu.');
    }
    return list;
  }

  /// GET /w/rest.php/v1/search/title?q=...
  static Future<List<Article>> search(String q) async {
    final uri = Uri.https(_host, '/w/rest.php/v1/search/title',
        {'q': q, 'limit': '12'});
    final data = _decode(await _get(uri)) as Map<String, dynamic>;
    final pages = (data['pages'] as List?) ?? [];
    return pages.map((p) {
      final m = p as Map<String, dynamic>;
      var thumb = (m['thumbnail'] as Map?)?['url'] as String?;
      if (thumb != null && thumb.startsWith('//')) thumb = 'https:$thumb';
      final desc = (m['description'] ?? '') as String;
      return Article(
        title: (m['title'] ?? '') as String,
        description: desc,
        extract: desc,
        thumbnail: thumb,
        url: 'https://$_host/wiki/${m['key']}',
        category: 'Hasil pencarian',
      );
    }).toList();
  }

  /// GET /w/api.php?action=query&prop=extracts (teks lengkap artikel)
  static Future<String> fetchFullText(String title) async {
    final uri = Uri.https(_host, '/w/api.php', {
      'action': 'query',
      'prop': 'extracts',
      'explaintext': '1',
      'exsectionformat': 'plain',
      'redirects': '1',
      'format': 'json',
      'origin': '*',
      'titles': title,
    });
    final data = _decode(await _get(uri)) as Map<String, dynamic>;
    final pages = (data['query']?['pages'] as Map?) ?? {};
    if (pages.isEmpty) throw ApiException('Artikel tidak ditemukan');
    final text = ((pages.values.first as Map)['extract'] ?? '') as String;
    if (text.trim().isEmpty) throw ApiException('Artikel kosong');
    return text.trim();
  }
}
