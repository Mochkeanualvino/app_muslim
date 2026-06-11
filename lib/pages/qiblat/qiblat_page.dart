import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';

class QiblatPage extends StatefulWidget {
  const QiblatPage({super.key});

  @override
  State<QiblatPage> createState() => _QiblatPageState();
}

class _QiblatPageState extends State<QiblatPage> {
  bool _hasPermission = false;
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    if (kIsWeb) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Fitur Kiblat tidak didukung di Web.\nGunakan aplikasi mobile untuk fitur ini.';
      });
      return;
    }

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Layanan lokasi tidak aktif.\nAktifkan GPS untuk menentukan arah kiblat.';
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _isLoading = false;
            _errorMessage = 'Izin lokasi ditolak.\nBerikan izin lokasi untuk fitur kiblat.';
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Izin lokasi ditolak permanen.\nBuka pengaturan untuk mengaktifkan.';
        });
        return;
      }

      setState(() {
        _hasPermission = true;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Gagal memeriksa izin lokasi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF1FAF74);
    final bool isDarkMode = context.watch<ThemeProvider>().isDarkMode;
    final Color bg = isDarkMode ? const Color(0xFF0F120F) : const Color(0xFFF5F5F5);
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF0F120F);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: textColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Arah Kiblat",
          style: GoogleFonts.plusJakartaSans(
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryGreen))
          : !_hasPermission
              ? _buildPermissionError(primaryGreen)
              : _buildQiblatCompass(primaryGreen),
    );
  }

  Widget _buildPermissionError(Color primaryGreen) {
    final bool isDarkMode = context.watch<ThemeProvider>().isDarkMode;
    final Color cardColor = isDarkMode ? const Color(0xFF1A1D1A) : Colors.white;
    final Color iconColor = isDarkMode ? Colors.white24 : Colors.black26;
    final Color subTextColor = isDarkMode ? Colors.white54 : Colors.black54;
    final Color btnBgColor = isDarkMode ? const Color(0xFF0B2D20) : primaryGreen.withOpacity(0.1);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cardColor,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.location_off, color: iconColor, size: 60),
            ),
            const SizedBox(height: 24),
            Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(color: subTextColor, fontSize: 14, height: 1.6),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _checkPermission,
              icon: const Icon(Icons.refresh),
              label: const Text("Coba Lagi"),
              style: ElevatedButton.styleFrom(
                backgroundColor: btnBgColor,
                foregroundColor: primaryGreen,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQiblatCompass(Color primaryGreen) {
    final bool isDarkMode = context.watch<ThemeProvider>().isDarkMode;
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF0F120F);
    final Color subTextColor = isDarkMode ? Colors.white54 : Colors.black54;
    final Color cardColor = isDarkMode ? const Color(0xFF1A1D1A) : Colors.white;
    final Color compassRingColor = isDarkMode ? const Color(0xFF1A1D1A) : Colors.white;
    final Color tickMajorColor = isDarkMode ? Colors.white.withOpacity(0.5) : Colors.black.withOpacity(0.3);
    final Color tickMinorColor = isDarkMode ? Colors.white.withOpacity(0.15) : Colors.black.withOpacity(0.1);

    if (kIsWeb) {
      return Center(
        child: Text(
          "Fitur Kompas Kiblat tidak tersedia di Web.",
          style: GoogleFonts.plusJakartaSans(color: subTextColor),
        ),
      );
    }

    return StreamBuilder<QiblahDirection>(
      stream: FlutterQiblah.qiblahStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF1FAF74)));
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, color: isDarkMode ? Colors.white24 : Colors.black26, size: 60),
                const SizedBox(height: 16),
                Text(
                  "Gagal mendapatkan arah kiblat.\nPastikan sensor kompas tersedia.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(color: subTextColor, fontSize: 14),
                ),
              ],
            ),
          );
        }

        final qiblahDirection = snapshot.data!;
        final qiblahAngle = qiblahDirection.qiblah;
        final direction = qiblahDirection.direction;

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              children: [
                const SizedBox(height: 20),

                // Info Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [primaryGreen.withOpacity(0.15), primaryGreen.withOpacity(0.05)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.mosque, color: Color(0xFF1FAF74), size: 28),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Ka'bah - Makkah",
                                style: GoogleFonts.plusJakartaSans(
                                    color: textColor, fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text(
                              "Arahkan panah hijau ke arah kiblat",
                              style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Compass
                SizedBox(
                  width: 280,
                  height: 280,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer ring
                      Container(
                        width: 280,
                        height: 280,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: compassRingColor,
                          border: Border.all(color: primaryGreen.withOpacity(0.2), width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: primaryGreen.withOpacity(0.08),
                              blurRadius: 30,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                      ),

                      // Compass rose (rotates with device)
                      Transform.rotate(
                        angle: -direction * (math.pi / 180),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // N S E W labels
                            ..._buildDirectionLabels(isDarkMode),
                            // Degree ticks
                            ...List.generate(72, (i) {
                              final isMajor = i % 9 == 0;
                              return Transform.rotate(
                                angle: i * 5 * math.pi / 180,
                                child: Align(
                                  alignment: Alignment.topCenter,
                                  child: Container(
                                    margin: const EdgeInsets.only(top: 12),
                                    width: isMajor ? 2 : 1,
                                    height: isMajor ? 14 : 8,
                                    color: isMajor ? tickMajorColor : tickMinorColor,
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),

                      // Qiblah arrow (points to Qiblah)
                      Transform.rotate(
                        angle: qiblahAngle * (math.pi / 180) * -1,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.navigation, color: primaryGreen, size: 50),
                            const SizedBox(height: 4),
                            Text("KIBLAT",
                                style: GoogleFonts.plusJakartaSans(
                                    color: primaryGreen,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2)),
                          ],
                        ),
                      ),

                      // Center dot
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: primaryGreen,
                          boxShadow: [
                            BoxShadow(
                              color: primaryGreen.withOpacity(0.5),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Degree info
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.explore, color: Color(0xFF1FAF74), size: 20),
                      const SizedBox(width: 12),
                      Text(
                        "${qiblahAngle.toStringAsFixed(1)}° dari Utara",
                        style: GoogleFonts.plusJakartaSans(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  "Letakkan perangkat di permukaan datar\nuntuk hasil yang lebih akurat",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 12, height: 1.5),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildDirectionLabels(bool isDarkMode) {
    final labels = [
      {'text': 'U', 'angle': 0.0, 'color': const Color(0xFFFF5C5C)},
      {'text': 'T', 'angle': math.pi / 2, 'color': isDarkMode ? Colors.white54 : Colors.black54},
      {'text': 'S', 'angle': math.pi, 'color': isDarkMode ? Colors.white54 : Colors.black54},
      {'text': 'B', 'angle': 3 * math.pi / 2, 'color': isDarkMode ? Colors.white54 : Colors.black54},
    ];

    return labels.map((label) {
      return Transform.rotate(
        angle: label['angle'] as double,
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 30),
            child: Transform.rotate(
              angle: -(label['angle'] as double),
              child: Text(
                label['text'] as String,
                style: GoogleFonts.plusJakartaSans(
                  color: label['color'] as Color,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ),
      );
    }).toList();
  }
}
