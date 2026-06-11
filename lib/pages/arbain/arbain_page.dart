import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../data/arbain_data.dart';
import '../../providers/theme_provider.dart';

class ArbainPage extends StatefulWidget {
  const ArbainPage({super.key});

  @override
  State<ArbainPage> createState() => _ArbainPageState();
}

class _ArbainPageState extends State<ArbainPage> {
  List<Map<String, String>> _filteredList = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredList = ArbainData.hadits;
  }

  void _filter(String query) {
    setState(() {
      _filteredList = ArbainData.hadits.where((h) {
        final judul = (h['judul'] ?? '').toLowerCase();
        final arti = (h['arti'] ?? '').toLowerCase();
        return judul.contains(query.toLowerCase()) ||
            arti.contains(query.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = context.watch<ThemeProvider>().isDarkMode;
    const Color primaryGreen = Color(0xFF1FAF74);
    final Color bg = isDarkMode ? const Color(0xFF0F120F) : const Color(0xFFF5F5F5);
    final Color cardBg = isDarkMode ? const Color(0xFF1A1D1A) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF0F120F);
    final Color subTextColor = isDarkMode ? Colors.white38 : Colors.black45;
    final Color headerBg = isDarkMode ? const Color(0xFF0B2D20) : const Color(0xFF1FAF74);
    final Color searchBg = isDarkMode ? Colors.white : Colors.white;
    final Color searchTextColor = Colors.black;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: headerBg,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new,
              color: isDarkMode ? Colors.white : Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Hadits Arba'in",
          style: GoogleFonts.plusJakartaSans(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            decoration: BoxDecoration(
              color: headerBg,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Column(
              children: [
                Text(
                  "40 Hadits Imam Nawawi",
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white60,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: searchBg,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _filter,
                    style: TextStyle(color: searchTextColor),
                    decoration: const InputDecoration(
                      hintText: "Cari hadits...",
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                      prefixIcon: Icon(Icons.search, color: primaryGreen),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _filteredList.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off,
                            color: Colors.white.withOpacity(0.1), size: 80),
                        const SizedBox(height: 16),
                        Text("Hadits tidak ditemukan",
                            style: TextStyle(color: subTextColor)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 15, 20, 20),
                    itemCount: _filteredList.length,
                    itemBuilder: (context, index) {
                      final hadits = _filteredList[index];
                      return _buildHaditsCard(
                          hadits, cardBg, textColor, subTextColor, primaryGreen);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHaditsCard(Map<String, String> hadits, Color cardBg,
      Color textColor, Color subTextColor, Color primaryGreen) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.03)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          iconColor: primaryGreen,
          collapsedIconColor: subTextColor,
          tilePadding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
          leading: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: primaryGreen.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              hadits['no'] ?? '',
              style: TextStyle(
                color: primaryGreen,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          title: Text(
            hadits['judul'] ?? '',
            style: GoogleFonts.plusJakartaSans(
              color: textColor,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          subtitle: Text(
            hadits['perawi'] ?? '',
            style: TextStyle(color: subTextColor, fontSize: 11),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Divider(color: Colors.white10),
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0B2D20).withOpacity(0.5),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      hadits['arabic'] ?? '',
                      textAlign: TextAlign.right,
                      style: GoogleFonts.amiri(
                        color: Colors.white,
                        fontSize: 24,
                        height: 2.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    hadits['latin'] ?? '',
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFFFFB300),
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(Icons.translate, color: primaryGreen, size: 16),
                      const SizedBox(width: 8),
                      Text("Terjemahan",
                          style: TextStyle(
                              color: primaryGreen,
                              fontWeight: FontWeight.bold,
                              fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    hadits['arti'] ?? '',
                    style: TextStyle(
                      color: textColor.withOpacity(0.7),
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}