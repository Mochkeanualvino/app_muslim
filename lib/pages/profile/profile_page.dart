import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/theme_provider.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

class ProfilePage extends StatefulWidget {
  final String email;
  final String nama;

  const ProfilePage({
    super.key,
    this.email = "keanualvino@email.com",
    this.nama = "Keanu Alvino",
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _notifSubuh = true;
  bool _notifDzuhur = true;
  bool _notifAshar = true;
  bool _notifMaghrib = true;
  bool _notifIsya = true;
  DateTime? _joinDate;

  @override
  void initState() {
    super.initState();
    _loadJoinDate();
  }

  Future<void> _loadJoinDate() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('join_date');
    if (saved != null) {
      setState(() => _joinDate = DateTime.parse(saved));
    } else {
      final now = DateTime.now();
      await prefs.setString('join_date', now.toIso8601String());
      setState(() => _joinDate = now);
    }
  }

  String _formatJoinDate(bool isEng) {
    final date = _joinDate ?? DateTime.now();
    return isEng
        ? DateFormat('d MMMM yyyy').format(date)
        : DateFormat('d MMMM yyyy', 'id_ID').format(date);
  }

  void _processLogout() {
    final bool isEng = context.read<LanguageProvider>().isEnglish;
    final bool isDarkMode = context.read<ThemeProvider>().isDarkMode;
    final Color dialogBg = isDarkMode ? const Color(0xFF1A1D1A) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF0F120F);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: dialogBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(isEng ? "Confirm Logout" : "Konfirmasi Keluar",
            style: TextStyle(color: textColor)),
        content: Text(
            isEng ? "Are you sure you want to logout?" : "Apakah Anda yakin ingin keluar?",
            style: TextStyle(color: textColor.withOpacity(0.7))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(isEng ? "Cancel" : "Batal",
                  style: TextStyle(color: textColor.withOpacity(0.4)))),
          TextButton(
            onPressed: () { Navigator.pop(context); context.read<AuthProvider>().logout(); },
            child: Text(isEng ? "Logout" : "Keluar",
                style: const TextStyle(color: Color(0xFFFF5C5C), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showLanguagePicker() {
    final langProv = context.read<LanguageProvider>();
    final bool isDarkMode = context.read<ThemeProvider>().isDarkMode;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDarkMode ? const Color(0xFF1A1D1A) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) {
        return StatefulBuilder(builder: (context, setSheetState) {
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 16),
                Text("Pilih Bahasa / Select Language",
                    style: GoogleFonts.plusJakartaSans(color: const Color(0xFF1FAF74), fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 15),
                _langTile("🇮🇩  Bahasa Indonesia", "Indonesia", langProv, setSheetState, isDarkMode),
                _langTile("🇬🇧  English", "English", langProv, setSheetState, isDarkMode),
              ]),
            ),
          );
        });
      },
    );
  }

  Widget _langTile(String label, String value, LanguageProvider langProv, StateSetter setSheetState, bool isDarkMode) {
    final bool selected = langProv.currentLanguage == value;
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF0F120F);
    return ListTile(
      title: Text(label, style: TextStyle(color: selected ? const Color(0xFF1FAF74) : textColor, fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
      leading: Radio<String>(
        value: value, groupValue: langProv.currentLanguage,
        activeColor: const Color(0xFF1FAF74),
        onChanged: (val) { langProv.setLanguage(val!); setSheetState(() {}); Navigator.pop(context); },
      ),
      trailing: selected ? const Icon(Icons.check_circle, color: Color(0xFF1FAF74), size: 20) : null,
      onTap: () { langProv.setLanguage(value); setSheetState(() {}); Navigator.pop(context); },
    );
  }

  void _showPersonalInfo() {
    final bool isEng = context.read<LanguageProvider>().isEnglish;
    final bool isDarkMode = context.read<ThemeProvider>().isDarkMode;
    final Color dialogBg = isDarkMode ? const Color(0xFF1A1D1A) : Colors.white;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: dialogBg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 20),
              Text(isEng ? "Personal Information" : "Informasi Pribadi",
                  style: GoogleFonts.plusJakartaSans(color: const Color(0xFF1FAF74), fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 24),
              _infoRow(Icons.person_outline, isEng ? "Name" : "Nama", widget.nama, isDarkMode),
              const Divider(color: Colors.white10, height: 24),
              _infoRow(Icons.email_outlined, "Email", widget.email, isDarkMode),
              const Divider(color: Colors.white10, height: 24),
              _infoRow(Icons.calendar_today, isEng ? "Joined" : "Bergabung", _formatJoinDate(isEng), isDarkMode),
              const Divider(color: Colors.white10, height: 24),
              _infoRow(Icons.verified_user_outlined, "Status", isEng ? "Active" : "Aktif", isDarkMode),
              const SizedBox(height: 20),
            ]),
          ),
        );
      },
    );
  }

  Widget _infoRow(IconData icon, String label, String value, bool isDarkMode) {
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF0F120F);
    return Row(children: [
      Icon(icon, color: const Color(0xFF1FAF74), size: 20),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text("", style: TextStyle(color: Colors.white38, fontSize: 11)),
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11)),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(color: textColor, fontSize: 15, fontWeight: FontWeight.w500)),
      ])),
    ]);
  }

  void _testAdzanNotification() async {
    final bool isEng = context.read<LanguageProvider>().isEnglish;
    try {
      final permission = await html.Notification.requestPermission();
      if (permission == "granted") {
        html.Notification(
          isEng ? "🕌 Adhan Notification Test" : "🕌 Test Notifikasi Adzan",
          body: isEng ? "Alhamdulillah! Notifications are working." : "Alhamdulillah! Notifikasi berfungsi.",
          icon: "https://cdn-icons-png.flaticon.com/512/3190/3190613.png",
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Row(children: [
              const Icon(Icons.check_circle, color: Color(0xFF1FAF74), size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(isEng ? "Notification sent!" : "Notifikasi terkirim!")),
            ]),
            backgroundColor: const Color(0xFF0B2D20),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ));
        }
      }
    } catch (e) {
      if (mounted) _showFallbackNotification(isEng);
    }
  }

  void _showFallbackNotification(bool isEng) {
    final bool isDarkMode = context.read<ThemeProvider>().isDarkMode;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDarkMode ? const Color(0xFF1A1D1A) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: const Color(0xFF1FAF74).withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.mosque, color: Color(0xFF1FAF74), size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(isEng ? "Adhan Time!" : "Waktu Adzan!",
              style: TextStyle(color: isDarkMode ? Colors.white : const Color(0xFF0F120F), fontSize: 18))),
        ]),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF0B2D20), Color(0xFF133A2B)]),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(children: [
              Text(isEng ? "🕌 Maghrib Prayer Time" : "🕌 Waktu Sholat Maghrib",
                  style: const TextStyle(color: Color(0xFF1FAF74), fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              Text(
                isEng ? "It's time for Maghrib prayer." : "Telah masuk waktu sholat Maghrib.",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
              ),
            ]),
          ),
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK", style: TextStyle(color: Color(0xFF1FAF74), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showNotifSettings() {
    final bool isEng = context.read<LanguageProvider>().isEnglish;
    final bool isDarkMode = context.read<ThemeProvider>().isDarkMode;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDarkMode ? const Color(0xFF1A1D1A) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) {
        return StatefulBuilder(builder: (context, setSheetState) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 20),
                Text(isEng ? "Adhan Notifications" : "Notifikasi Adzan",
                    style: GoogleFonts.plusJakartaSans(color: const Color(0xFF1FAF74), fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 20),
                _notifSwitch(isEng ? "Fajr" : "Subuh", _notifSubuh, (v) { setState(() => _notifSubuh = v); setSheetState(() {}); }, isDarkMode),
                _notifSwitch(isEng ? "Dhuhr" : "Dzuhur", _notifDzuhur, (v) { setState(() => _notifDzuhur = v); setSheetState(() {}); }, isDarkMode),
                _notifSwitch(isEng ? "Asr" : "Ashar", _notifAshar, (v) { setState(() => _notifAshar = v); setSheetState(() {}); }, isDarkMode),
                _notifSwitch("Maghrib", _notifMaghrib, (v) { setState(() => _notifMaghrib = v); setSheetState(() {}); }, isDarkMode),
                _notifSwitch(isEng ? "Isha" : "Isya", _notifIsya, (v) { setState(() => _notifIsya = v); setSheetState(() {}); }, isDarkMode),
                const SizedBox(height: 16),
                const Divider(color: Colors.white10),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () { Navigator.pop(context); _testAdzanNotification(); },
                    icon: const Icon(Icons.notifications_active, size: 20),
                    label: Text(isEng ? "🔔 Test Adhan Notification" : "🔔 Test Notifikasi Adzan",
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0B2D20),
                      foregroundColor: const Color(0xFF1FAF74),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ]),
            ),
          );
        });
      },
    );
  }

  Widget _notifSwitch(String name, bool value, ValueChanged<bool> onChanged, bool isDarkMode) {
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF0F120F);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        const Icon(Icons.notifications_active, color: Color(0xFF1FAF74), size: 18),
        const SizedBox(width: 12),
        Expanded(child: Text(name, style: TextStyle(color: textColor, fontSize: 15))),
        Switch(value: value, onChanged: onChanged, activeColor: const Color(0xFF1FAF74), inactiveTrackColor: Colors.white12),
      ]),
    );
  }

  void _showAbout() {
    final bool isEng = context.read<LanguageProvider>().isEnglish;
    final bool isDarkMode = context.read<ThemeProvider>().isDarkMode;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDarkMode ? const Color(0xFF1A1D1A) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFF1FAF74).withOpacity(0.1), shape: BoxShape.circle),
                child: const Icon(Icons.mosque, color: Color(0xFF1FAF74), size: 40),
              ),
              const SizedBox(height: 16),
              Text("Hijraziee", style: GoogleFonts.plusJakartaSans(color: isDarkMode ? Colors.white : const Color(0xFF0F120F), fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text("Digital Karim", style: TextStyle(color: Color(0xFF1FAF74), fontSize: 13)),
              const SizedBox(height: 16),
              Text(
                isEng ? "A complete Muslim app to assist\nyour daily worship." : "Aplikasi Muslim lengkap untuk membantu\nibadah harian Anda.",
                textAlign: TextAlign.center,
                style: TextStyle(color: isDarkMode ? Colors.white54 : Colors.black54, fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 16),
              Text(isEng ? "Version 1.0.0" : "Versi 1.0.0", style: const TextStyle(color: Colors.white24, fontSize: 12)),
              const SizedBox(height: 20),
            ]),
          ),
        );
      },
    );
  }

  void _shareApp() {
    final bool isEng = context.read<LanguageProvider>().isEnglish;
    final text = isEng
        ? "Download Hijraziee - A complete Muslim app for daily worship! 🕌✨"
        : "Download Hijraziee - Aplikasi Muslim lengkap untuk ibadah harian! 🕌✨";
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.check_circle, color: Color(0xFF1FAF74), size: 20),
        const SizedBox(width: 10),
        Text(isEng ? "Link copied!" : "Link berhasil disalin!"),
      ]),
      backgroundColor: const Color(0xFF1A1D1A),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final bool isEng = context.watch<LanguageProvider>().isEnglish;
    final bool isDarkMode = context.watch<ThemeProvider>().isDarkMode;
    final Color bg = isDarkMode ? const Color(0xFF0F120F) : const Color(0xFFF5F5F5);
    final Color cardColor = isDarkMode ? const Color(0xFF1A1D1A) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF0F120F);
    final Color subTextColor = isDarkMode ? Colors.grey : Colors.black54;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: Column(children: [
            Center(child: Column(children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFF1FAF74), width: 2)),
                child: CircleAvatar(radius: 55, backgroundColor: isDarkMode ? const Color(0xFF1A1D1A) : Colors.grey.shade200, child: const Icon(Icons.person, size: 60, color: Color(0xFF1FAF74))),
              ),
              const SizedBox(height: 16),
              Text(widget.nama, style: GoogleFonts.plusJakartaSans(color: textColor, fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(widget.email, style: TextStyle(color: subTextColor, fontSize: 14)),
              const SizedBox(height: 6),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.calendar_today, color: Color(0xFF1FAF74), size: 12),
                const SizedBox(width: 5),
                Text(
                  (isEng ? "Joined: " : "Bergabung: ") + _formatJoinDate(isEng),
                  style: TextStyle(color: textColor.withOpacity(0.3), fontSize: 12),
                ),
              ]),
            ])),
            const SizedBox(height: 40),
            _buildSectionTitle(isEng ? "ACCOUNT SETTINGS" : "PENGATURAN AKUN", textColor),
            Container(
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(20)),
              child: Column(children: [
                _buildProfileItem(Icons.person_outline, isEng ? "Personal Information" : "Informasi Pribadi", _showPersonalInfo, textColor),
                _buildDivider(),
                _buildProfileItem(Icons.notifications_none_outlined, isEng ? "Adhan Notifications" : "Notifikasi Adzan", _showNotifSettings, textColor),
                _buildDivider(),
                _buildProfileItem(Icons.language_outlined, isEng ? "Language" : "Bahasa", _showLanguagePicker, textColor),
              ]),
            ),
            const SizedBox(height: 20),
            _buildSectionTitle(isEng ? "OTHERS" : "LAINNYA", textColor),
            Container(
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(20)),
              child: Column(children: [
                _buildProfileItem(Icons.share_outlined, isEng ? "Share App" : "Bagikan Aplikasi", _shareApp, textColor),
                _buildDivider(),
                _buildProfileItem(Icons.info_outline, isEng ? "About" : "Tentang Aplikasi", _showAbout, textColor),
              ]),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: _processLogout,
                style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: const Color(0xFF2C0B0B),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                child: Text(isEng ? "Logout Account" : "Keluar Akun",
                    style: const TextStyle(color: Color(0xFFFF5C5C), fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
            const SizedBox(height: 20),
            Text(isEng ? "Version 1.0.0" : "Versi 1.0.0", style: const TextStyle(color: Colors.white24, fontSize: 12)),
          ]),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Align(
          alignment: Alignment.centerLeft,
          child: Text(title, style: TextStyle(color: textColor.withOpacity(0.4), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.1))),
    );
  }

  Widget _buildProfileItem(IconData icon, String title, VoidCallback onTap, Color textColor) {
    return ListTile(
      onTap: onTap,
      leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: const Color(0xFF0B2D20), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: const Color(0xFF1FAF74), size: 20)),
      title: Text(title, style: TextStyle(color: textColor, fontSize: 15)),
      trailing: Icon(Icons.chevron_right, color: textColor.withOpacity(0.2), size: 18),
    );
  }

  Widget _buildDivider() {
    return Divider(color: Colors.white.withOpacity(0.05), height: 1, indent: 65);
  }
}