DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

int daysBetween(DateTime a, DateTime b) =>
    dateOnly(b).difference(dateOnly(a)).inDays;

/// Catatan satu periode haid.
class PeriodLog {
  final String id;
  DateTime start;
  DateTime? end; // null = belum ditandai selesai (pakai lama haid default)

  PeriodLog({required this.id, required this.start, this.end});

  Map<String, dynamic> toJson() => {
        'id': id,
        'start': start.toIso8601String(),
        'end': end?.toIso8601String(),
      };

  factory PeriodLog.fromJson(Map<String, dynamic> j) => PeriodLog(
        id: j['id'] as String,
        start: dateOnly(DateTime.parse(j['start'] as String)),
        end: j['end'] == null
            ? null
            : dateOnly(DateTime.parse(j['end'] as String)),
      );
}

/// Satu entri jurnal harian.
class JournalEntry {
  final String id;
  DateTime date;
  String mood;
  List<String> symptoms;
  String note;

  JournalEntry({
    required this.id,
    required this.date,
    required this.mood,
    required this.symptoms,
    required this.note,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'mood': mood,
        'symptoms': symptoms,
        'note': note,
      };

  factory JournalEntry.fromJson(Map<String, dynamic> j) => JournalEntry(
        id: j['id'] as String,
        date: dateOnly(DateTime.parse(j['date'] as String)),
        mood: (j['mood'] ?? 'Tenang') as String,
        symptoms: List<String>.from(j['symptoms'] ?? const []),
        note: (j['note'] ?? '') as String,
      );
}

/// Artikel edukasi dari Public API (Wikipedia Indonesia).
class Article {
  final String title;
  final String description;
  final String extract;
  final String? thumbnail;
  final String? url;
  String category;

  Article({
    required this.title,
    required this.description,
    required this.extract,
    this.thumbnail,
    this.url,
    this.category = '',
  });

  factory Article.fromSummary(Map<String, dynamic> j) => Article(
        title: (j['title'] ?? '') as String,
        description: (j['description'] ?? '') as String,
        extract: (j['extract'] ?? '') as String,
        thumbnail: (j['thumbnail'] as Map?)?['source'] as String?,
        url: ((j['content_urls'] as Map?)?['mobile'] as Map?)?['page']
            as String?,
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'extract': extract,
        'thumbnail': thumbnail,
        'url': url,
        'category': category,
      };

  factory Article.fromJson(Map<String, dynamic> j) => Article(
        title: (j['title'] ?? '') as String,
        description: (j['description'] ?? '') as String,
        extract: (j['extract'] ?? '') as String,
        thumbnail: j['thumbnail'] as String?,
        url: j['url'] as String?,
        category: (j['category'] ?? '') as String,
      );
}

enum DayType { period, predictedPeriod, ovulation, fertile, none }
