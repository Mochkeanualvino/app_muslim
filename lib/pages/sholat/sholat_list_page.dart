import 'package:flutter/material.dart';
import '../../services/sholat_service.dart';
import '../../data/kota_indonesia.dart';

class ShalatListPage extends StatefulWidget {
  const ShalatListPage({super.key});

  @override
  State<ShalatListPage> createState() => _ShalatListPageState();
}

class _ShalatListPageState extends State<ShalatListPage> {
  dynamic selectedCity;
  late Future<List<dynamic>> jadwal;
  final DateTime now = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Inisialisasi dengan kota pertama di list (contoh: Cianjur)
    if (KotaIndonesia.list.isNotEmpty) {
      selectedCity = KotaIndonesia.list.first["id"];
    }
    _loadData();
  }

  void _loadData() {
    setState(() {
      jadwal = SholatService.fetchMonthlySchedule(
        city: KotaIndonesia.getCityName(selectedCity),
        year: now.year,
        month: now.month,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      body: FutureBuilder<List<dynamic>>(
        future: jadwal,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data ?? [];
          final todayData = data.isNotEmpty ? data[now.day - 1] : null;
          final timings = todayData != null ? todayData["timings"] : null;

          return Column(
            children: [
              // --- HEADER GRADIENT (SESUAI GAMBAR) ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(top: 50, bottom: 40, left: 20, right: 20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF0D6759), Color(0xFF1E8675)],
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Column(
                          children: [
                            Text(
                              KotaIndonesia.getCityName(selectedCity).toUpperCase(),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                            Text(
                              todayData != null ? todayData['date']['readable'] : "",
                              style: const TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                        const SizedBox(width: 40), // Spacer agar judul tetap tengah
                      ],
                    ),
                    const SizedBox(height: 30),
                    const Text("MENJELANG SUBUH", 
                      style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 12)),
                    Text(
                      timings != null ? timings['Fajr'].split(" ")[0] : "--:--",
                      style: const TextStyle(color: Colors.white, fontSize: 64, fontWeight: FontWeight.w300),
                    ),
                    const Text("- 06:57:42 lagi", style: TextStyle(color: Colors.white70, fontSize: 14)),
                  ],
                ),
              ),

              // --- PILIH KOTA (INPUT SEMUA KOTA) ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                child: DropdownButtonFormField<dynamic>(
                  isExpanded: true,
                  value: selectedCity,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 15),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    filled: true,
                    fillColor: Colors.white,
                    labelText: "Cari Kota di Indonesia",
                  ),
                  items: KotaIndonesia.list.map((kota) {
                    return DropdownMenuItem(
                      value: kota["id"],
                      child: Text(kota["nama"]),
                    );
                  }).toList(),
                  onChanged: (val) {
                    selectedCity = val;
                    _loadData();
                  },
                ),
              ),

              // --- LIST JADWAL (CARD PUTIH) ---
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: timings == null 
                  ? const Center(child: Text("Data tidak tersedia"))
                  : ListView(
                    children: [
                      _buildSholatRow("Subuh", timings['Fajr'], Icons.wb_twilight, true),
                      _buildSholatRow("Dzuhur", timings['Dhuhr'], Icons.wb_sunny_outlined, false),
                      _buildSholatRow("Ashar", timings['Asr'], Icons.wb_cloudy_outlined, false),
                      _buildSholatRow("Maghrib", timings['Maghrib'], Icons.wb_twilight_outlined, false),
                      _buildSholatRow("Isya", timings['Isha'], Icons.nightlight_round_outlined, false),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text("Pembaruan otomatis sesuai wilayah anda", 
                  style: TextStyle(color: Colors.grey, fontSize: 11)),
              )
            ],
          );
        },
      ),
    );
  }

  Widget _buildSholatRow(String name, String time, IconData icon, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFF1F8F7) : Colors.transparent,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(icon, color: isActive ? const Color(0xFF0D6759) : Colors.grey, size: 28),
          const SizedBox(width: 20),
          Text(name, style: TextStyle(
            fontSize: 18, 
            fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
            color: isActive ? const Color(0xFF0D6759) : Colors.black87
          )),
          const Spacer(),
          Text(time.split(" ")[0], style: TextStyle(
            fontSize: 18, 
            fontWeight: FontWeight.bold,
            color: isActive ? const Color(0xFF0D6759) : Colors.black87
          )),
          const SizedBox(width: 10),
          if (isActive) const Icon(Icons.notifications_active, color: Color(0xFF1E8675), size: 20),
        ],
      ),
    );
  }
}