import 'package:flutter/material.dart';

class RecentlyPlayedProvider with ChangeNotifier {
  List<Map<String, dynamic>> _recentlyPlayed = [];

  List<Map<String, dynamic>> get recentlyPlayed => _recentlyPlayed;

  void addToRecentlyPlayed(Map<String, dynamic> book) {
    // Remove if already exists to avoid duplicates
    _recentlyPlayed.removeWhere((item) => item['title'] == book['title']);

    // Add to the beginning of the list
    _recentlyPlayed.insert(0, book);

    // Keep only the last 10 items
    if (_recentlyPlayed.length > 10) {
      _recentlyPlayed = _recentlyPlayed.take(10).toList();
    }

    notifyListeners();
  }

  void clearRecentlyPlayed() {
    _recentlyPlayed.clear();
    notifyListeners();
  }
}
