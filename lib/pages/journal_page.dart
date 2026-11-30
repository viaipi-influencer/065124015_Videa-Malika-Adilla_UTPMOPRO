import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'journal_form.dart';

class JournalPage extends StatelessWidget {
  const JournalPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.pink,
        foregroundColor: Colors.white,
        onPressed: () => showJournalSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Tulis'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: AppState.instance,
          builder: (context, _) {
            final s = AppState.instance;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 90),
              children: [
                PageHeader('Jurnal Harian',
                    '${s.journals.length} catatan tersimpan di perangkatmu'),
                if (s.journals.isEmpty)
                  const PinkCard(
                    padding: EdgeInsets.all(28),
                    child: Column(
                      children: [
                        Text('📔', style: TextStyle(fontSize: 48)),
                        SizedBox(height: 10),
                        Text('Jurnalmu masih kosong',
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.text)),
                        SizedBox(height: 4),
                        Text(
                            'Ceritakan suasana hati dan gejalamu agar pola siklusmu lebih mudah dipahami.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.muted)),
                      ],
                    ),
                  ),
                ...s.journals.map((j) => Dismissible(
                      key: ValueKey(j.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.only(right: 24),
                        alignment: Alignment.centerRight,
                        decoration: BoxDecoration(
                            color: AppColors.softPink,
                            borderRadius: BorderRadius.circular(20)),
                        child: const Icon(Icons.delete,
                            color: AppColors.deepPink),
                      ),
                      onDismissed: (_) {
                        s.deleteJournal(j.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Jurnal dihapus')));
                      },
                      child: PinkCard(
                        onTap: () => showJournalSheet(context, entry: j),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(moodEmoji[j.mood] ?? '🌸',
                                    style: const TextStyle(fontSize: 28)),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                          DateFormat('EEEE, d MMM y', 'id_ID')
                                              .format(j.date),
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.deepPink)),
                                      Text(j.mood,
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.muted)),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.edit_outlined,
                                    size: 18, color: AppColors.muted),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(j.note,
                                style: const TextStyle(
                                    color: AppColors.text, height: 1.4)),
                            if (j.symptoms.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: j.symptoms
                                    .map((x) => Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 3),
                                          decoration: BoxDecoration(
                                              color: AppColors.bg,
                                              borderRadius:
                                                  BorderRadius.circular(12)),
                                          child: Text(x,
                                              style: const TextStyle(
                                                  fontSize: 11.5,
                                                  color: AppColors.deepPink)),
                                        ))
                                    .toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    )),
              ],
            );
          },
        ),
      ),
    );
  }
}
