import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:hijri/hijri_calendar.dart';
import '../../providers/language_provider.dart';
import '../../providers/theme_provider.dart';

class KalenderHijriahPage extends StatefulWidget {
  const KalenderHijriahPage({super.key});

  @override
  State<KalenderHijriahPage> createState() => _KalenderHijriahPageState();
}

class _KalenderHijriahPageState extends State<KalenderHijriahPage> {
  late HijriCalendar _focusedHijri;
  late HijriCalendar _selectedHijri;
  late HijriCalendar _todayHijri;

  static const Color green = Color(0xFF2ECC71);
  static const Color darkGreen = Color(0xFF0B2D20);

  final List<Map<String, String>> _hariRaya = [
    {"nama": "Tahun Baru Hijriah", "namaEng": "Islamic New Year", "hijri": "1 Muharram 1447", "masehi": "27 Juni 2025"},
    {"nama": "Asyura", "namaEng": "Day of Ashura", "hijri": "10 Muharram 1447", "masehi": "6 Juli 2025"},
    {"nama": "Maulid Nabi SAW", "namaEng": "Prophet's Birthday", "hijri": "12 Rabi'ul Awal 1447", "masehi": "5 September 2025"},
    {"nama": "Isra Mi'raj", "namaEng": "Isra Mi'raj", "hijri": "27 Rajab 1447", "masehi": "16 Januari 2026"},
    {"nama": "Nuzulul Qur'an", "namaEng": "Revelation of Quran", "hijri": "17 Ramadhan 1447", "masehi": "16 Maret 2026"},
    {"nama": "Idul Fitri", "namaEng": "Eid Al-Fitr", "hijri": "1 Syawal 1447", "masehi": "31 Maret 2026"},
    {"nama": "Idul Adha", "namaEng": "Eid Al-Adha", "hijri": "10 Dzulhijjah 1447", "masehi": "7 Juni 2026"},
    {"nama": "Tahun Baru Hijriah", "namaEng": "Islamic New Year", "hijri": "1 Muharram 1448", "masehi": "17 Juni 2026"},
  ];

  @override
  void initState() {
    super.initState();
    _todayHijri = HijriCalendar.now();
    _focusedHijri = HijriCalendar.now();
    _selectedHijri = HijriCalendar.now();
  }

  static const List<String> _hijriMonths = [
    "Muharram", "Safar", "Rabi'ul Awal", "Rabi'ul Akhir",
    "Jumadil Awal", "Jumadil Akhir", "Rajab", "Sya'ban",
    "Ramadhan", "Syawal", "Dzulqa'dah", "Dzulhijjah"
  ];

  String _monthName(int m) => (m >= 1 && m <= 12) ? _hijriMonths[m - 1] : "";

  int _daysInHijriMonth(int year, int month) {
    if (month % 2 == 1) return 30;
    if (month == 12) {
      const kabisatMod = [2, 5, 7, 10, 13, 16, 18, 21, 24, 26, 29];
      return kabisatMod.contains(year % 30) ? 30 : 29;
    }
    return 29;
  }

  void _prevMonth() {
    setState(() {
      int m = _focusedHijri.hMonth - 1;
      int y = _focusedHijri.hYear;
      if (m < 1) { m = 12; y--; }
      _focusedHijri = HijriCalendar()..hYear = y..hMonth = m..hDay = 1;
      _selectedHijri = HijriCalendar()..hYear = y..hMonth = m..hDay = 1;
    });
  }

  void _nextMonth() {
    setState(() {
      int m = _focusedHijri.hMonth + 1;
      int y = _focusedHijri.hYear;
      if (m > 12) { m = 1; y++; }
      _focusedHijri = HijriCalendar()..hYear = y..hMonth = m..hDay = 1;
      _selectedHijri = HijriCalendar()..hYear = y..hMonth = m..hDay = 1;
    });
  }

  DateTime _hijriToGregorian(int hYear, int hMonth, int hDay) {
    final h = HijriCalendar()..hYear = hYear..hMonth = hMonth..hDay = hDay;
    return h.hijriToGregorian(hYear, hMonth, hDay);
  }

  @override
  Widget build(BuildContext context) {
    final bool isEng = context.watch<LanguageProvider>().isEnglish;
    final bool isDarkMode = context.watch<ThemeProvider>().isDarkMode;

    final Color bg = isDarkMode ? const Color(0xFF0F120F) : const Color(0xFFF5F5F5);
    final Color cardColor = isDarkMode ? const Color(0xFF1A1D1A) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF0F120F);
    final Color subTextColor = isDarkMode ? Colors.white54 : Colors.black54;
    final Color headerBg = isDarkMode ? const Color(0xFF0B2D20) : const Color(0xFF1FAF74);

