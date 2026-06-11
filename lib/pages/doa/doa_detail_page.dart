import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';

class DoaDetailPage extends StatelessWidget {
  final dynamic doa;
  const DoaDetailPage({super.key, required this.doa});

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF2ECC71);
    final bool isDarkMode = context.watch<ThemeProvider>().isDarkMode;
    
    final Color bg = isDarkMode ? const Color(0xFF0F120F) : const Color(0xFFF5F5F5);
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF0F120F);
    final Color cardColor = isDarkMode ? const Color(0xFF1A1D1A) : Colors.white;
    final Color subTextColor = isDarkMode ? Colors.white70 : Colors.black87;
    final Color iconColor = isDarkMode ? Colors.white54 : Colors.black54;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: textColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          doa['doa'] ?? 'Detail Doa',
          style: GoogleFonts.plusJakartaSans(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy, color: primaryGreen),
            onPressed: () {
              Clipboard.setData(ClipboardData(
                text: "${doa['doa']}\n\n${doa['ayat']}\n\nArtinya: ${doa['artinya']}"
              ));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Doa berhasil disalin")),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            Text(
              doa['doa'] ?? '',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22, 
                fontWeight: FontWeight.bold, 
                color: textColor
              ),
            ),
            const SizedBox(height: 40),
            // Card untuk Ayat Arab
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: primaryGreen.withOpacity(0.2)),
                boxShadow: isDarkMode ? null : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Column(
                children: [
                  Text(
                    doa['ayat'] ?? '',
                    textAlign: TextAlign.right,
                    style: GoogleFonts.amiri(
                      fontSize: 28, 
                      height: 2.2, 
                      color: textColor,
                      fontWeight: FontWeight.bold
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    doa['latin'] ?? '',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      color: primaryGreen, 
                      fontStyle: FontStyle.italic,
                      fontSize: 15
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            // Artinya
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.translate, color: primaryGreen, size: 20),
                    const SizedBox(width: 10),
                    Text("Artinya", style: TextStyle(color: iconColor, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  doa['artinya'] ?? '',
                  style: GoogleFonts.plusJakartaSans(
                    color: subTextColor, 
                    fontSize: 16, 
                    height: 1.6
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}