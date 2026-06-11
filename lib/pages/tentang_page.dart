import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TentangPage extends StatelessWidget {
  const TentangPage({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF2ECC71);
    const Color scaffoldBg = Color(0xFF0F120F);
    const Color cardBg = Color(0xFF1A1D1A);

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(
          "Tentang Aplikasi",
          style: GoogleFonts.plusJakartaSans(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
        child: Column(
          children: [
            // --- LOGO AREA ---
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: primaryGreen.withOpacity(0.1),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: primaryGreen.withOpacity(0.05),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.mosque,
                      size: 80,
                      color: primaryGreen,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Hijraziee",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    "Digital Karim • Versi 1.0.0",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: primaryGreen,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // --- DESKRIPSI ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Text(
                "Hijraziee adalah aplikasi panduan Muslim modern yang dirancang untuk membantu aktivitas ibadah harian Anda dengan antarmuka yang elegan dan premium.",
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white70,
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
            ),

            const SizedBox(height: 30),

            // --- FITUR UTAMA ---
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "FITUR UNGGULAN",
                style: GoogleFonts.plusJakartaSans(
                  color: primaryGreen,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 15),
            _buildFeatureItem(Icons.menu_book_rounded, "Al-Quran Digital", "Dilengkapi dengan terjemahan dan tajwid.", cardBg, primaryGreen),
            _buildFeatureItem(Icons.access_time_filled, "Jadwal Sholat", "Waktu sholat akurat sesuai lokasi Anda.", cardBg, primaryGreen),
            _buildFeatureItem(Icons.favorite_rounded, "Kumpulan Doa", "Doa harian lengkap untuk segala situasi.", cardBg, primaryGreen),
            _buildFeatureItem(Icons.explore_rounded, "Arah Kiblat", "Kompas presisi untuk menentukan arah kiblat.", cardBg, primaryGreen),
            _buildFeatureItem(Icons.fingerprint_rounded, "Tasbih Digital", "Penghitung dzikir dengan fitur getar.", cardBg, primaryGreen),
            _buildFeatureItem(Icons.auto_awesome_mosaic, "Asmaul Husna", "99 Nama Allah dengan makna mendalam.", cardBg, primaryGreen),

            const SizedBox(height: 40),

            // --- DEVELOPER INFO ---
            const Divider(color: Colors.white10),
            const SizedBox(height: 20),
            Text(
              "Dibuat dengan ❤️ untuk Umat",
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white24,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "© 2026 Hijraziee Team",
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white24,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String title, String subtitle, Color cardBg, Color primaryGreen) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: primaryGreen, size: 24),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white38,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