    final daysInMonth = _daysInHijriMonth(_focusedHijri.hYear, _focusedHijri.hMonth);
    final firstDayGreg = _hijriToGregorian(_focusedHijri.hYear, _focusedHijri.hMonth, 1);
    int startOffset = firstDayGreg.weekday % 7;
    final selectedGreg = _hijriToGregorian(_selectedHijri.hYear, _selectedHijri.hMonth, _selectedHijri.hDay);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: headerBg,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isEng ? "Hijri Calendar" : "Kalender Hijriyah",
          style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // === CARD KALENDER ===
            Container(
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(icon: const Icon(Icons.chevron_left, color: green), onPressed: _prevMonth),
                      Column(children: [
                        Text(
                          "${_focusedHijri.hDay} ${_monthName(_focusedHijri.hMonth)} ${_focusedHijri.hYear}",
                          style: GoogleFonts.plusJakartaSans(color: green, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          isEng
                              ? DateFormat('d MMMM yyyy').format(DateTime.now())
                              : DateFormat('d MMMM yyyy', 'id_ID').format(DateTime.now()),
                          style: TextStyle(color: subTextColor, fontSize: 12),
                        ),
                      ]),
                      IconButton(icon: const Icon(Icons.chevron_right, color: green), onPressed: _nextMonth),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: ["S", "M", "T", "W", "T", "F", "S"]
                        .asMap()
                        .entries
                        .map((e) => SizedBox(
                              width: 36,
                              child: Center(
                                child: Text(e.value,
                                    style: TextStyle(
                                      color: (e.key == 0 || e.key == 6) ? Colors.red.shade300 : subTextColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    )),
                              ),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                  _buildGrid(daysInMonth, startOffset, textColor),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // === INFO TANGGAL TERPILIH ===
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [darkGreen, Color(0xFF133A2B)]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(children: [
                const Icon(Icons.calendar_today, color: green, size: 18),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    "${_selectedHijri.hDay} ${_monthName(_selectedHijri.hMonth)} ${_selectedHijri.hYear} H",
                    style: GoogleFonts.plusJakartaSans(color: green, fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  Text(
                    isEng
                        ? DateFormat('EEEE, d MMMM yyyy').format(selectedGreg)
                        : DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(selectedGreg),
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ]),
              ]),
            ),
            const SizedBox(height: 20),

            // === HARI RAYA ISLAM ===
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(color: green, borderRadius: BorderRadius.circular(10)),
                child: Text(
                  isEng ? "Islamic Holidays" : "Hari Raya Islam",
                  style: GoogleFonts.plusJakartaSans(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ...(_hariRaya.map((hr) => _buildHariRayaItem(hr, isEng, cardColor, textColor))),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(int daysInMonth, int startOffset, Color textColor) {
    final List<Widget> cells = [];
    for (int i = 0; i < startOffset; i++) {
      cells.add(const SizedBox(width: 36, height: 36));
    }
    for (int d = 1; d <= daysInMonth; d++) {
      final isToday = d == _todayHijri.hDay &&
          _focusedHijri.hMonth == _todayHijri.hMonth &&
          _focusedHijri.hYear == _todayHijri.hYear;
      final isSelected = d == _selectedHijri.hDay &&
          _focusedHijri.hMonth == _selectedHijri.hMonth &&
          _focusedHijri.hYear == _selectedHijri.hYear;
      final greg = _hijriToGregorian(_focusedHijri.hYear, _focusedHijri.hMonth, d);
      final isWeekend = greg.weekday == DateTime.sunday || greg.weekday == DateTime.saturday;

      cells.add(GestureDetector(
        onTap: () => setState(() {
          _selectedHijri = HijriCalendar()
            ..hYear = _focusedHijri.hYear
            ..hMonth = _focusedHijri.hMonth
            ..hDay = d;
        }),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: isSelected ? green : isToday ? green.withOpacity(0.2) : Colors.transparent,
            shape: BoxShape.circle,
            border: isToday && !isSelected ? Border.all(color: green, width: 1.5) : null,
          ),
          child: Center(
            child: Text(
              "$d",
              style: TextStyle(
                color: isSelected ? Colors.black : isWeekend ? Colors.red.shade300 : textColor,
                fontWeight: isSelected || isToday ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ));
    }

    final List<Widget> rows = [];
    for (int i = 0; i < cells.length; i += 7) {
      final rowCells = cells.sublist(i, (i + 7) > cells.length ? cells.length : i + 7);
      while (rowCells.length < 7) rowCells.add(const SizedBox(width: 36, height: 36));
      rows.add(Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: rowCells));
      if (i + 7 < cells.length) rows.add(const SizedBox(height: 4));
    }
    return Column(children: rows);
  }

  Widget _buildHariRayaItem(Map<String, String> hr, bool isEng, Color cardColor, Color textColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              isEng ? hr['namaEng']! : hr['nama']!,
              style: GoogleFonts.plusJakartaSans(color: textColor, fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 3),
            Text(hr['hijri']!, style: const TextStyle(color: Colors.white38, fontSize: 12)),
          ]),
        ),
        Text(hr['masehi']!, style: const TextStyle(color: green, fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.all(6),
          decoration: const BoxDecoration(color: green, shape: BoxShape.circle),
          child: const Icon(Icons.info_outline, color: Colors.black, size: 14),
        ),
      ]),
    );
  }
}