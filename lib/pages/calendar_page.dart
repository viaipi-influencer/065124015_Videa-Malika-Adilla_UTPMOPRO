import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'journal_form.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _focused = DateTime.now();
  DateTime _selected = dateOnly(DateTime.now());

  Widget _cell(DateTime day, {bool selected = false, bool today = false}) {
    final type = AppState.instance.dayType(day);
    Color? bg;
    Color fg = AppColors.text;
    Border? border;
    switch (type) {
      case DayType.period:
        bg = AppColors.pink;
        fg = Colors.white;
        break;
      case DayType.predictedPeriod:
        bg = AppColors.softPink;
        border = Border.all(color: AppColors.pink);
        break;
      case DayType.ovulation:
        bg = AppColors.lilac;
        break;
      case DayType.fertile:
        bg = AppColors.lilac.withOpacity(0.35);
        break;
      case DayType.none:
        break;
    }
    if (selected) {
      border = Border.all(color: AppColors.deepPink, width: 2.5);
    } else if (today && border == null) {
      border = Border.all(color: AppColors.pink.withOpacity(0.7));
    }
    return Center(
      child: Container(
        width: 38,
        height: 38,
        alignment: Alignment.center,
        decoration:
            BoxDecoration(color: bg, shape: BoxShape.circle, border: border),
        child: Text('${day.day}',
            style: TextStyle(
                color: fg,
                fontWeight:
                    (today || selected) ? FontWeight.w800 : FontWeight.w500)),
      ),
    );
  }

  String _label(DayType t) {
    switch (t) {
      case DayType.period:
        return 'Hari haid';
      case DayType.predictedPeriod:
        return 'Perkiraan haid';
      case DayType.ovulation:
        return 'Perkiraan ovulasi';
      case DayType.fertile:
        return 'Perkiraan masa subur';
      case DayType.none:
        return 'Tidak ada penanda';
    }
  }

  Widget _legend(Color c, String t, {bool outline = false}) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: c,
              shape: BoxShape.circle,
              border: outline ? Border.all(color: AppColors.pink) : null,
            ),
          ),
          const SizedBox(width: 6),
          Text(t, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final s = AppState.instance;
        final type = s.dayType(_selected);
        final log = s.periodLogFor(_selected);
        final journals = s.journalsOn(_selected);

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              const PageHeader('Kalender Siklus',
                  'Pantau haid, ovulasi, dan masa subur'),
              PinkCard(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
                child: Column(
                  children: [
                    TableCalendar(
                      locale: 'id_ID',
                      firstDay: DateTime(2020),
                      lastDay: DateTime(2035),
                      focusedDay: _focused,
                      rowHeight: 46,
                      startingDayOfWeek: StartingDayOfWeek.monday,
                      availableCalendarFormats: const {
                        CalendarFormat.month: 'Bulan'
                      },
                      headerStyle: const HeaderStyle(
                          titleCentered: true, formatButtonVisible: false),
                      selectedDayPredicate: (d) => isSameDay(d, _selected),
                      onDaySelected: (sel, foc) => setState(() {
                        _selected = dateOnly(sel);
                        _focused = foc;
                      }),
                      onPageChanged: (f) => _focused = f,
                      calendarBuilders: CalendarBuilders(
                        defaultBuilder: (c, day, f) => _cell(day),
                        todayBuilder: (c, day, f) => _cell(day, today: true),
                        selectedBuilder: (c, day, f) => _cell(day,
                            selected: true,
                            today: isSameDay(day, DateTime.now())),
                        outsideBuilder: (c, day, f) =>
                            Opacity(opacity: 0.35, child: _cell(day)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 14,
                      runSpacing: 6,
                      children: [
                        _legend(AppColors.pink, 'Haid'),
                        _legend(AppColors.softPink, 'Perkiraan haid',
                            outline: true),
                        _legend(AppColors.lilac, 'Ovulasi'),
                        _legend(AppColors.lilac.withOpacity(0.35), 'Masa subur'),
                      ],
                    ),
                  ],
                ),
              ),

              // ---- Detail tanggal terpilih ----
              PinkCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        DateFormat('EEEE, d MMMM y', 'id_ID').format(_selected),
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.deepPink)),
                    const SizedBox(height: 4),
                    Text(_label(type),
                        style: const TextStyle(color: AppColors.muted)),
                    if (journals.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      ...journals.map((j) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text('${moodEmoji[j.mood] ?? '🌸'} ${j.note}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: AppColors.text)),
                          )),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (log == null)
                          FilledButton.icon(
                            onPressed: () => s.startPeriod(_selected),
                            icon: const Icon(Icons.water_drop_outlined),
                            label: const Text('Mulai haid'),
                          )
                        else ...[
                          OutlinedButton.icon(
                            onPressed: () => s.endPeriod(_selected),
                            icon: const Icon(Icons.check),
                            label: const Text('Haid selesai'),
                          ),
                          TextButton.icon(
                            onPressed: () => s.deletePeriod(log.id),
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Hapus catatan'),
                          ),
                        ],
                        OutlinedButton.icon(
                          onPressed: () =>
                              showJournalSheet(context, date: _selected),
                          icon: const Icon(Icons.edit_note),
                          label: const Text('Tulis jurnal'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ---- Riwayat haid ----
              const SectionTitle('Riwayat haid'),
              if (s.periods.isEmpty)
                const PinkCard(
                    child: Text(
                        'Belum ada catatan. Pilih tanggal lalu tekan "Mulai haid".',
                        style: TextStyle(color: AppColors.muted)))
              else
                ...s.periods.take(5).map((p) {
                  final end =
                      p.end ?? p.start.add(Duration(days: s.periodLength - 1));
                  final len = daysBetween(p.start, end) + 1;
                  return PinkCard(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        const Icon(Icons.water_drop, color: AppColors.pink),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                              '${DateFormat('d MMM', 'id_ID').format(p.start)} – ${DateFormat('d MMM y', 'id_ID').format(end)}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.text)),
                        ),
                        Text('$len hari',
                            style: const TextStyle(color: AppColors.muted)),
                      ],
                    ),
                  );
                }),
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Prediksi hanya perkiraan berdasarkan data yang kamu catat, bukan diagnosis medis.',
                  style: TextStyle(fontSize: 11.5, color: AppColors.muted),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
