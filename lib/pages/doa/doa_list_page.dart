import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/theme_provider.dart';
import '../favorites_page.dart';

class DoaListPage extends StatefulWidget {
  const DoaListPage({super.key});

  @override
  State<DoaListPage> createState() => _DoaListPageState();
}

class _DoaListPageState extends State<DoaListPage> {
  List _allDoa = [];
  List _filteredDoa = [];
  bool _isLoading = true;
  bool _isError = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchDoa();
  }

  Future<void> fetchDoa() async {
    try {
      final response = await http.get(
        Uri.parse('https://islamic-api-zhirrr.vercel.app/api/doaharian'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['data'] != null) {
          setState(() {
            _allDoa = data['data'];
            _filteredDoa = _allDoa;
            _isLoading = false;
            _isError = false;
          });
        }
      } else {
        throw Exception();
      }
    } catch (e) {
      debugPrint("API Error: $e");
      setState(() {
        _isLoading = false;
        _isError = true;
      });
    }
  }

  void _filterDoa(String query) {
    setState(() {
      _filteredDoa = _allDoa.where((doa) {
        final title = (doa['title'] ?? doa['doa'] ?? doa['nama'] ?? "").toString().toLowerCase();
        return title.contains(query.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = context.watch<ThemeProvider>().isDarkMode;
    final Color bg        = isDarkMode ? const Color(0xFF0F120F) : const Color(0xFFF5F5F5);
    final Color cardColor = isDarkMode ? const Color(0xFF1A1D1A) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF0F120F);
    final Color subText   = isDarkMode ? Colors.white38 : Colors.black45;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Kumpulan Doa",
          style: GoogleFonts.plusJakartaSans(color: textColor, fontWeight: FontWeight.bold),
        ),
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
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 15),
            child: TextField(
              controller: _searchController,
              onChanged: _filterDoa,
              style: TextStyle(color: textColor),
              decoration: InputDecoration(
                hintText: "Cari doa harian...",
                hintStyle: TextStyle(color: subText, fontSize: 14),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF1FAF74), size: 20),
                filled: true,
                fillColor: cardColor,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(child: _buildBody(context, cardColor, textColor, subText)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, Color cardColor, Color textColor, Color subText) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF1FAF74)));
    }

    if (_isError || _allDoa.isEmpty) {
      return _buildErrorPlaceholder(textColor);
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: _filteredDoa.length,
      itemBuilder: (context, index) {
        final doa = _filteredDoa[index];

        String judul = doa['title'] ?? doa['doa'] ?? doa['nama'] ?? "Doa Harian";
        if (judul.toLowerCase() == 'untitled' || judul.trim().isEmpty) {
          judul = "Doa Harian";
        }
        String arab = doa['arabic'] ?? doa['ayat'] ?? doa['ar'] ?? "";
        String arti = doa['translation'] ?? doa['artinya'] ?? doa['id'] ?? "Terjemahan tidak tersedia.";

        return Consumer<FavoriteProvider>(
          builder: (context, favProv, _) {
            final bool isFav = favProv.isFavoriteDoa(judul);

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.black.withOpacity(0.05)),
              ),
              child: Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  iconColor: const Color(0xFF1FAF74),
                  collapsedIconColor: textColor.withOpacity(0.4),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          judul,
                          style: GoogleFonts.plusJakartaSans(
                            color: textColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          favProv.toggleFavoriteDoa(
                            title: judul,
                            arabic: arab,
                            translation: arti,
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  Icon(
                                    !isFav ? Icons.favorite : Icons.favorite_border,
                                    color: !isFav ? const Color(0xFFFF5C5C) : Colors.white54,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(!isFav ? "Ditambahkan ke favorit" : "Dihapus dari favorit"),
                                ],
                              ),
                              backgroundColor: const Color(0xFF1A1D1A),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          transitionBuilder: (child, animation) =>
                              ScaleTransition(scale: animation, child: child),
                          child: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            key: ValueKey(isFav),
                            color: isFav ? const Color(0xFFFF5C5C) : textColor.withOpacity(0.3),
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Divider(color: textColor.withOpacity(0.1)),
                          const SizedBox(height: 15),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              arab,
                              textAlign: TextAlign.right,
                              style: GoogleFonts.amiri(
                                color: const Color(0xFF1FAF74),
                                fontSize: 24,
                                height: 1.8,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            "Artinya:",
                            style: TextStyle(
                              color: Color(0xFF1FAF74),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            arti,
                            style: TextStyle(
                              color: textColor.withOpacity(0.7),
                              fontSize: 14,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildErrorPlaceholder(Color textColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off_rounded, color: textColor.withOpacity(0.1), size: 80),
          const SizedBox(height: 16),
          Text("Gagal memuat data API", style: TextStyle(color: textColor.withOpacity(0.4))),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: fetchDoa,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B2D20)),
            child: const Text("Coba Lagi", style: TextStyle(color: Color(0xFF1FAF74))),
          ),
        ],
      ),
    );
  }
}