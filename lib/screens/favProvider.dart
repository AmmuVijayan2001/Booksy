import 'package:flutter/material.dart';

class FavProvider extends ChangeNotifier {
  List<String> fav1 = [];
  List<String> fav2 = [];
  List<String> fav3 = [];
  List<Map<String, dynamic>> _likedBooks = [];

  List<String> get image => fav1;
  List<String> get title => fav2;
  List<String> get author => fav3;
  List<Map<String, dynamic>> get likedBooks => _likedBooks;

  void toggleFav(String image, String title, String author) {
    final isExist = fav2.contains(title);
    if (isExist) {
      fav1.remove(image);
      fav2.remove(title);
      fav3.remove(author);
    } else {
      fav1.add(image);
      fav2.add(title);
      fav3.add(author);
    }
    notifyListeners();
  }

  // New method to toggle book like status
  void toggleBookLike(Map<String, dynamic> book) {
    final bookTitle = book['title'] ?? '';
    final existingIndex = _likedBooks
        .indexWhere((likedBook) => (likedBook['title'] ?? '') == bookTitle);

    if (existingIndex != -1) {
      // Remove from liked list
      _likedBooks.removeAt(existingIndex);
    } else {
      // Add to liked list
      _likedBooks.add(book);
    }
    notifyListeners();
  }

  // Check if a book is liked
  bool isBookLiked(Map<String, dynamic> book) {
    final bookTitle = book['title'] ?? '';
    return _likedBooks
        .any((likedBook) => (likedBook['title'] ?? '') == bookTitle);
  }

  // Clear all liked books
  void clearLikedBooks() {
    _likedBooks.clear();
    notifyListeners();
  }
}
