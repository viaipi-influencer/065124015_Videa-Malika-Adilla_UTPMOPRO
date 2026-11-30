import 'package:flutter/material.dart';
import '../services/app_state.dart';
import '../theme.dart';
import '../widgets.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late TextEditingController _name;
  late double _cycle;
  late double _period;

  @override
  void initState() {
    super.initState();
    final s = AppState.instance;
    _name = TextEditingController(text: s.name);
    _cycle = s.cycleLength.toDouble();
    _period = s.periodLength.toDouble();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _reset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus semua data?'),
        content: const Text(
            'Seluruh jurnal, catatan haid, artikel tersimpan, dan pengaturan akan dihapus dari perangkat ini.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok == true) {
      await AppState.instance.resetAll();
      final s = AppState.instance;
      setState(() {
        _name.text = s.name;
        _cycle = s.cycleLength.toDouble();
        _period = s.periodLength.toDouble();
      });
    }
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
              const PageHeader('Profil & Pengaturan', 'Atur siklus dan pengingatmu'),
              PinkCard(
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 38,
                      backgroundColor: AppColors.softPink,
                      child: Text('🌸', style: TextStyle(fontSize: 38)),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      onSubmitted: (v) => s.updateSettings(name: v),
                      decoration: pinkInput('Nama panggilan',
                              prefix: const Icon(Icons.person_outline,
                                  color: AppColors.pink))
                          .copyWith(
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.check_circle,
                              color: AppColors.pink),
                          onPressed: () {
                            s.updateSettings(name: _name.text);
                            FocusScope.of(context).unfocus();
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  _stat('📔', '${s.journals.length}', 'Jurnal'),
                  _stat('🩸', '${s.periods.length}', 'Catatan haid'),
                  _stat('💗', '${s.bookmarks.length}', 'Tersimpan'),
                ],
              ),
              const SizedBox(height: 14),
              const SectionTitle('Pengaturan siklus'),
              PinkCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Panjang siklus: ${_cycle.round()} hari',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.text)),
                    Slider(
                      value: _cycle,
                      min: 21,
                      max: 40,
                      divisions: 19,
                      activeColor: AppColors.pink,
                      label: '${_cycle.round()}',
                      onChanged: (v) => setState(() => _cycle = v),
                      onChangeEnd: (v) =>
                          s.updateSettings(cycleLength: v.round()),
                    ),
                    Text('Lama haid: ${_period.round()} hari',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.text)),
                    Slider(
                      value: _period,
                      min: 2,
                      max: 10,
                      divisions: 8,
                      activeColor: AppColors.pink,
                      label: '${_period.round()}',
                      onChanged: (v) => setState(() => _period = v),
                      onChangeEnd: (v) =>
                          s.updateSettings(periodLength: v.round()),
                    ),
                    const Text(
                        'Jika sudah ada ≥2 catatan haid, aplikasi memakai rata-rata siklusmu sendiri.',
                        style: TextStyle(fontSize: 11.5, color: AppColors.muted)),
                  ],
                ),
              ),
              const SectionTitle('Pengingat'),
              PinkCard(
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppColors.pink,
                      title: const Text('Ingatkan jadwal haid',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: const Text('Ditampilkan di halaman Beranda'),
                      value: s.reminderOn,
                      onChanged: (v) => s.updateSettings(reminderOn: v),
                    ),
                    if (s.reminderOn)
                      Row(
                        children: [
                          const Expanded(child: Text('Ingatkan sebelum')),
                          DropdownButton<int>(
                            value: s.reminderDays,
                            underline: const SizedBox(),
                            items: const [1, 2, 3, 5, 7]
                                .map((d) => DropdownMenuItem(
                                    value: d, child: Text('$d hari')))
                                .toList(),
                            onChanged: (v) =>
                                s.updateSettings(reminderDays: v),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SectionTitle('Data'),
              PinkCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                        'Semua datamu tersimpan lokal di perangkat (SharedPreferences) dan tidak dikirim ke server mana pun.',
                        style: TextStyle(color: AppColors.muted, height: 1.4)),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _reset,
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Hapus semua data'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              const Center(
                child: Text('HaidKu v1.0.0 • Dibuat dengan 💗 menggunakan Flutter',
                    style: TextStyle(fontSize: 11.5, color: AppColors.muted)),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _stat(String emoji, String value, String label) => Expanded(
        child: PinkCard(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 22)),
              Text(value,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.deepPink)),
              Text(label,
                  style: const TextStyle(fontSize: 11, color: AppColors.muted)),
            ],
          ),
        ),
      );
}
