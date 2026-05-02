import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sgcp/feature/user/Search/infrastructure/services/search_service.dart';

class SearchControllerApp extends ChangeNotifier {
  final SearchServiceApp service;

  SearchControllerApp(this.service);

  List<String> suggestions = [];
  List<String> history = [];

  bool isLoading = false;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    history = prefs.getStringList("history") ?? [];
    notifyListeners();
  }

  Future<void> search(String query) async {
    if (query.isEmpty) return;

    isLoading = true;
    notifyListeners();

    suggestions = await service.fetchSuggestions(query);

    isLoading = false;
    notifyListeners();
  }

  Future<void> addToHistory(String value) async {
    history.remove(value);
    history.insert(0, value);

    final prefs = await SharedPreferences.getInstance();
    prefs.setStringList("history", history);

    notifyListeners();
  }

  void clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.remove("history");

    history.clear();
    notifyListeners();
  }
}