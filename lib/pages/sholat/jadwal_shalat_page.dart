import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:hijri/hijri_calendar.dart';
import '../../providers/language_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/sholat_service.dart';

class JadwalShalatPage extends StatefulWidget {
  const JadwalShalatPage({super.key});

  @override
  State<JadwalShalatPage> createState() => _JadwalShalatPageState();
}

class _JadwalShalatPageState extends State<JadwalShalatPage> {
  final TextEditingController cityController = TextEditingController(text: "Cianjur");
  Future<List<dynamic>>? kalender;

  late DateTime _focusedMonth;
  late DateTime _selectedDate;

  List<dynamic>? _monthData;

  static const Color green = Color(0xFF2ECC71);
  static const Color darkGreen = Color(0xFF0B2D20);

  @override
  void initState() {
    super.initState();
    _focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);
    _selectedDate = DateTime.now();
    loadCalendar();
  }

  void loadCalendar() {
    setState(() {
      kalender = SholatService.fetchMonthlySchedule(
        city: cityController.text.trim(),
        year: _focusedMonth.year,
        month: _focusedMonth.month,
      );
      _monthData = null;
    });
  }

  Map<String, String>? _getPrayerForDay(int day) {
    if (_monthData == null) return null;
    if (day < 1 || day > _monthData!.length) return null;
    final item = _monthData![day - 1];
    if (item == null || item is! Map) return null;
    final timings = item['timings'];
    if (timings == null) return null;
    String fmt(dynamic t) {
      if (t == null) return "--:--";
      final s = t.toString();
      return s.contains(":") ? s.split(" ")[0] : "--:--";
    }
    return {
      'Subuh': fmt(timings['Fajr']),
      'Dzuhur': fmt(timings['Dhuhr']),
      'Ashar': fmt(timings['Asr']),
      'Maghrib': fmt(timings['Maghrib']),
      'Isya': fmt(timings['Isha']),
    };
  }

  String _getUpcomingPrayer(Map<String, String> times) {
    final now = TimeOfDay.now();
    final nowMin = now.hour * 60 + now.minute;
    for (final entry in times.entries) {
      final parts = entry.value.split(":");
      if (parts.length < 2) continue;
      final h = int.tryParse(parts[0]) ?? 0;
      final m = int.tryParse(parts[1]) ?? 0;
      if ((h * 60 + m) > nowMin) return entry.key;
    }
    return times.keys.first;
  }

  HijriCalendar _toHijri(DateTime date) => HijriCalendar.fromDate(date);

  String _hijriMonthName(int month, bool isEng) {
    const hijriMonths = [
      "Muharram", "Safar", "Rabi'ul Awal", "Rabi'ul Akhir",
      "Jumadil Awal", "Jumadil Akhir", "Rajab", "Sya'ban",
      "Ramadhan", "Syawal", "Dzulqa'dah", "Dzulhijjah"
    ];
    if (month < 1 || month > 12) return "";
    return hijriMonths[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final bool isEng = context.watch<LanguageProvider>().isEnglish;
    final bool isDarkMode = context.watch<ThemeProvider>().isDarkMode;
    final today = DateTime.now();

    // Warna dinamis berdasarkan tema
    final Color bg = isDarkMode ? const Color(0xFF0F120F) : const Color(0xFFF5F5F5);
    final Color cardColor = isDarkMode ? const Color(0xFF1A1D1A) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF0F120F);
    final Color subTextColor = isDarkMode ? Colors.white38 : Colors.black45;
    final Color appBarBg = isDarkMode ? const Color(0xFF0F120F) : Colors.white;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: appBarBg,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          isEng ? "Prayer Schedule" : "Jadwal Sholat",
          style: GoogleFonts.plusJakartaSans(
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: kalender,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: green));
          }
          if (snapshot.hasData) {
            _monthData = snapshot.data;
          }

          final selectedPrayers = _getPrayerForDay(_selectedDate.day);
          final upcomingName = (selectedPrayers != null &&
                  _selectedDate.day == today.day &&
                  _selectedDate.month == today.month)
              ? _getUpcomingPrayer(selectedPrayers)
              : null;

          final hijriSelected = _toHijri(_selectedDate);

          // ✅ SEMUA KONTEN DALAM SATU SingleChildScrollView AGAR BISA SCROLL
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              children: [
                // === SEARCH KOTA ===
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: cityController,
                    onSubmitted: (_) => loadCalendar(),
                    style: TextStyle(color: textColor),
                    decoration: InputDecoration(
                      hintText: isEng ? "Search city..." : "Cari kota...",
                      hintStyle: TextStyle(color: subTextColor),
                      prefixIcon: const Icon(Icons.search, color: green),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.send, color: green, size: 18),
                        onPressed: loadCalendar,
                      ),
                      filled: true,
                      fillColor: cardColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // === HEADER BULAN + HIJRI ===
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left, color: green),
                        onPressed: () {
                          setState(() {
                            _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
                            _selectedDate = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
                          });
                          loadCalendar();
                        },
                      ),
                      Column(children: [
                        Text(
                          isEng
                              ? DateFormat('MMMM yyyy').format(_focusedMonth)
                              : DateFormat('MMMM yyyy', 'id_ID').format(_focusedMonth),
                          style: GoogleFonts.plusJakartaSans(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          () {
                            final h = _toHijri(DateTime(_focusedMonth.year, _focusedMonth.month, 15));
                            return "${_hijriMonthName(h.hMonth, isEng)} ${h.hYear} H";
                          }(),
                          style: const TextStyle(color: green, fontSize: 11),
                        ),
                      ]),
                      IconButton(
                        icon: const Icon(Icons.chevron_right, color: green),
                        onPressed: () {
                          setState(() {
                            _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
                            _selectedDate = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
                          });
                          loadCalendar();
                        },
                      ),
                    ],
                  ),
                ),

                // === HEADER HARI ===
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: (isEng
                            ? ["S", "M", "T", "W", "T", "F", "S"]
                            : ["S", "S", "R", "K", "J", "S", "A"])
                        .asMap()
                        .entries
                        .map((e) => SizedBox(
                              width: 36,
                              child: Center(
                                child: Text(
                                  e.value,
                                  style: TextStyle(
                                    color: (e.key == 0 || e.key == 6)
                                        ? Colors.red.shade300
                                        : subTextColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 6),

                // === GRID KALENDER ===
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildCalendarGrid(today, isEng),
                ),

                const SizedBox(height: 12),
                const Divider(color: Colors.white10, height: 1),
                const SizedBox(height: 10),

                // === INFO TANGGAL TERPILIH ===
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [darkGreen, Color(0xFF133A2B)]),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, color: green, size: 16),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEng
                                  ? DateFormat('EEEE, d MMMM yyyy').format(_selectedDate)
                                  : DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(_selectedDate),
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              "${hijriSelected.hDay} ${_hijriMonthName(hijriSelected.hMonth, isEng)} ${hijriSelected.hYear} H",
                              style: const TextStyle(color: green, fontSize: 11),
                            ),
                          ],
                        ),
                        if (upcomingName != null) ...[
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: green.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              "▶ $upcomingName",
                              style: const TextStyle(
                                  color: green,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // === WAKTU SHALAT ===
                selectedPrayers == null
                    ? const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator(color: green)),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: selectedPrayers.entries.map((e) {
                            final bool isUpcoming = e.key == upcomingName;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 14),
                              decoration: BoxDecoration(
                                color: isUpcoming ? darkGreen : cardColor,
                                borderRadius: BorderRadius.circular(14),
                                border: isUpcoming
                                    ? Border.all(color: green, width: 1.5)
                                    : null,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _prayerIcon(e.key),
                                    color: isUpcoming ? green : subTextColor,
                                    size: 22,
                                  ),
                                  const SizedBox(width: 14),
                                  Text(
                                    isEng ? _prayerNameEng(e.key) : e.key,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: isUpcoming ? green : textColor,
                                      fontWeight: isUpcoming
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    e.value,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: isUpcoming ? green : textColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  if (isUpcoming) ...[
                                    const SizedBox(width: 10),
                                    const Icon(Icons.notifications_active,
                                        color: green, size: 16),
                                  ]
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCalendarGrid(DateTime today, bool isEng) {
    final firstDay = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final daysInMonth =
        DateUtils.getDaysInMonth(_focusedMonth.year, _focusedMonth.month);
    int startOffset = firstDay.weekday % 7;

    final List<Widget> cells = [];
    for (int i = 0; i < startOffset; i++) {
      cells.add(const SizedBox(width: 36, height: 36));
    }
    for (int d = 1; d <= daysInMonth; d++) {
      final date = DateTime(_focusedMonth.year, _focusedMonth.month, d);
      final bool isToday = date.year == today.year &&
          date.month == today.month &&
          date.day == today.day;
      final bool isSelected = date.year == _selectedDate.year &&
          date.month == _selectedDate.month &&
          date.day == _selectedDate.day;
      final bool isWeekend = date.weekday == DateTime.sunday ||
          date.weekday == DateTime.saturday;

      cells.add(GestureDetector(
        onTap: () => setState(() => _selectedDate = date),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: isSelected
                ? green
                : isToday
                    ? green.withOpacity(0.2)
                    : Colors.transparent,
            shape: BoxShape.circle,
            border: isToday && !isSelected
                ? Border.all(color: green, width: 1.5)
                : null,
          ),
          child: Center(
            child: Text(
              "$d",
              style: TextStyle(
                color: isSelected
                    ? Colors.black
                    : isWeekend
                        ? Colors.red.shade300
                        : Colors.white,
                fontWeight: isSelected || isToday
                    ? FontWeight.bold
                    : FontWeight.normal,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ));
    }

    final List<Widget> rows = [];
    for (int i = 0; i < cells.length; i += 7) {
      final rowCells = cells.sublist(
          i, (i + 7) > cells.length ? cells.length : i + 7);
      while (rowCells.length < 7) {
        rowCells.add(const SizedBox(width: 36, height: 36));
      }
      rows.add(Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: rowCells,
      ));
      if (i + 7 < cells.length) rows.add(const SizedBox(height: 4));
    }

    return Column(children: rows);
  }

  IconData _prayerIcon(String name) {
    switch (name) {
      case 'Subuh': return Icons.wb_twilight;
      case 'Dzuhur': return Icons.wb_sunny;
      case 'Ashar': return Icons.cloud;
      case 'Maghrib': return Icons.wb_twighlight;
      case 'Isya': return Icons.nightlight_round;
      default: return Icons.access_time;
    }
  }

  String _prayerNameEng(String name) {
    switch (name) {
      case 'Subuh': return 'Fajr';
      case 'Dzuhur': return 'Dhuhr';
      case 'Ashar': return 'Asr';
      case 'Maghrib': return 'Maghrib';
      case 'Isya': return 'Isha';
      default: return name;
    }
  }
}