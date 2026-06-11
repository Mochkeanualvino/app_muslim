import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/favorite_provider.dart';
import '../providers/language_provider.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF1FAF74);
    final bool isEng = context.watch<LanguageProvider>().isEnglish;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFF0F120F),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0F120F),
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            isEng ? "My Favorites" : "Favorit Saya",
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          bottom: TabBar(
            indicatorColor: primaryGreen,
            indicatorWeight: 3,
            labelColor: primaryGreen,
            unselectedLabelColor: Colors.white38,
            labelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
            tabs: [
              Tab(text: isEng ? "Quran Verses" : "Ayat Al-Quran", icon: const Icon(Icons.menu_book, size: 20)),
              Tab(text: isEng ? "Daily Prayers" : "Doa Harian", icon: const Icon(Icons.front_hand, size: 20)),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _FavoriteAyatTab(),
            _FavoriteDoaTab(),
          ],
        ),
      ),
    );
  }
}

// === TAB AYAT FAVORIT ===
class _FavoriteAyatTab extends StatelessWidget {
  const _FavoriteAyatTab();

  @override
  Widget build(BuildContext context) {
    final bool isEng = context.watch<LanguageProvider>().isEnglish;

    return Consumer<FavoriteProvider>(
      builder: (context, favProv, _) {
        if (favProv.favoriteAyat.isEmpty) {
          return _buildEmptyState(
            icon: Icons.menu_book_rounded,
            message: isEng ? "No favorite verses yet" : "Belum ada ayat favorit",
            subtitle: isEng ? "Add verses from the Quran page" : "Tambahkan ayat dari halaman Al-Quran",
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: favProv.favoriteAyat.length,
          itemBuilder: (context, index) {
            final ayat = favProv.favoriteAyat[index];
            return _buildAyatCard(context, ayat, favProv, isEng);
          },
        );
      },
    );
  }

  Widget _buildAyatCard(BuildContext context, Map<String, dynamic> ayat, FavoriteProvider favProv, bool isEng) {
    const Color primaryGreen = Color(0xFF1FAF74);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D1A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryGreen.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Surah name + ayat number + delete
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: primaryGreen.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "${ayat['surahNama']} : ${ayat['nomorAyat']}",
                  style: const TextStyle(
                    color: primaryGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () {
                  favProv.removeFavoriteAyat(ayat['surahNomor'], ayat['nomorAyat']);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isEng ? "Removed from favorites" : "Dihapus dari favorit"),
                      backgroundColor: const Color(0xFF0B2D20),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  );
                },
                icon: const Icon(Icons.favorite, color: Color(0xFFFF5C5C), size: 22),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Arabic text
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              ayat['teksArab'] ?? '',
              textAlign: TextAlign.right,
              style: GoogleFonts.amiri(
                fontSize: 26,
                height: 2.0,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Latin
          Text(
            ayat['teksLatin'] ?? '',
            style: GoogleFonts.plusJakartaSans(
              color: primaryGreen,
              fontStyle: FontStyle.italic,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          // Translation
          Text(
            ayat['teksIndonesia'] ?? '',
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white70,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// === TAB DOA FAVORIT ===
class _FavoriteDoaTab extends StatelessWidget {
  const _FavoriteDoaTab();

  @override
  Widget build(BuildContext context) {
    final bool isEng = context.watch<LanguageProvider>().isEnglish;

    return Consumer<FavoriteProvider>(
      builder: (context, favProv, _) {
        if (favProv.favoriteDoa.isEmpty) {
          return _buildEmptyState(
            icon: Icons.front_hand,
            message: isEng ? "No favorite prayers yet" : "Belum ada doa favorit",
            subtitle: isEng ? "Add prayers from the Daily Prayers page" : "Tambahkan doa dari halaman Doa Harian",
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: favProv.favoriteDoa.length,
          itemBuilder: (context, index) {
            final doa = favProv.favoriteDoa[index];
            return _buildDoaCard(context, doa, favProv, isEng);
          },
        );
      },
    );
  }

  Widget _buildDoaCard(BuildContext context, Map<String, dynamic> doa, FavoriteProvider favProv, bool isEng) {
    const Color primaryGreen = Color(0xFF1FAF74);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D1A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryGreen.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  doa['title'] ?? (isEng ? 'Prayer' : 'Doa'),
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  favProv.removeFavoriteDoa(doa['title']);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isEng ? "Removed from favorites" : "Dihapus dari favorit"),
                      backgroundColor: const Color(0xFF0B2D20),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  );
                },
                icon: const Icon(Icons.favorite, color: Color(0xFFFF5C5C), size: 22),
              ),
            ],
          ),
          const Divider(color: Colors.white10),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              doa['arabic'] ?? '',
              textAlign: TextAlign.right,
              style: GoogleFonts.amiri(
                color: primaryGreen,
                fontSize: 22,
                height: 1.8,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(isEng ? "Translation:" : "Artinya:",
              style: const TextStyle(color: Color(0xFF1FAF74), fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 6),
          Text(
            doa['translation'] ?? '',
            style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
          ),
        ],
      ),
    );
  }
}

// === EMPTY STATE WIDGET ===
Widget _buildEmptyState({
  required IconData icon,
  required String message,
  required String subtitle,
}) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Color(0xFF1A1D1A),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white10, size: 60),
        ),
        const SizedBox(height: 20),
        Text(message,
            style: GoogleFonts.plusJakartaSans(
                color: Colors.white38, fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Text(subtitle,
            style: const TextStyle(color: Colors.white24, fontSize: 12)),
      ],
    ),
  );
}
