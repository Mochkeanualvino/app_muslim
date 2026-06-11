import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';

class QiblatMobilePage extends StatefulWidget {
  const QiblatMobilePage({super.key});

  @override
  State<QiblatMobilePage> createState() => _QiblatMobilePageState();
}

class _QiblatMobilePageState extends State<QiblatMobilePage> {
  bool _hasPermission = false;

  @override
  void initState() {
    super.initState();
    _checkLocationStatus();
  }

  Future<void> _checkLocationStatus() async {
    final locationStatus = await FlutterQiblah.checkLocationStatus();
    if (locationStatus.enabled && locationStatus.status == LocationPermission.denied) {
      await FlutterQiblah.requestPermissions();
    }
    setState(() {
      _hasPermission = locationStatus.status == LocationPermission.always ||
          locationStatus.status == LocationPermission.whileInUse;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = context.watch<ThemeProvider>().isDarkMode;
    final Color bg = isDarkMode ? const Color(0xFF0F120F) : const Color(0xFFF5F5F5);
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF0F120F);
    final Color headerBg = isDarkMode ? const Color(0xFF0F120F) : const Color(0xFF1FAF74);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text("Arah Kiblat",
            style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: headerBg,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder(
        future: FlutterQiblah.androidDeviceSensorSupport(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF2ECC71)));
          }
          if (snapshot.hasError || snapshot.data != true) {
            return Center(
                child: Text("Sensor tidak didukung",
                    style: TextStyle(color: textColor)));
          }
          return _hasPermission
              ? QiblahCompassWidget(isDarkMode: isDarkMode)
              : _permissionErrorView(textColor);
        },
      ),
    );
  }

  Widget _permissionErrorView(Color textColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.location_off_rounded, size: 80, color: Colors.redAccent),
          const SizedBox(height: 20),
          Text("Izin Lokasi Diperlukan",
              style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: _checkLocationStatus,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2ECC71)),
            child: const Text("Aktifkan Lokasi"),
          )
        ],
      ),
    );
  }
}

class QiblahCompassWidget extends StatelessWidget {
  final bool isDarkMode;
  const QiblahCompassWidget({super.key, required this.isDarkMode});

  @override
  Widget build(BuildContext context) {
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF0F120F);

    return StreamBuilder(
      stream: FlutterQiblah.qiblahStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF2ECC71)));
        }
        final qiblahDirection = snapshot.data!;
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("${qiblahDirection.direction.toStringAsFixed(0)}°",
                style: GoogleFonts.plusJakartaSans(
                    color: textColor, fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text("Putar ponsel hingga jarum tepat ke Ka'bah",
                style: TextStyle(color: textColor.withOpacity(0.5))),
            const SizedBox(height: 50),
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Transform.rotate(
                    angle: (qiblahDirection.direction * (math.pi / 180) * -1),
                    child: Icon(Icons.explore_outlined,
                        size: 250, color: isDarkMode ? Colors.white24 : Colors.black12),
                  ),
                  Transform.rotate(
                    angle: (qiblahDirection.qiblah * (math.pi / 180) * -1),
                    child: const Icon(Icons.navigation_rounded,
                        size: 80, color: Color(0xFF2ECC71)),
                  ),
                  const Icon(Icons.mosque_rounded, size: 40, color: Colors.amber),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}