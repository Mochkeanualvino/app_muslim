import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'providers/theme_provider.dart'; 

import 'pages/splash_page.dart';
import 'providers/auth_provider.dart';
import 'providers/favorite_provider.dart';
import 'providers/language_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Tambahkan try-catch di sini. Kalau id_ID gagal, aplikasi tidak akan crash/mati.
  try {
    await initializeDateFormatting('id_ID', null);
  } catch (e) {
    debugPrint("Locale error: $e");
  }

  // Inisialisasi provider yang butuh async (load dari SharedPreferences)
  final authProvider = AuthProvider();
  await authProvider.init();

  final languageProvider = LanguageProvider();
  await languageProvider.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
        ChangeNotifierProvider.value(value: languageProvider),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hijraziee',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F120F),
        // Tambahkan pengaman pada font agar jika koneksi lambat tidak null
        textTheme: GoogleFonts.plusJakartaSansTextTheme(
          ThemeData.dark().textTheme,
        ),
      ),
      // Tampilkan SplashPage pertama kali agar lebih premium
      home: const SplashPage(),
    );
  }
}