import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'journal_form.dart';

class HomePage extends StatelessWidget {
  final void Function(int) onGoTo;
  const HomePage({super.key, required this.onGoTo});

  static const _tips = [
    'Minum air putih minimal 8 gelas sehari, terutama saat haid.',
    'Kompres hangat di perut bawah dapat membantu meredakan kram haid.',
    'Konsumsi makanan kaya zat besi (bayam, daging, kacang) saat haid.',
    'Tidur cukup 7–8 jam membantu menstabilkan suasana hati.',
    'Ganti pembalut setiap 4–6 jam untuk menjaga kebersihan area intim.',
    'Olahraga ringan seperti yoga atau jalan santai bisa mengurangi nyeri haid.',
    'Catat gejalamu setiap hari agar pola siklus lebih mudah dikenali.',
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final s = AppState.instance;
        final reminder = s.reminderMessage;
        final tip = _tips[DateTime.now()
                .difference(DateTime(DateTime.now().year))
                .inDays %
            _tips.length];
        final inPeriod = s.periodLogFor(s.today) != null;
        final d = s.daysUntilNext;

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              PageHeader('Halo, ${s.name} 💗',
                  DateFormat('EEEE, d MMMM y', 'id_ID').format(DateTime.now())),

              // ---- Kartu siklus ----
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.pink, AppColors.deepPink],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                        color: AppColors.pink.withOpacity(0.35),
                        blurRadius: 20,
                        offset: const Offset(0, 10)),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 104,
                          height: 104,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 104,
                                height: 104,
                                child: CircularProgressIndicator(
                                  value: s.cycleDay == null
                                      ? 0
                                      : (s.cycleDay! / s.avgCycle)
                                          .clamp(0.0, 1.0),
                                  strokeWidth: 9,
                                  backgroundColor: Colors.white24,
                                  valueColor: const AlwaysStoppedAnimation(
                                      Colors.white),
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text('Hari ke',
                                      style: TextStyle(
                                          color: Colors.white70, fontSize: 12)),
                                  Text('${s.cycleDay ?? '-'}',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 32,
                                          fontWeight: FontWeight.w800)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                    color: Colors.white24,
                                    borderRadius: BorderRadius.circular(20)),
                                child: Text(s.phase,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600)),
                              ),
                              const SizedBox(height: 10),
                              const Text('Haid berikutnya',
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 13)),
                              Text(
                                d == null
                                    ? 'Belum ada data'
                                    : d >= 0
                                        ? '$d hari lagi'
                                        : 'Terlambat ${-d} hari',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800),
                              ),
                              if (s.nextPeriod != null)
                                Text(
                                    DateFormat('d MMM y', 'id_ID')
                                        .format(s.nextPeriod!),
                                    style: const TextStyle(
                                        color: Colors.white70, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.deepPink),
                        onPressed: () => inPeriod
                            ? s.endPeriod(s.today)
                            : s.startPeriod(s.today),
                        icon: Icon(inPeriod
                            ? Icons.check_circle_outline
                            : Icons.water_drop_outlined),
                        label: Text(inPeriod
                            ? 'Haid selesai hari ini'
                            : 'Mulai haid hari ini'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ---- Pengingat ----
              if (reminder != null)
                PinkCard(
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: AppColors.softPink,
                        child: Icon(Icons.notifications_active,
                            color: AppColors.deepPink),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Text(reminder,
                              style: const TextStyle(
                                  color: AppColors.text,
                                  fontWeight: FontWeight.w600))),
                    ],
                  ),
                ),

              // ---- Mood cepat ----
              const SectionTitle('Bagaimana perasaanmu hari ini?'),
              PinkCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: moodEmoji.entries.map((m) {
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () =>
                          showJournalSheet(context, initialMood: m.key),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Column(
                          children: [
                            Text(m.value, style: const TextStyle(fontSize: 30)),
                            const SizedBox(height: 2),
                            Text(m.key,
                                style: const TextStyle(
                                    fontSize: 11, color: AppColors.muted)),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              // ---- Tips ----
              const SectionTitle('Tips hari ini'),
              PinkCard(
                child: Row(
                  children: [
                    const Text('💡', style: TextStyle(fontSize: 26)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(tip,
                            style: const TextStyle(
                                color: AppColors.text, height: 1.4))),
                  ],
                ),
              ),

              // ---- Jurnal terbaru ----
              SectionTitle('Jurnal terbaru',
                  trailing: TextButton(
                      onPressed: () => onGoTo(2),
                      child: const Text('Lihat semua'))),
              if (s.journals.isEmpty)
                PinkCard(
                  onTap: () => onGoTo(2),
                  child: const Text(
                      'Belum ada jurnal. Ketuk untuk mulai menulis 📝',
                      style: TextStyle(color: AppColors.muted)),
                )
              else
                ...s.journals.take(2).map((j) => PinkCard(
                      onTap: () => onGoTo(2),
                      child: Row(
                        children: [
                          Text(moodEmoji[j.mood] ?? '🌸',
                              style: const TextStyle(fontSize: 28)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    DateFormat('d MMM y', 'id_ID')
                                        .format(j.date),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.deepPink)),
                                Text(j.note,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        color: AppColors.text)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )),
            ],
          ),
        );
      },
    );
  }
}
