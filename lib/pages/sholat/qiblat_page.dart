import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import 'qiblat_mobile.dart' if (dart.library.html) 'qiblat_web.dart';

class QiblatPage extends StatelessWidget {
  const QiblatPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = context.watch<ThemeProvider>().isDarkMode;
    final Color bg = isDarkMode ? const Color(0xFF0F120F) : const Color(0xFFF5F5F5);
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF0F120F);

    if (kIsWeb) {
      return Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          title: Text(
            "Arah Kiblat",
            style: GoogleFonts.plusJakartaSans(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: bg,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.explore_off, size: 80, color: textColor.withOpacity(0.3)),
              const SizedBox(height: 20),
              Text(
                "Fitur Kiblat hanya tersedia\ndi aplikasi mobile",
                textAlign: TextAlign.center,
                style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    return const QiblatMobilePage();
  }
}