import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../providers/theme_provider.dart';

import 'asmaul_husna_page.dart';
import 'quran/quran_list_page.dart';
import 'sholat/jadwal_shalat_page.dart';
import 'doa/doa_list_page.dart';
import 'profile/profile_page.dart';
import 'ceramah/ceramah_page.dart';
import 'tasbih/tasbih_page.dart';
import 'arbain/arbain_page.dart';
import 'qiblat/qiblat_page.dart';
import 'favorites_page.dart';
import 'kalender/kalender_hijriah_page.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final bool isDarkMode = themeProvider.isDarkMode;

    final Color bgColor = isDarkMode ? const Color(0xFF0F120F) : const Color(0xFFF5F5F5);
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF0F120F);
    final Color subTextColor = isDarkMode ? Colors.white38 : Colors.black45;
    final Color cardColor = isDarkMode ? const Color(0xFF1A1D1A) : Colors.white;
    final bool isEng = context.watch<LanguageProvider>().isEnglish;

    final List<Widget> pages = [
      UltraDashboard(
        isDarkMode: isDarkMode,
        toggleTheme: () => context.read<ThemeProvider>().toggleTheme(),
        textColor: textColor,
        subTextColor: subTextColor,
        cardColor: cardColor,
        onNavigate: (index) => setState(() => _currentIndex = index),
      ),
      const QuranListPage(),
      const JadwalShalatPage(),
      const DoaListPage(),
      Consumer<AuthProvider>(
        builder: (context, auth, _) => ProfilePage(
          email: auth.userEmail,
          nama: auth.userName,
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: bgColor,
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        backgroundColor: isDarkMode ? const Color(0xFF121212) : Colors.white,
        selectedItemColor: const Color(0xFF1FAF74),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Home"),
          const BottomNavigationBarItem(icon: Icon(Icons.menu_book_rounded), label: "Quran"),
          BottomNavigationBarItem(icon: const Icon(Icons.calendar_month), label: isEng ? "Schedule" : "Jadwal"),
          BottomNavigationBarItem(icon: const Icon(Icons.favorite_rounded), label: isEng ? "Prayers" : "Doa"),
          BottomNavigationBarItem(icon: const Icon(Icons.person_rounded), label: isEng ? "Profile" : "Profil"),
        ],
      ),
    );
  }
}

class UltraDashboard extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback toggleTheme;
  final Color textColor;
  final Color subTextColor;
  final Color cardColor;
  final Function(int) onNavigate;

  const UltraDashboard({
    super.key,
    required this.isDarkMode,
    required this.toggleTheme,
    required this.textColor,
    required this.subTextColor,
    required this.cardColor,
    required this.onNavigate,
  });

  @override
  State<UltraDashboard> createState() => _UltraDashboardState();
}

class _UltraDashboardState extends State<UltraDashboard> {
  String _getPrayerName(bool isEng) {
    final h = DateTime.now().hour;
    if (h >= 4 && h < 12) return isEng ? "Fajr" : "Subuh";
    if (h >= 12 && h < 15) return isEng ? "Dhuhr" : "Dzuhur";
    if (h >= 15 && h < 18) return isEng ? "Asr" : "Ashar";
    if (h >= 18 && h < 19) return "Maghrib";
    if (h >= 19 && h < 24) return isEng ? "Isha" : "Isya";
    return isEng ? "Fajr" : "Subuh";
  }

  String _getPrayerTime() {
    final h = DateTime.now().hour;
    if (h >= 4 && h < 12) return "04:38";
    if (h >= 12 && h < 15) return "12:01";
    if (h >= 15 && h < 18) return "15:18";
    if (h >= 18 && h < 19) return "18:02";
    if (h >= 19) return "19:12";
    return "04:38";
  }

