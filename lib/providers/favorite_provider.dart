import 'package:flutter/material.dart';

class FavoriteProvider extends ChangeNotifier {
  // Daftar ayat Al-Quran favorit
  final List<Map<String, dynamic>> _favoriteAyat = [];
  // Daftar doa favorit
  final List<Map<String, dynamic>> _favoriteDoa = [];

  List<Map<String, dynamic>> get favoriteAyat => List.unmodifiable(_favoriteAyat);
  List<Map<String, dynamic>> get favoriteDoa => List.unmodifiable(_favoriteDoa);

  // === AL-QURAN FAVORITES ===

  bool isFavoriteAyat(int surahNomor, int nomorAyat) {
    return _favoriteAyat.any(
      (item) => item['surahNomor'] == surahNomor && item['nomorAyat'] == nomorAyat,
    );
  }

  void toggleFavoriteAyat({
    required int surahNomor,
    required String surahNama,
    required int nomorAyat,
    required String teksArab,
    required String teksLatin,
    required String teksIndonesia,
  }) {
    final existingIndex = _favoriteAyat.indexWhere(
      (item) => item['surahNomor'] == surahNomor && item['nomorAyat'] == nomorAyat,
    );

    if (existingIndex >= 0) {
      _favoriteAyat.removeAt(existingIndex);
    } else {
      _favoriteAyat.add({
        'surahNomor': surahNomor,
        'surahNama': surahNama,
        'nomorAyat': nomorAyat,
        'teksArab': teksArab,
        'teksLatin': teksLatin,
        'teksIndonesia': teksIndonesia,
        'addedAt': DateTime.now().toIso8601String(),
      });
    }
    notifyListeners();
  }

  void removeFavoriteAyat(int surahNomor, int nomorAyat) {
    _favoriteAyat.removeWhere(
      (item) => item['surahNomor'] == surahNomor && item['nomorAyat'] == nomorAyat,
    );
    notifyListeners();
  }

  // === DOA FAVORITES ===

  bool isFavoriteDoa(String title) {
    return _favoriteDoa.any((item) => item['title'] == title);
  }

  void toggleFavoriteDoa({
    required String title,
    required String arabic,
    required String translation,
  }) {
    final existingIndex = _favoriteDoa.indexWhere(
      (item) => item['title'] == title,
    );

    if (existingIndex >= 0) {
      _favoriteDoa.removeAt(existingIndex);
    } else {
      _favoriteDoa.add({
        'title': title,
        'arabic': arabic,
        'translation': translation,
        'addedAt': DateTime.now().toIso8601String(),
      });
    }
    notifyListeners();
  }

  void removeFavoriteDoa(String title) {
    _favoriteDoa.removeWhere((item) => item['title'] == title);
    notifyListeners();
  }
}
