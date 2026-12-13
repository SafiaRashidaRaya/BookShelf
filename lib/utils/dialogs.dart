import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../providers/book_provider.dart';
import '../widgets/status_chip.dart';

void showSnack(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Dialog konfirmasi hapus. Mengembalikan true jika buku benar-benar dihapus.
Future<bool> confirmDeleteBook(BuildContext context, Book book) async {
  final provider = context.read<BookProvider>();
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.delete_outline_rounded, size: 32),
      title: const Text('Hapus buku?'),
      content: Text(
        '"${book.title}" akan dihapus permanen dari koleksi beserta '
        'progres, rating, dan catatannya.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(ctx).colorScheme.error,
            foregroundColor: Theme.of(ctx).colorScheme.onError,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  if (confirmed != true || book.id == null) return false;
  await provider.deleteBook(book.id!);
  if (context.mounted) showSnack(context, 'Buku "${book.title}" dihapus');
  return true;
}

/// Bottom sheet untuk memilih status membaca.
Future<void> showStatusSheet(BuildContext context, Book book) async {
  final provider = context.read<BookProvider>();
  final chosen = await showModalBottomSheet<ReadingStatus>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Ubah status membaca',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
            ),
          ),
          for (final s in ReadingStatus.values)
            ListTile(
              leading: Icon(StatusStyle.icon(s), color: StatusStyle.color(s)),
              title: Text(s.label),
              trailing: s == book.status ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(ctx, s),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (chosen == null || chosen == book.status || book.id == null) return;
  await provider.changeStatus(book.id!, chosen);
  if (context.mounted) showSnack(context, 'Status diubah: ${chosen.label}');
}

/// Dialog untuk memperbarui halaman terakhir yang dibaca.
Future<void> showProgressDialog(BuildContext context, Book book) async {
  final provider = context.read<BookProvider>();
  final page = await showDialog<int>(
    context: context,
    builder: (_) => _ProgressDialog(book: book),
  );
  if (page == null || book.id == null) return;
  await provider.updateProgress(book.id!, page);
  if (!context.mounted) return;
  showSnack(
    context,
    page >= book.totalPages
        ? 'Selamat! Buku ditandai Selesai'
        : 'Progres diperbarui: halaman $page',
  );
}

class _ProgressDialog extends StatefulWidget {
  final Book book;
  const _ProgressDialog({required this.book});

  @override
  State<_ProgressDialog> createState() => _ProgressDialogState();
}

class _ProgressDialogState extends State<_ProgressDialog> {
  late final TextEditingController _controller;
  late double _value;
  String? _error;

  int get _total => widget.book.totalPages;

  @override
  void initState() {
    super.initState();
    final current = widget.book.status == ReadingStatus.completed
        ? _total
        : widget.book.currentPage;
    _value = current.clamp(0, _total).toDouble();
    _controller = TextEditingController(text: current.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onText(String text) {
    final n = int.tryParse(text.trim());
    setState(() {
      if (n == null || n < 0 || n > _total) {
        _error = 'Masukkan angka 0 - $_total';
      } else {
        _error = null;
        _value = n.toDouble();
      }
    });
  }

  void _submit() {
    final n = int.tryParse(_controller.text.trim());
    if (n == null || n < 0 || n > _total) {
      setState(() => _error = 'Masukkan angka 0 - $_total');
      return;
    }
    Navigator.pop(context, n);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Update progres membaca'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.book.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Slider(
              value: _value,
              min: 0,
              max: _total.toDouble(),
              divisions: _total <= 500 ? _total : null,
              onChanged: (v) => setState(() {
                _value = v;
                _error = null;
                _controller.text = v.round().toString();
              }),
            ),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              onChanged: _onText,
              decoration: InputDecoration(
                labelText: 'Halaman terakhir dibaca',
                suffixText: 'dari $_total',
                errorText: _error,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Progres: ${(_value / _total * 100).round()}%'
              '${_value >= _total ? '  -  akan ditandai Selesai' : ''}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Simpan')),
      ],
    );
  }
}

/// Dialog edit catatan pribadi.
Future<void> showNotesDialog(BuildContext context, Book book) async {
  final provider = context.read<BookProvider>();
  final controller = TextEditingController(text: book.personalNotes ?? '');
  final result = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Catatan pribadi'),
      content: TextField(
        controller: controller,
        autofocus: true,
        minLines: 4,
        maxLines: 8,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          hintText: 'Tulis kesan, kutipan, atau pelajaran dari buku ini...',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, controller.text),
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
  controller.dispose();
  if (result == null || book.id == null) return;
  await provider.saveNotes(book.id!, result);
  if (context.mounted) showSnack(context, 'Catatan disimpan');
}
