import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/book.dart';
import '../providers/book_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../services/reading_activity_service.dart';
import '../services/reading_reminder_service.dart';

/// Ruang kebiasaan membaca: streak, rak/tag, rekap tahunan, dan badge.
/// Data kebiasaan disimpan lokal melalui SharedPreferences.
class ReadingHabitsScreen extends StatefulWidget {
  const ReadingHabitsScreen({super.key});

  @override
  State<ReadingHabitsScreen> createState() => _ReadingHabitsScreenState();
}

class _ReadingHabitsScreenState extends State<ReadingHabitsScreen> {
  static const _daysKey = 'reading_days_v1';
  static const _shelvesKey = 'custom_shelves_v1';
  static const _tagsKey = 'custom_tags_v1';
  static const _reminderKey = 'reading_reminder_enabled_v1';
  static const _reminderTimeKey = 'reading_reminder_time_v1';

  List<String> _days = [];
  List<String> _shelves = [];
  List<String> _tags = [];
  bool _reminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);
  bool _loaded = false;
  int _seenActivityRevision = -1;

  String _key(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _days = p.getStringList(_daysKey) ?? [];
      _shelves = p.getStringList(_shelvesKey) ?? [];
      _tags = p.getStringList(_tagsKey) ?? [];
      _reminderEnabled = p.getBool(_reminderKey) ?? false;
      final parts = (p.getString(_reminderTimeKey) ?? '20:00').split(':');
      _reminderTime = TimeOfDay(hour: int.tryParse(parts[0]) ?? 20,
        minute: int.tryParse(parts.length > 1 ? parts[1] : '') ?? 0);
      _loaded = true;
    });
  }

  Future<void> _saveDays() async => (await SharedPreferences.getInstance()).setStringList(_daysKey, _days);

  Future<void> _reloadDays() async {
    final days = await ReadingActivityService.getDays();
    if (mounted) setState(() => _days = days);
  }

  int get _currentStreak {
    final set = _days.toSet();
    var cursor = DateTime.now();
    if (!set.contains(_key(cursor))) cursor = cursor.subtract(const Duration(days: 1));
    var count = 0;
    while (set.contains(_key(cursor))) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  int get _longestStreak {
    final dates = _days.toSet().toList()..sort();
    var best = 0, run = 0;
    DateTime? previous;
    for (final value in dates) {
      final date = DateTime.tryParse(value);
      if (date == null) continue;
      run = previous != null && date.difference(previous).inDays == 1 ? run + 1 : 1;
      if (run > best) best = run;
      previous = date;
    }
    return best;
  }

  Future<void> _checkIn() async {
    final today = _key(DateTime.now());
    if (_days.contains(today)) return;
    await ReadingActivityService.recordToday();
    await _reloadDays();
  }

  Future<void> _addCustom(List<String> values, String title, String key) async {
    final c = TextEditingController();
    final value = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: Text('Tambah $title'),
      content: TextField(controller: c, autofocus: true, textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(hintText: 'Nama $title', border: const OutlineInputBorder())),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
        FilledButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('Tambah'))],
    ));
    c.dispose();
    if (value == null || value.isEmpty || values.contains(value)) return;
    final updated = [...values, value]..sort();
    setState(() {
      if (key == _shelvesKey) _shelves = updated; else _tags = updated;
    });
    final p = await SharedPreferences.getInstance();
    await p.setStringList(key, updated);
  }

  Future<void> _chooseReminderTime() async {
    final picked = await showTimePicker(context: context, initialTime: _reminderTime);
    if (picked == null) return;
    setState(() => _reminderTime = picked);
    final p = await SharedPreferences.getInstance();
    await p.setString(_reminderTimeKey, '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}');
    if (_reminderEnabled) {
      final ok = await ReadingReminderService.instance.scheduleDaily(hour: picked.hour, minute: picked.minute);
      if (!ok && mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Izin notifikasi belum diberikan.')));
    }
  }

  Future<void> _toggleReminder(bool value) async {
    setState(() => _reminderEnabled = value);
    final p = await SharedPreferences.getInstance();
    await p.setBool(_reminderKey, value);
    if (value) {
      final ok = await ReadingReminderService.instance.scheduleDaily(hour: _reminderTime.hour, minute: _reminderTime.minute);
      if (!ok && mounted) { setState(() => _reminderEnabled = false); await p.setBool(_reminderKey, false); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Izin notifikasi ditolak. Aktifkan izin notifikasi untuk BookShelf di pengaturan perangkat.'))); }
    } else {
      await ReadingReminderService.instance.cancel();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookProvider>();
    final books = provider.allBooks;
    if (_seenActivityRevision != provider.activityRevision) {
      _seenActivityRevision = provider.activityRevision;
      WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) _reloadDays(); });
    }
    final year = DateTime.now().year;
    final completed = books.where((b) => b.status == ReadingStatus.completed && (b.completedAt?.year ?? b.updatedAt.year) == year).toList();
    final activeDays = _days.where((d) => d.startsWith('$year-')).length;
    final text = Theme.of(context).textTheme;
    if (!_loaded) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    Widget section(String title, Widget child, {IconData? icon}) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [if (icon != null) Icon(icon, color: AppTheme.violet), if (icon != null) const SizedBox(width: 8),
          Text(title, style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800))]),
        const SizedBox(height: 14), child,
      ])),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Kebiasaan Membaca')),
      body: ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 24), children: [
        Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(24)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('READING STREAK', style: TextStyle(color: Colors.white70, letterSpacing: 1.4, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              const Icon(Icons.local_fire_department_rounded, color: Color(0xFFFFD166), size: 42),
              const SizedBox(width: 8), Text('$_currentStreak', style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.w900)),
              const Padding(padding: EdgeInsets.only(bottom: 9, left: 7), child: Text('hari berturut-turut', style: TextStyle(color: Colors.white))),
            ]),
            Text('Rekor terpanjang: $_longestStreak hari', style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppTheme.violet),
              onPressed: _days.contains(_key(DateTime.now())) ? null : _checkIn,
              icon: Icon(_days.contains(_key(DateTime.now())) ? Icons.check_circle : Icons.menu_book_rounded),
              label: Text(_days.contains(_key(DateTime.now())) ? 'Sudah check-in hari ini' : 'Catat membaca hari ini'),
            )),
          ]),
        ),
        const SizedBox(height: 14),
        section('Pengingat harian', Row(children: [
          const Expanded(child: Text('Ingatkan aku untuk meluangkan waktu membaca')),
          Switch(value: _reminderEnabled, onChanged: _toggleReminder),
        ])),
        if (_reminderEnabled) section('Waktu pengingat', ListTile(contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.alarm_rounded), title: Text(_reminderTime.format(context)),
          subtitle: const Text('Notifikasi harian akan muncul pada waktu ini'),
          trailing: const Icon(Icons.edit_outlined), onTap: _chooseReminderTime)),
        section('Rak kustom', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(spacing: 8, runSpacing: 8, children: [for (final s in _shelves) ActionChip(avatar: const Icon(Icons.auto_awesome_mosaic_rounded, size: 17), label: Text('$s · ${books.where((b) => b.shelves.contains(s)).length}'), onPressed: () => _showGroupedBooks(s, books, true))]),
          Align(alignment: Alignment.centerRight, child: TextButton.icon(onPressed: () => _addCustom(_shelves, 'rak', _shelvesKey), icon: const Icon(Icons.add), label: const Text('Tambah rak'))),
        ])),
        section('Tag kustom', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(spacing: 8, runSpacing: 8, children: [for (final t in _tags) InputChip(label: Text('#$t · ${books.where((b) => b.tags.contains(t)).length}'), onPressed: () => _showGroupedBooks(t, books, false), onDeleted: () async {
            final updated = [..._tags]..remove(t); setState(() => _tags = updated);
            (await SharedPreferences.getInstance()).setStringList(_tagsKey, updated);
          })]),
          Align(alignment: Alignment.centerRight, child: TextButton.icon(onPressed: () => _addCustom(_tags, 'tag', _tagsKey), icon: const Icon(Icons.add), label: const Text('Tambah tag'))),
        ])),
        section('Reading Wrapped $year', Column(children: [
          Row(children: [Expanded(child: _metric('${completed.length}', 'Buku selesai', Icons.auto_stories)),
            Expanded(child: _metric('$activeDays', 'Hari membaca', Icons.calendar_month))]),
          const Divider(height: 24),
          _metric(books.where((b) => b.status == ReadingStatus.completed).length.toString(), 'Total buku selesai sepanjang waktu', Icons.emoji_events),
          const SizedBox(height: 10),
          if (completed.isNotEmpty) ...[
            const Align(alignment: Alignment.centerLeft, child: Text('Buku yang selesai tahun ini', style: TextStyle(fontWeight: FontWeight.w700))),
            const SizedBox(height: 6),
            for (final b in completed.take(5)) ListTile(dense: true, contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.bookmark_added_rounded, color: AppTheme.violet), title: Text(b.title), subtitle: Text(b.author)),
          ] else const Text('Belum ada buku yang selesai tahun ini. Ayo mulai membaca!'),
        ]), icon: Icons.auto_awesome_rounded),
        section('Pencapaian & badge', Wrap(spacing: 10, runSpacing: 10, children: [
          _badge('Langkah Pertama', 'Check-in 1 hari', _days.isNotEmpty, Icons.flag_rounded),
          _badge('Konsisten', 'Streak 7 hari', _longestStreak >= 7, Icons.local_fire_department_rounded),
          _badge('Si Kutu Buku', 'Selesai 10 buku', books.where((b) => b.status == ReadingStatus.completed).length >= 10, Icons.menu_book_rounded),
          _badge('Penjelajah', 'Punya 5 genre', provider.genres.length >= 5, Icons.explore_rounded),
        ])),
        const Padding(padding: EdgeInsets.only(top: 2), child: Text('Aktivitas otomatis tercatat saat progres halaman bertambah atau status buku diubah menjadi sedang dibaca/selesai. Check-in manual tetap tersedia.', style: TextStyle(fontSize: 11, color: Colors.grey))),
      ]),
    );
  }

  void _showGroupedBooks(String name, List<Book> books, bool shelf) {
    final matches = books.where((b) => (shelf ? b.shelves : b.tags).contains(name)).toList();
    showModalBottomSheet<void>(context: context, showDragHandle: true, builder: (ctx) => SafeArea(
      child: Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(shelf ? 'Rak: $name' : 'Tag: #$name', style: Theme.of(ctx).textTheme.titleLarge),
        const SizedBox(height: 12),
        if (matches.isEmpty) const Text('Belum ada buku di kelompok ini.'),
        for (final book in matches) ListTile(leading: const Icon(Icons.menu_book_rounded), title: Text(book.title), subtitle: Text(book.author)),
      ])),
    ));
  }

  Widget _metric(String value, String label, IconData icon) => Column(children: [
    Icon(icon, color: AppTheme.violet, size: 25), const SizedBox(height: 5),
    Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
    Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
  ]);

  Widget _badge(String title, String description, bool earned, IconData icon) => Container(
    width: 145, padding: const EdgeInsets.all(12), decoration: BoxDecoration(
      color: earned ? AppTheme.violet.withAlpha(13) : Colors.grey.withAlpha(15),
      borderRadius: BorderRadius.circular(16), border: Border.all(color: earned ? AppTheme.violet.withAlpha(80) : Colors.grey.withAlpha(50))),
    child: Column(children: [Icon(icon, size: 28, color: earned ? AppTheme.violet : Colors.grey),
      const SizedBox(height: 6), Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800)),
      Text(description, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11)),
      Text(earned ? 'Terbuka' : 'Terkunci', style: TextStyle(fontSize: 10, color: earned ? AppTheme.violet : Colors.grey, fontWeight: FontWeight.w700)),
    ]),
  );
}

