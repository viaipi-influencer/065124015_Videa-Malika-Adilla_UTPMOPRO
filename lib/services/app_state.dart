import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models.dart';

/// State global + Local Storage (SharedPreferences).
/// Semua data disimpan sebagai JSON string di perangkat.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  late SharedPreferences _prefs;

  // ---- Pengaturan ----
  String name = 'Cantik';
  int cycleLength = 28;
  int periodLength = 5;
  bool reminderOn = true;
  int reminderDays = 3;

  // ---- Data ----
  List<PeriodLog> periods = [];
  List<JournalEntry> journals = [];
  List<Article> bookmarks = [];
  List<String> searchHistory = [];

  // =====================================================
  //  LOAD & SAVE (Local Storage)
  // =====================================================
  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    name = _prefs.getString('name') ?? 'Cantik';
    cycleLength = _prefs.getInt('cycleLength') ?? 28;
    periodLength = _prefs.getInt('periodLength') ?? 5;
    reminderOn = _prefs.getBool('reminderOn') ?? true;
    reminderDays = _prefs.getInt('reminderDays') ?? 3;
    periods = _decodeList(_prefs.getString('periods'), PeriodLog.fromJson);
    journals = _decodeList(_prefs.getString('journals'), JournalEntry.fromJson);
    bookmarks = _decodeList(_prefs.getString('bookmarks'), Article.fromJson);
    searchHistory = _prefs.getStringList('searchHistory') ?? [];
    _sort();
  }

  List<T> _decodeList<T>(String? raw, T Function(Map<String, dynamic>) f) {
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => f(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _save() async {
    _sort();
    await _prefs.setString('name', name);
    await _prefs.setInt('cycleLength', cycleLength);
    await _prefs.setInt('periodLength', periodLength);
    await _prefs.setBool('reminderOn', reminderOn);
    await _prefs.setInt('reminderDays', reminderDays);
    await _prefs.setString(
        'periods', jsonEncode(periods.map((e) => e.toJson()).toList()));
    await _prefs.setString(
        'journals', jsonEncode(journals.map((e) => e.toJson()).toList()));
    await _prefs.setString(
        'bookmarks', jsonEncode(bookmarks.map((e) => e.toJson()).toList()));
    await _prefs.setStringList('searchHistory', searchHistory);
    notifyListeners();
  }

  void _sort() {
    periods.sort((a, b) => b.start.compareTo(a.start));
    journals.sort((a, b) {
      final c = b.date.compareTo(a.date);
      return c != 0 ? c : b.id.compareTo(a.id);
    });
  }

  String newId() => DateTime.now().microsecondsSinceEpoch.toString();

  // =====================================================
  //  PENGATURAN
  // =====================================================
  Future<void> updateSettings({
    String? name,
    int? cycleLength,
    int? periodLength,
    bool? reminderOn,
    int? reminderDays,
  }) async {
    if (name != null) this.name = name.trim().isEmpty ? 'Cantik' : name.trim();
    if (cycleLength != null) this.cycleLength = cycleLength;
    if (periodLength != null) this.periodLength = periodLength;
    if (reminderOn != null) this.reminderOn = reminderOn;
    if (reminderDays != null) this.reminderDays = reminderDays;
    await _save();
  }

  Future<void> resetAll() async {
    await _prefs.clear();
    name = 'Cantik';
    cycleLength = 28;
    periodLength = 5;
    reminderOn = true;
    reminderDays = 3;
    periods = [];
    journals = [];
    bookmarks = [];
    searchHistory = [];
    notifyListeners();
  }

  // =====================================================
  //  HAID
  // =====================================================
  Future<void> startPeriod(DateTime d) async {
    d = dateOnly(d);
    if (periodLogFor(d) != null) return;
    periods.add(PeriodLog(id: newId(), start: d));
    await _save();
  }

  Future<void> endPeriod(DateTime d) async {
    d = dateOnly(d);
    // periods sudah terurut menurun -> yang pertama dengan start <= d
    for (final p in periods) {
      if (!p.start.isAfter(d)) {
        p.end = d;
        break;
      }
    }
    await _save();
  }

  Future<void> deletePeriod(String id) async {
    periods.removeWhere((p) => p.id == id);
    await _save();
  }

  PeriodLog? periodLogFor(DateTime d) {
    d = dateOnly(d);
    for (final p in periods) {
      final end = p.end ?? p.start.add(Duration(days: periodLength - 1));
      if (!d.isBefore(p.start) && !d.isAfter(end)) return p;
    }
    return null;
  }

  // =====================================================
  //  PREDIKSI SIKLUS
  // =====================================================
  DateTime get today => dateOnly(DateTime.now());

  PeriodLog? get lastPeriod => periods.isEmpty ? null : periods.first;

  /// Rata-rata siklus dari 3 siklus terakhir; jika data kurang, pakai input pengguna.
  int get avgCycle {
    if (periods.length < 2) return cycleLength;
    final sorted = [...periods]..sort((a, b) => a.start.compareTo(b.start));
    final diffs = <int>[];
    for (var i = 1; i < sorted.length; i++) {
      final d = daysBetween(sorted[i - 1].start, sorted[i].start);
      if (d >= 15 && d <= 60) diffs.add(d);
    }
    if (diffs.isEmpty) return cycleLength;
    final recent = diffs.length > 3 ? diffs.sublist(diffs.length - 3) : diffs;
    return (recent.reduce((a, b) => a + b) / recent.length).round();
  }

  DateTime? get nextPeriod => lastPeriod == null
      ? null
      : lastPeriod!.start.add(Duration(days: avgCycle));

  int? get daysUntilNext =>
      nextPeriod == null ? null : daysBetween(today, nextPeriod!);

  int? get cycleDay =>
      lastPeriod == null ? null : daysBetween(lastPeriod!.start, today) + 1;

  DayType dayType(DateTime day) {
    day = dateOnly(day);
    if (periodLogFor(day) != null) return DayType.period;
    final last = lastPeriod;
    if (last == null) return DayType.none;
    for (var k = 1; k <= 6; k++) {
      final s = last.start.add(Duration(days: avgCycle * k));
      final e = s.add(Duration(days: periodLength - 1));
      if (!day.isBefore(s) && !day.isAfter(e)) return DayType.predictedPeriod;
      final ov = s.subtract(const Duration(days: 14));
      if (day == ov) return DayType.ovulation;
      if (!day.isBefore(ov.subtract(const Duration(days: 5))) &&
          !day.isAfter(ov.add(const Duration(days: 1)))) {
        return DayType.fertile;
      }
    }
    return DayType.none;
  }

  String get phase {
    if (lastPeriod == null) return 'Belum ada data';
    switch (dayType(today)) {
      case DayType.period:
        return 'Fase Menstruasi';
      case DayType.ovulation:
        return 'Hari Ovulasi';
      case DayType.fertile:
        return 'Masa Subur';
      default:
        return (cycleDay ?? 0) > avgCycle - 14 ? 'Fase Luteal' : 'Fase Folikular';
    }
  }

  /// Teks pengingat; null bila tidak perlu ditampilkan.
  String? get reminderMessage {
    if (!reminderOn || nextPeriod == null) return null;
    if (periodLogFor(today) != null) return null;
    final d = daysUntilNext!;
    if (d >= 0 && d <= reminderDays) {
      return d == 0
          ? 'Haid diperkirakan datang hari ini. Siapkan pembalut ya 🌸'
          : 'Haid diperkirakan $d hari lagi. Yuk siapkan perlengkapanmu 🌸';
    }
    if (d < 0 && d >= -14) {
      return 'Haid terlambat ${-d} hari dari perkiraan. Catat jika sudah mulai.';
    }
    return null;
  }

  // =====================================================
  //  JURNAL
  // =====================================================
  Future<void> saveJournal(JournalEntry e) async {
    final i = journals.indexWhere((x) => x.id == e.id);
    if (i >= 0) {
      journals[i] = e;
    } else {
      journals.add(e);
    }
    await _save();
  }

  Future<void> deleteJournal(String id) async {
    journals.removeWhere((j) => j.id == id);
    await _save();
  }

  List<JournalEntry> journalsOn(DateTime d) =>
      journals.where((j) => dateOnly(j.date) == dateOnly(d)).toList();

  // =====================================================
  //  BOOKMARK & RIWAYAT PENCARIAN (data dari API disimpan lokal)
  // =====================================================
  bool isBookmarked(String title) => bookmarks.any((a) => a.title == title);

  Future<void> toggleBookmark(Article a) async {
    if (isBookmarked(a.title)) {
      bookmarks.removeWhere((x) => x.title == a.title);
    } else {
      bookmarks.insert(0, a);
    }
    await _save();
  }

  Future<void> addSearch(String q) async {
    q = q.trim();
    if (q.isEmpty) return;
    searchHistory.remove(q);
    searchHistory.insert(0, q);
    if (searchHistory.length > 8) {
      searchHistory = searchHistory.sublist(0, 8);
    }
    await _save();
  }

  Future<void> clearSearchHistory() async {
    searchHistory = [];
    await _save();
  }
}
