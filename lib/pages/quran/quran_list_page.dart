import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../services/quran_service.dart';
import '../../providers/theme_provider.dart';
import 'quran_detail_page.dart';
import '../favorites_page.dart';

class QuranListPage extends StatefulWidget {
  const QuranListPage({super.key});

  @override
  State<QuranListPage> createState() => _QuranListPageState();
}

class _QuranListPageState extends State<QuranListPage> {
  late Future<List<dynamic>> surahList;
  List<dynamic> allSurah = [];
  List<dynamic> filteredSurah = [];
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    surahList = QuranService.getSurah();
  }

  void _filterSurah(String query) {
    setState(() {
      filteredSurah = query.isEmpty
          ? allSurah
          : allSurah
              .where((s) => (s['namaLatin'] ?? '')
                  .toLowerCase()
                  .contains(query.toLowerCase()))
              .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = context.watch<ThemeProvider>().isDarkMode;
    final Color bg = isDarkMode ? const Color(0xFF0F120F) : const Color(0xFFF5F5F5);
    final Color cardColor = isDarkMode ? const Color(0xFF1A1D1A) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF0F120F);
    final Color subTextColor = isDarkMode ? Colors.white38 : Colors.black45;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text("Al-Quran",
            style: GoogleFonts.plusJakartaSans(
                color: textColor, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_rounded, color: Color(0xFFFF5C5C)),
            tooltip: "Favorit",
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FavoritesPage()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: TextField(
              onChanged: _filterSurah,
              style: TextStyle(color: textColor),
              decoration: InputDecoration(
                hintText: "Cari surat...",
                hintStyle: TextStyle(color: subTextColor),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF2ECC71)),
                filled: true,
                fillColor: cardColor,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: surahList,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator(color: Color(0xFF2ECC71)));
                }
                if (snapshot.hasData) {
                  if (allSurah.isEmpty) {
                    allSurah = snapshot.data!;
                    filteredSurah = allSurah;
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: filteredSurah.length,
                    itemBuilder: (c, i) {
                      final s = filteredSurah[i];
                      return Card(
                        color: cardColor,
                        margin: const EdgeInsets.only(bottom: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18)),
                        child: ListTile(
                          onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => QuranDetailPage(surah: s))),
                          leading: CircleAvatar(
                            backgroundColor:
                                const Color(0xFF2ECC71).withOpacity(.15),
                            child: Text("${s['nomor']}",
                                style: const TextStyle(
                                    color: Color(0xFF2ECC71))),
                          ),
                          title: Text(s['namaLatin'],
                              style: TextStyle(
                                  color: textColor,
                                  fontWeight: FontWeight.bold)),
                          subtitle: Text(
                              "${s['jumlahAyat']} Ayat • ${s['arti']}",
                              style: TextStyle(color: subTextColor)),
                          trailing: Text(s['nama'],
                              style: GoogleFonts.amiri(
                                  color: const Color(0xFF2ECC71),
                                  fontSize: 20)),
                        ),
                      );
                    },
                  );
                }
                return Center(
                    child: Text("Gagal memuat data",
                        style: TextStyle(color: textColor)));
              },
            ),
          ),
        ],
      ),
    );
  }
}