  @override
  Widget build(BuildContext context) {
    final bool isEng = context.watch<LanguageProvider>().isEnglish;
    final DateTime now = DateTime.now();

    final String tanggalLengkap = isEng
        ? DateFormat('EEEE, d MMMM yyyy').format(now)
        : DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(now);

    return ListView(
      padding: const EdgeInsets.all(25),
      children: [
        // --- HEADER ---
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Hijraziee",
                    style: GoogleFonts.plusJakartaSans(
                        color: widget.textColor,
                        fontSize: 24,
                        fontWeight: FontWeight.bold)),
                Text(
                  tanggalLengkap,
                  style: TextStyle(color: widget.subTextColor, fontSize: 12),
                ),
              ],
            ),
            Row(children: [
              IconButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const FavoritesPage())),
                icon: const Icon(Icons.favorite_rounded,
                    color: Color(0xFFFF5C5C), size: 22),
                tooltip: isEng ? "Favorites" : "Favorit",
              ),
              IconButton(
                onPressed: widget.toggleTheme,
                icon: Icon(
                    widget.isDarkMode
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                    color: const Color(0xFF1FAF74)),
              ),
            ]),
          ],
        ),
        const SizedBox(height: 25),

        // --- CARD JADWAL SHOLAT ---
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFF0B2D20), Color(0xFF133A2B)]),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.access_time_filled,
                        color: Colors.orange, size: 14),
                    const SizedBox(width: 5),
                    Text(isEng ? "UPCOMING" : "MENJELANG",
                        style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 10,
                            letterSpacing: 1.2)),
                  ]),
                  Text(_getPrayerName(isEng),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(_getPrayerTime(),
                      style: const TextStyle(
                          color: Color(0xFF1FAF74),
                          fontSize: 32,
                          fontWeight: FontWeight.bold)),
                  Row(children: [
                    const Icon(Icons.location_on,
                        color: Color(0xFF1FAF74), size: 12),
                    Text(" KAB. CIANJUR",
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 10,
                            fontWeight: FontWeight.bold)),
                  ]),
                ],
              )
            ],
          ),
        ),

        const SizedBox(height: 30),
        Center(
            child: Text(isEng ? "Main Menu" : "Menu Utama",
                style: GoogleFonts.plusJakartaSans(
                    color: widget.textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold))),
        const SizedBox(height: 20),

        // --- GRID MENU UTAMA ---
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: 20,
          crossAxisSpacing: 20,
          children: [
            _buildGridItem(Icons.menu_book, "Al-Quran", () => widget.onNavigate(1)),
            _buildGridItem(Icons.calendar_month, isEng ? "Schedule" : "Jadwal", () => widget.onNavigate(2)),
            _buildGridItem(Icons.front_hand, isEng ? "Daily Prayers" : "Doa Harian", () => widget.onNavigate(3)),
            _buildGridItem(Icons.explore, isEng ? "Qibla" : "Kiblat", () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const QiblatPage()));
            }),
            _buildGridItem(Icons.auto_awesome_mosaic, "Asmaul Husna", () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const AsmaulHusnaPage()));
            }),
            _buildGridItem(Icons.calendar_month_outlined, isEng ? "Hijri Cal" : "Kalender", () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const KalenderHijriahPage()));
            }),
            _buildGridItem(Icons.book, "Arba'in", () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ArbainPage()));
            }),
            _buildGridItem(Icons.play_circle_filled, isEng ? "Lectures" : "Ceramah", () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const CeramahPage()));
            }),
            _buildGridItem(Icons.fingerprint, isEng ? "Counter" : "Tasbih", () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const TasbihPage()));
            }),
            _buildGridItem(Icons.settings, isEng ? "Settings" : "Pengaturan", () {
              widget.onNavigate(4);
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildGridItem(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: widget.cardColor,
              borderRadius: BorderRadius.circular(18),
              boxShadow: widget.isDarkMode
                  ? []
                  : [const BoxShadow(color: Colors.black12, blurRadius: 4)],
            ),
            child: Icon(icon, color: const Color(0xFF1FAF74), size: 28),
          ),
          const SizedBox(height: 8),
          Text(label,
              style: TextStyle(
                  color: widget.textColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w600),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}