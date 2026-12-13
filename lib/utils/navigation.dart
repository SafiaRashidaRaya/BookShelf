import 'package:flutter/material.dart';

import '../models/book.dart';
import '../screens/add_edit_book_screen.dart';
import '../screens/book_detail_screen.dart';

/// Navigasi terpusat memakai Navigator.push.
Future<void> openBookDetail(BuildContext context, int bookId) {
  return Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => BookDetailScreen(bookId: bookId)));
}

Future<void> openBookForm(BuildContext context, {Book? book}) {
  return Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => AddEditBookScreen(book: book)));
}
