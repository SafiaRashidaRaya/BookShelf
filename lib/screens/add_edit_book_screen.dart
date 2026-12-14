import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/book.dart';
import '../providers/book_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../utils/dialogs.dart';
import '../widgets/book_cover.dart';
import '../widgets/status_chip.dart';

/// Form yang sama dipakai untuk tambah (book == null) dan edit.
class AddEditBookScreen extends StatefulWidget {
  final Book? book;
  const AddEditBookScreen({super.key, this.book});

  @override
  State<AddEditBookScreen> createState() => _AddEditBookScreenState();
}

class _AddEditBookScreenState extends State<AddEditBookScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _author;
  late final TextEditingController _genre;
  late final TextEditingController _description;
  late final TextEditingController _publisher;
  late final TextEditingController _year;
  late final TextEditingController _pages;
  late final TextEditingController _cover;
  late ReadingStatus _status;
  DateTime? _startedAt;
  DateTime? _finishedAt;
  bool _saving = false;
  List<String> _shelfOptions = [];
  List<String> _tagOptions = [];
  List<String> _selectedShelves = [];
  List<String> _selectedTags = [];

  bool get _isEdit => widget.book != null;

  @override
  void initState() {
    super.initState();
    final b = widget.book;
    _title = TextEditingController(text: b?.title ?? '');
    _author = TextEditingController(text: b?.author ?? '');
    _genre = TextEditingController(text: b?.genre ?? '');
    _description = TextEditingController(text: b?.description ?? '');
    _publisher = TextEditingController(text: b?.publisher ?? '');
    _year = TextEditingController(text: b?.publishYear?.toString() ?? '');
    _pages = TextEditingController(text: b?.totalPages.toString() ?? '');
    _cover = TextEditingController(text: b?.coverUrl ?? '');
    _status = b?.status ?? ReadingStatus.wantToRead;
    _startedAt = b?.readingStartedAt;
    _finishedAt = b?.completedAt;
    _selectedShelves = [...(b?.shelves ?? const <String>[])];
    _selectedTags = [...(b?.tags ?? const <String>[])];
    _loadCustomOptions();
  }

  Future<void> _loadCustomOptions() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _shelfOptions = prefs.getStringList('custom_shelves_v1') ?? [];
      _tagOptions = prefs.getStringList('custom_tags_v1') ?? [];
    });
  }

  @override
  void dispose() {
    for (final c in [
      _title,
      _author,
      _genre,
      _description,
      _publisher,
      _year,
      _pages,
      _cover,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _nullIfEmpty(String s) => s.trim().isEmpty ? null : s.trim();

  String? _required(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final provider = context.read<BookProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final now = DateTime.now();
    final old = widget.book;

    if (_startedAt != null && _finishedAt != null && _finishedAt!.isBefore(_startedAt!)) {
      setState(() => _saving = false);
      showSnack(context, 'Tanggal selesai tidak boleh sebelum tanggal mulai.');
      return;
    }

    final book = Book(
      id: old?.id,
      title: _title.text.trim(),
      author: _author.text.trim(),
      genre: _nullIfEmpty(_genre.text),
      description: _nullIfEmpty(_description.text),
      publisher: _nullIfEmpty(_publisher.text),
      publishYear: int.tryParse(_year.text.trim()),
      totalPages: int.parse(_pages.text.trim()),
      currentPage: old?.currentPage ?? 0,
      status: _isEdit ? old!.status : _status,
      rating: old?.rating,
      personalNotes: old?.personalNotes,
      coverUrl: _nullIfEmpty(_cover.text),
      isFavorite: old?.isFavorite ?? false,
      createdAt: old?.createdAt ?? now,
      updatedAt: now,
      completedAt: _status == ReadingStatus.completed ? (_finishedAt ?? now) : null,
      readingStartedAt: _status == ReadingStatus.wantToRead ? null : (_startedAt ?? now),
      shelves: _selectedShelves,
      tags: _selectedTags,
    );

    try {
      if (_isEdit) {
        await provider.updateBook(book);
      } else {
        await provider.addBook(book);
      }
      navigator.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              _isEdit
                  ? 'Perubahan "${book.title}" berhasil disimpan'
                  : 'Buku "${book.title}" berhasil ditambahkan',
            ),
          ),
        );
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        showSnack(context, 'Gagal menyimpan: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    InputDecoration deco(
      String label, {
      String? hint,
      IconData? icon,
      String? helper,
    }) => AppTheme.fieldDecoration(
      context,
      label: label,
      hint: hint,
      icon: icon,
      helper: helper,
    );
    const gap = SizedBox(height: 14);

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Buku' : 'Tambah Buku')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              Center(
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _cover,
                  builder: (_, v, __) =>
                      ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _title,
                        builder: (_, t, __) => BookCover(
                          url: v.text,
                          title: t.text,
                          width: 110,
                          height: 160,
                        ),
                      ),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _title,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: deco('Judul buku *', icon: Icons.title_rounded),
                validator: (v) => _required(v, 'Judul buku'),
              ),
              gap,
              TextFormField(
                controller: _author,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: deco(
                  'Penulis *',
                  icon: Icons.person_outline_rounded,
                ),
                validator: (v) => _required(v, 'Penulis'),
              ),
              gap,
              TextFormField(
                controller: _genre,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: deco(
                  'Genre / kategori',
                  icon: Icons.category_outlined,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 0,
                children: [
                  for (final g in AppConstants.genreSuggestions)
                    ActionChip(
                      label: Text(g),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => setState(() => _genre.text = g),
                    ),
                ],
              ),
              if (_shelfOptions.isNotEmpty || _tagOptions.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text('Rak kustom', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                if (_shelfOptions.isEmpty) const Text('Belum ada rak. Buat rak dari menu Kebiasaan.'),
                Wrap(spacing: 8, runSpacing: 4, children: [
                  for (final shelf in _shelfOptions)
                    FilterChip(label: Text(shelf), selected: _selectedShelves.contains(shelf),
                      onSelected: (selected) => setState(() {
                        selected ? _selectedShelves.add(shelf) : _selectedShelves.remove(shelf);
                      })),
                ]),
                const SizedBox(height: 12),
                Text('Tag kustom', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                if (_tagOptions.isEmpty) const Text('Belum ada tag. Buat tag dari menu Kebiasaan.'),
                Wrap(spacing: 8, runSpacing: 4, children: [
                  for (final tag in _tagOptions)
                    FilterChip(label: Text('#$tag'), selected: _selectedTags.contains(tag),
                      onSelected: (selected) => setState(() {
                        selected ? _selectedTags.add(tag) : _selectedTags.remove(tag);
                      })),
                ]),
              ],
              gap,
              TextFormField(
                controller: _pages,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: deco(
                  'Jumlah halaman *',
                  icon: Icons.numbers_rounded,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty)
                    return 'Jumlah halaman wajib diisi';
                  final n = int.tryParse(v.trim());
                  if (n == null) return 'Masukkan angka yang valid';
                  if (n <= 0) return 'Jumlah halaman harus lebih dari 0';
                  return null;
                },
              ),
              gap,
              TextFormField(
                controller: _publisher,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: deco(
                  'Penerbit (opsional)',
                  icon: Icons.business_outlined,
                ),
              ),
              gap,
              TextFormField(
                controller: _year,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: deco(
                  'Tahun terbit (opsional)',
                  icon: Icons.calendar_today_outlined,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  final n = int.tryParse(v.trim());
                  final maxYear = DateTime.now().year + 1;
                  if (n == null || n < 1000 || n > maxYear) {
                    return 'Tahun harus antara 1000 - $maxYear';
                  }
                  return null;
                },
              ),
              gap,
              TextFormField(
                controller: _cover,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.next,
                decoration: deco(
                  'URL cover (opsional)',
                  hint: 'https://...',
                  icon: Icons.image_outlined,
                ),
                validator: (v) {
                  final s = v?.trim() ?? '';
                  if (s.isEmpty) return null;
                  final uri = Uri.tryParse(s);
                  final ok =
                      uri != null &&
                      (uri.scheme == 'http' || uri.scheme == 'https') &&
                      uri.host.isNotEmpty;
                  return ok ? null : 'URL harus diawali http:// atau https://';
                },
              ),
              gap,
              TextFormField(
                controller: _description,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                decoration: deco('Deskripsi buku', icon: Icons.notes_rounded),
              ),
              if (!_isEdit) ...[
                const SizedBox(height: 18),
                Text(
                  'Status awal',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final s in ReadingStatus.values)
                      ChoiceChip(
                        avatar: Icon(StatusStyle.icon(s), size: 18),
                        label: Text(s.label),
                        selected: _status == s,
                        onSelected: (_) => setState(() => _status = s),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              Text('Tanggal membaca', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(context: context,
                    initialDate: _startedAt ?? DateTime.now(),
                    firstDate: DateTime(1950), lastDate: DateTime.now());
                  if (picked != null) setState(() => _startedAt = picked);
                },
                icon: const Icon(Icons.calendar_today_rounded),
                label: Text(_startedAt == null ? 'Pilih tanggal mulai' : 'Mulai: ${_startedAt!.day}/${_startedAt!.month}/${_startedAt!.year}'),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(context: context,
                    initialDate: _finishedAt ?? DateTime.now(),
                    firstDate: _startedAt ?? DateTime(1950), lastDate: DateTime.now());
                  if (picked != null) setState(() => _finishedAt = picked);
                },
                icon: const Icon(Icons.event_available_rounded),
                label: Text(_finishedAt == null ? 'Pilih tanggal selesai (opsional)' : 'Selesai: ${_finishedAt!.day}/${_finishedAt!.month}/${_finishedAt!.year}'),
              ),
              if (_finishedAt != null)
                Align(alignment: Alignment.centerRight, child: TextButton(
                  onPressed: () => setState(() => _finishedAt = null),
                  child: const Text('Hapus tanggal selesai'))),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _saving ? null : () => Navigator.pop(context),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _saving ? null : _save,
                      icon: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save_rounded),
                      label: Text(_isEdit ? 'Simpan Perubahan' : 'Simpan'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
