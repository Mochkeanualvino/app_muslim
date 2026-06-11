import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  String _currentLanguage = "Indonesia";

  String get currentLanguage => _currentLanguage;
  bool get isEnglish => _currentLanguage == "English";

  /// Load bahasa dari storage saat app mulai
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLanguage = prefs.getString('app_language') ?? "Indonesia";
    notifyListeners();
  }

  /// Ganti bahasa dan simpan ke storage
  Future<void> setLanguage(String language) async {
    _currentLanguage = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', language);
    notifyListeners();
  }
}
