# HaidKu 🌸
Aplikasi jurnal harian, pengingat jadwal haid, dan edukasi kesehatan wanita (Flutter).

**Opsi data: 3 (Kombinasi)** — Public API (Wikipedia Indonesia) + Local Storage (SharedPreferences).

## Cara menjalankan
```bash
flutter create . --org com.haidku --project-name haidku   # generate folder android/ios (sekali saja)
flutter pub get
flutter run
```
Tambahkan izin internet di `android/app/src/main/AndroidManifest.xml` (di dalam tag <manifest>, sebelum <application>):
```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

## Struktur
```
lib/
 ├─ main.dart                 # entry point + Bottom Navigation (5 tab)
 ├─ theme.dart, widgets.dart  # tema pink & komponen UI
 ├─ models.dart               # PeriodLog, JournalEntry, Article
 ├─ services/
 │   ├─ app_state.dart        # Local Storage + logika prediksi siklus
 │   └─ api_service.dart      # Public REST API (http)
 └─ pages/
     ├─ home_page.dart  calendar_page.dart  journal_page.dart
     ├─ education_page.dart  profile_page.dart
     └─ journal_form.dart  article_detail_page.dart
```
