import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'auth/auth_wrapper.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();

    // Pindah ke AuthWrapper setelah 3 detik untuk cek login status
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AuthWrapper()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Sesuaikan dengan tema utama kita
    const Color primaryGreen = Color(0xFF2ECC71);
    const Color scaffoldBg = Color(0xFF0F120F);

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo Icon dengan Glow tipis
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: primaryGreen.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.mosque,
                size: 100,
                color: primaryGreen,
              ),
            ),
            const SizedBox(height: 24),
            // Judul Aplikasi
            Text(
              "Hijraziee",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.5,
              ),
            ),
            Text(
              "Digital Karim",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                color: primaryGreen,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 50),
            // Loading Indicator
            const CircularProgressIndicator(
              color: primaryGreen,
              strokeWidth: 3,
            ),
          ],
        ),
      ),
    );
  }
}