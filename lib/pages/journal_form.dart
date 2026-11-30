import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets.dart';

/// Membuka form tambah/ubah jurnal sebagai bottom sheet.
Future<void> showJournalSheet(
  BuildContext context, {
  JournalEntry? entry,
  DateTime? date,
  String? initialMood,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) =>
        JournalForm(entry: entry, date: date, initialMood: initialMood),
  );
}

class JournalForm extends StatefulWidget {
  final JournalEntry? entry;
  final DateTime? date;
  final String? initialMood;
  const JournalForm({super.key, this.entry, this.date, this.initialMood});

  @override
  State<JournalForm> createState() => _JournalFormState();
}

class _JournalFormState extends State<JournalForm> {
  late DateTime _date;
  late String _mood;
  late Set<String> _symptoms;
  late TextEditingController _note;
  bool _showError = false;

  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    _date = dateOnly(e?.date ?? widget.date ?? DateTime.now());
    _mood = e?.mood ?? widget.initialMood ?? 'Tenang';
    _symptoms = {...?e?.symptoms};
    _note = TextEditingController(text: e?.note ?? '');
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _date = dateOnly(picked));
  }

  Future<void> _save() async {
    if (_note.text.trim().isEmpty) {
      setState(() => _showError = true);
      return;
    }
    final s = AppState.instance;
    await s.saveJournal(JournalEntry(
      id: widget.entry?.id ?? s.newId(),
      date: _date,
      mood: _mood,
      symptoms: _symptoms.toList(),
      note: _note.text.trim(),
    ));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                      color: AppColors.softPink,
                      borderRadius: BorderRadius.circular(3))),
            ),
            const SizedBox(height: 14),
            Text(widget.entry == null ? 'Tulis Jurnal Baru' : 'Ubah Jurnal',
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepPink)),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.event, color: AppColors.pink),
              label: Text(DateFormat('EEEE, d MMMM y', 'id_ID').format(_date),
                  style: const TextStyle(color: AppColors.text)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.softPink),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Suasana hati',
                style: TextStyle(
                    fontWeight: FontWeight.w700, color: AppColors.text)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: moodEmoji.entries.map((m) {
                return ChoiceChip(
                  label: Text('${m.value} ${m.key}'),
                  selected: _mood == m.key,
                  selectedColor: AppColors.softPink,
                  onSelected: (_) => setState(() => _mood = m.key),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text('Gejala yang dirasakan',
                style: TextStyle(
                    fontWeight: FontWeight.w700, color: AppColors.text)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: symptomOptions.map((s) {
                return FilterChip(
                  label: Text(s),
                  selected: _symptoms.contains(s),
                  selectedColor: AppColors.softPink,
                  checkmarkColor: AppColors.deepPink,
                  onSelected: (v) => setState(
                      () => v ? _symptoms.add(s) : _symptoms.remove(s)),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _note,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: pinkInput('Ceritakan harimu...',
                  error: _showError ? 'Tulis sesuatu dulu ya 💗' : null),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.favorite),
                label: const Text('Simpan Jurnal'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
