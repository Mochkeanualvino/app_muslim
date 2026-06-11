import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  String _userName = "";
  String _userEmail = "";

  // Database lokal (akan di-load dari SharedPreferences)
  Map<String, String> _userDatabase = {
    "keanualvino@email.com": "password123",
  };

  Map<String, String> _nameDatabase = {
    "keanualvino@email.com": "Keanu Alvino",
  };

  bool get isLoggedIn => _isLoggedIn;
  String get userName => _userName;
  String get userEmail => _userEmail;

  /// Inisialisasi: Load data dari SharedPreferences
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    // Load database user yang sudah terdaftar
    final userDbJson = prefs.getString('user_database');
    if (userDbJson != null) {
      _userDatabase = Map<String, String>.from(jsonDecode(userDbJson));
    }

    final nameDbJson = prefs.getString('name_database');
    if (nameDbJson != null) {
      _nameDatabase = Map<String, String>.from(jsonDecode(nameDbJson));
    }

    // Cek apakah sebelumnya sudah login (auto-login)
    _isLoggedIn = prefs.getBool('is_logged_in') ?? false;
    if (_isLoggedIn) {
      _userEmail = prefs.getString('logged_in_email') ?? "";
      _userName = prefs.getString('logged_in_name') ?? "";
    }

    notifyListeners();
  }

  /// FUNGSI LOGIN: Cek database lalu simpan status
  bool login(String email, String password) {
    if (_userDatabase.containsKey(email) && _userDatabase[email] == password) {
      _isLoggedIn = true;
      _userEmail = email;
      _userName = _nameDatabase[email] ?? "User";
      _saveLoginState();
      notifyListeners();
      return true;
    }
    return false;
  }

  /// FUNGSI REGISTER: Tambah user baru dan simpan ke storage
  Future<void> register(String name, String email, String password) async {
    _userDatabase[email] = password;
    _nameDatabase[email] = name;
    await _saveDatabases();
  }

  /// FUNGSI LOGOUT: Hapus status login (tapi data registrasi tetap tersimpan)
  Future<void> logout() async {
    _isLoggedIn = false;
    _userName = "";
    _userEmail = "";

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', false);
    await prefs.remove('logged_in_email');
    await prefs.remove('logged_in_name');

    notifyListeners();
  }

  /// Simpan status login ke SharedPreferences
  Future<void> _saveLoginState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', _isLoggedIn);
    await prefs.setString('logged_in_email', _userEmail);
    await prefs.setString('logged_in_name', _userName);
  }

  /// Simpan database user ke SharedPreferences
  Future<void> _saveDatabases() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_database', jsonEncode(_userDatabase));
    await prefs.setString('name_database', jsonEncode(_nameDatabase));
  }
}