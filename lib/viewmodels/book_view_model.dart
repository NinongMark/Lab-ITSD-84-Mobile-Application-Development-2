import 'package:flutter/material.dart';
import '../models/book_model.dart';

class BookViewModel extends ChangeNotifier {
  final List<BookModel> _books = [];

  List<BookModel> get books => _books;

  void addBook(BookModel book) {
    _books.add(book);
    notifyListeners();
  }

  void updateBook(int index, BookModel updatedBook) {
    if (index >= 0 && index < _books.length) {
      _books[index] = updatedBook;
      notifyListeners();
    }
  }

  void deleteBook(int index) {
    if (index >= 0 && index < _books.length) {
      _books.removeAt(index);
      notifyListeners();
    }
  }
}
