import 'package:flutter/material.dart';

import '../utils/constants.dart';

/// Cover buku dari URL. Jika kosong/gagal dimuat, tampil placeholder.
class BookCover extends StatelessWidget {
  final String? url;
  final String title;
  final double width;
  final double height;

  const BookCover({
    super.key,
    required this.url,
    required this.title,
    this.width = 64,
    this.height = 92,
  });

  @override
  Widget build(BuildContext context) {
    final u = url?.trim() ?? '';
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: width,
        height: height,
        child: u.isEmpty
            ? _placeholder(context)
            : Image.network(
                u,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _placeholder(context),
                loadingBuilder: (context, child, progress) => progress == null
                    ? child
                    : _placeholder(context, loading: true),
              ),
      ),
    );
  }

  Widget _placeholder(BuildContext context, {bool loading = false}) {
    final scheme = Theme.of(context).colorScheme;
    final initial = title.trim().isEmpty ? '?' : title.trim()[0].toUpperCase();
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [alpha(scheme.primary, 0.85), alpha(scheme.tertiary, 0.75)],
        ),
      ),
      alignment: Alignment.center,
      child: loading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.menu_book_rounded,
                  color: Colors.white70,
                  size: 22,
                ),
                const SizedBox(height: 4),
                Text(
                  initial,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: width * 0.3,
                  ),
                ),
              ],
            ),
    );
  }
}
