import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';

class AsmaulHusnaPage extends StatefulWidget {
  const AsmaulHusnaPage({super.key});

  @override
  State<AsmaulHusnaPage> createState() => _AsmaulHusnaPageState();
}

class _AsmaulHusnaPageState extends State<AsmaulHusnaPage> {
  List _allAsma = [];
  List _filteredAsma = [];
  bool _isLoading = true;
  bool _isError = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchAsmaulHusna();
  }

  Future<void> fetchAsmaulHusna() async {
    try {
      final response = await http.get(
        Uri.parse('https://islamic-api-zhirrr.vercel.app/api/asmaulhusna'),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['data'] != null) {
          setState(() {
            _allAsma = data['data'];
            _filteredAsma = _allAsma;
            _isLoading = false;
            _isError = false;
          });
        }
      } else {
        throw Exception("Gagal memuat");
      }
    } catch (e) {
      setState(() { _isLoading = false; _isError = true; });
    }
  }

  void _filterAsma(String query) {
    setState(() {
      _filteredAsma = _allAsma.where((item) {
        final latin = (item['latin'] ?? "").toString().toLowerCase();
        final arti = (item['translation_id'] ?? "").toString().toLowerCase();
        return latin.contains(query.toLowerCase()) || arti.contains(query.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = context.watch<ThemeProvider>().isDarkMode;
    final Color bg = isDarkMode ? const Color(0xFF0F120F) : const Color(0xFFF5F5F5);
    final Color cardBg = isDarkMode ? const Color(0xFF1A1D1A) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF0F120F);
    final Color headerBg = isDarkMode ? const Color(0xFF0B2D20) : const Color(0xFF1FAF74);
    const Color primaryGreen = Color(0xFF1FAF74);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: headerBg,
        elevation: 0,
        centerTitle: true,
        title: Text("Asma'ul Husna",
            style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            decoration: BoxDecoration(
              color: headerBg,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
              child: TextField(
                controller: _searchController,
                onChanged: _filterAsma,
                style: const TextStyle(color: Colors.black),
                decoration: const InputDecoration(
                  hintText: "Cari Nama Allah...",
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                  prefixIcon: Icon(Icons.search, color: primaryGreen),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          Expanded(child: _buildContent(cardBg, primaryGreen, textColor)),
        ],
      ),
    );
  }

  Widget _buildContent(Color cardBg, Color primaryGreen, Color textColor) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF1FAF74)));
    }
    if (_isError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off_rounded, color: Colors.white10, size: 80),
            const SizedBox(height: 16),
            Text("Gagal memuat data API", style: TextStyle(color: textColor.withOpacity(0.4))),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: fetchAsmaulHusna,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B2D20)),
              child: const Text("Coba Lagi", style: TextStyle(color: Color(0xFF1FAF74))),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      itemCount: _filteredAsma.length,
      itemBuilder: (context, index) {
        final item = _filteredAsma[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 15),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4))],
          ),
          child: Row(
            children: [
              Container(
                width: 35, height: 35,
                decoration: BoxDecoration(color: primaryGreen.withOpacity(0.1), shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Text("${item['index'] ?? index + 1}",
                    style: TextStyle(color: primaryGreen, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
              const SizedBox(width: 15),
              Expanded(
                flex: 3,
                child: Column(children: [
                  Text(item['arabic'] ?? "",
                      style: GoogleFonts.amiri(color: textColor, fontSize: 26, fontWeight: FontWeight.bold)),
                  Text(
                    (item['latin'] ?? "").toString().toUpperCase(),
                    style: const TextStyle(color: Color(0xFFFFB300), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                  ),
                ]),
              ),
              Expanded(
                flex: 2,
                child: Text(item['translation_id'] ?? "",
                    style: GoogleFonts.plusJakartaSans(color: textColor.withOpacity(0.6), fontSize: 11),
                    textAlign: TextAlign.left),
              ),
            ],
          ),
        );
      },
    );
  }
}