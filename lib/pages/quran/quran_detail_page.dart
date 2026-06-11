import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../providers/theme_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/quran_service.dart';
import '../../providers/favorite_provider.dart';
import '../favorites_page.dart';

class QuranDetailPage extends StatefulWidget {
  final dynamic surah;
  const QuranDetailPage({super.key, required this.surah});

  @override
  State<QuranDetailPage> createState() => _QuranDetailPageState();
}

class _QuranDetailPageState extends State<QuranDetailPage> {
  late Future<Map<String, dynamic>> detailSurat;

  @override
  void initState() {
    super.initState();
    detailSurat = QuranService.getDetailSurat(widget.surah['nomor']);
  }

  void _shareAyat(dynamic ayat) {
    final String surahName = widget.surah['namaLatin'] ?? '';
    final String text = 
        "📖 $surahName : ${ayat['nomorAyat']}\n\n"
        "${ayat['teksArab'] ?? ''}\n\n"
        "${ayat['teksLatin'] ?? ''}\n\n"
        "Artinya: ${ayat['teksIndonesia'] ?? ''}\n\n"
        "— Hijraziee App";

    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Color(0xFF1FAF74), size: 20),
            SizedBox(width: 10),
            Text("Ayat berhasil disalin ke clipboard"),
          ],
        ),
        backgroundColor: const Color(0xFF1A1D1A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _toggleFavorite(dynamic ayat) {
    final favProv = context.read<FavoriteProvider>();
    favProv.toggleFavoriteAyat(
      surahNomor: widget.surah['nomor'],
      surahNama: widget.surah['namaLatin'] ?? '',
      nomorAyat: ayat['nomorAyat'],
      teksArab: ayat['teksArab'] ?? '',
      teksLatin: ayat['teksLatin'] ?? '',
      teksIndonesia: ayat['teksIndonesia'] ?? '',
    );

    final isFav = favProv.isFavoriteAyat(widget.surah['nomor'], ayat['nomorAyat']);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? const Color(0xFFFF5C5C) : Colors.white54,
              size: 20,
            ),
            const SizedBox(width: 10),
            Text(isFav ? "Ditambahkan ke favorit" : "Dihapus dari favorit"),
          ],
        ),
        backgroundColor: const Color(0xFF1A1D1A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF2ECC71);

    return Scaffold(
      backgroundColor: const Color(0xFF0F120F),
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: const Color(0xFF0F120F),
        foregroundColor: primaryGreen,
        elevation: 0,
        title: Text(
          widget.surah['namaLatin'] ?? 'Detail Surah',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border, color: Color(0xFFFF5C5C)),
            tooltip: "Lihat Favorit",
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FavoritesPage()),
            ),
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: detailSurat,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: primaryGreen));
          }
          if (snapshot.hasError) {
            return const Center(
              child: Text("Gagal memuat ayat. Cek koneksi.",
                  style: TextStyle(color: Colors.white)),
            );
          }
          if (!snapshot.hasData || snapshot.data!['ayat'] == null) {
            return const Center(
              child: Text("Data Ayat Tidak Ditemukan",
                  style: TextStyle(color: Colors.white)),
            );
          }

          final List<dynamic> ayatList = snapshot.data!['ayat'];

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            physics: const BouncingScrollPhysics(),
            itemCount: ayatList.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return _buildHeaderSurah(primaryGreen);
              }

              final ayat = ayatList[index - 1];
              return _buildAyatItem(ayat, primaryGreen);
            },
          );
        },
      ),
    );
  }

  Widget _buildAyatItem(dynamic ayat, Color primaryGreen) {
    return Consumer<FavoriteProvider>(
      builder: (context, favProv, _) {
        final bool isFav = favProv.isFavoriteAyat(
          widget.surah['nomor'],
          ayat['nomorAyat'],
        );

        return Padding(
          padding: const EdgeInsets.only(bottom: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: primaryGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "${ayat['nomorAyat']}",
                      style: const TextStyle(
                          color: Color(0xFF2ECC71),
                          fontWeight: FontWeight.bold,
                          fontSize: 13),
                    ),
                  ),
                  Row(
                    children: [
                      // Tombol Favorit
                      GestureDetector(
                        onTap: () => _toggleFavorite(ayat),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          transitionBuilder: (child, animation) =>
                              ScaleTransition(scale: animation, child: child),
                          child: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            key: ValueKey(isFav),
                            color: isFav ? const Color(0xFFFF5C5C) : Colors.white24,
                            size: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Tombol Share
                      GestureDetector(
                        onTap: () => _shareAyat(ayat),
                        child: const Icon(Icons.share_outlined, color: Colors.white24, size: 20),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 25),
              Text(
                ayat['teksArab'] ?? '',
                textAlign: TextAlign.right,
                style: GoogleFonts.amiri(
                  fontSize: 32,
                  height: 2.2,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                ayat['teksLatin'] ?? '',
                style: GoogleFonts.plusJakartaSans(
                  color: primaryGreen,
                  fontStyle: FontStyle.italic,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                ayat['teksIndonesia'] ?? '',
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white70,
                  fontSize: 15,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 25),
              const Divider(color: Colors.white10, thickness: 1),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeaderSurah(Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 30),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.2), color.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        children: [
          Text(
            widget.surah['namaLatin'] ?? '',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            widget.surah['arti'] ?? '',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(color: Colors.white24),
          ),
          Text(
            "${(widget.surah['tempatTurun'] ?? '').toUpperCase()} • ${widget.surah['jumlahAyat']} AYAT",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              letterSpacing: 2,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}