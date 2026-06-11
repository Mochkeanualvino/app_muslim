import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'package:provider/provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/theme_provider.dart';

class CeramahPage extends StatefulWidget {
  const CeramahPage({super.key});

  @override
  State<CeramahPage> createState() => _CeramahPageState();
}

class _CeramahPageState extends State<CeramahPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, String>> _allCeramah = [
    {"title": "Cara Mengatasi Krisis Dalam Negeri", "titleEng": "How to Overcome Domestic Crises", "ustadz": "Ustadz Adi Hidayat", "videoId": "T782AxdPwGk", "kategori": "UAH"},
    {"title": "Hikmah Menunaikan Shalat", "titleEng": "The Wisdom of Performing Prayer", "ustadz": "Ustadz Adi Hidayat", "videoId": "KEhaQAKB784", "kategori": "UAH"},
    {"title": "Amalan & Keutamaan Hari Tasyrik", "titleEng": "Deeds & Virtues of Tasyrik Days", "ustadz": "Ustadz Adi Hidayat", "videoId": "GlH04MmbRKM", "kategori": "UAH"},
    {"title": "Khutbah Idul Adha 1447 H", "titleEng": "Sermon of Eid Al-Adha 1447 H", "ustadz": "Ustadz Adi Hidayat", "videoId": "TN3UCVn1UWE", "kategori": "UAH"},
    {"title": "Memahami Konsep Islam, Iman dan Ihsan", "titleEng": "Understanding the Concepts of Islam, Iman, & Ihsan", "ustadz": "Ustadz Adi Hidayat", "videoId": "eIjngzAzaXs", "kategori": "UAH"},
    {"title": "Perempuan Dalam Islam: Sayyidah Maryam", "titleEng": "Women in Islam: Sayyidah Maryam", "ustadz": "Ustadz Adi Hidayat", "videoId": "_zaiCC6aYKY", "kategori": "UAH"},
    {"title": "Tanda Taubat Diterima Allah", "titleEng": "Signs that Repentance is Accepted by Allah", "ustadz": "Ustadz Adi Hidayat", "videoId": "7BPHwwRnNKY", "kategori": "UAH"},
    {"title": "I'm On My Way (Ungkapan Harapan)", "titleEng": "I'm On My Way (Expression of Hope)", "ustadz": "Ustadz Hanan Attaki", "videoId": "VVD3SACBaes", "kategori": "UHA"},
    {"title": "Main di PesanTrend", "titleEng": "Playing at PesanTrend", "ustadz": "Ustadz Hanan Attaki", "videoId": "zDKjZYao6k0", "kategori": "UHA"},
    {"title": "Diam, Biar Allah Selesaikan Semuanya", "titleEng": "Be Silent, Let Allah Solve Everything", "ustadz": "Ustadz Hanan Attaki", "videoId": "sPNz_-HhZ1U", "kategori": "UHA"},
    {"title": "Kenapa Aku Tidak Bahagia?", "titleEng": "Why Am I Not Happy?", "ustadz": "Ustadz Hanan Attaki", "videoId": "RHjduXhUCzs", "kategori": "UHA"},
    {"title": "Tips Menghilangkan Lelah Kehidupan Dunia", "titleEng": "Tips to Relieve Worldly Weariness", "ustadz": "Ustadz Hanan Attaki", "videoId": "DcGjw_tVfFE", "kategori": "UHA"},
    {"title": "Istighfar Adalah Jalan Keluar Semua Masalah", "titleEng": "Seeking Forgiveness is the Way Out", "ustadz": "Ustadz Hanan Attaki", "videoId": "ERMUbZZNs3s", "kategori": "UHA"},
    {"title": "Bijak Dalam Memilih Teman", "titleEng": "Wise in Choosing Friends", "ustadz": "Ustadz Khalid Basalamah", "videoId": "8LQVTKIu76o", "kategori": "UKB"},
    {"title": "Usaha Haram Aja Susah Apalagi Halal", "titleEng": "Haram Effort is Hard, Let Alone Halal", "ustadz": "Ustadz Khalid Basalamah", "videoId": "ouFiHKZ5CHo", "kategori": "UKB"},
    {"title": "Makna Al-Ihsan", "titleEng": "The Meaning of Al-Ihsan", "ustadz": "Ustadz Khalid Basalamah", "videoId": "DON0ySTiLCU", "kategori": "UKB"},
    {"title": "Bekerja Jauh Dari Orang Tua, Apakah Berdosa?", "titleEng": "Working Far From Parents, Is It a Sin?", "ustadz": "Ustadz Khalid Basalamah", "videoId": "o3Q96ANSr0Q", "kategori": "UKB"},
    {"title": "Pasangan Selingkuh Lagi", "titleEng": "Spouse Cheating Again", "ustadz": "Ustadz Khalid Basalamah", "videoId": "_AVRTsBjdTU", "kategori": "UKB"},
    {"title": "Tabligh Akbar Sorong Papua Barat", "titleEng": "Sorong West Papua Grand Tabligh", "ustadz": "Ustadz Abdul Somad", "videoId": "1-gbaycryQ4", "kategori": "UAS"},
    {"title": "Silaturrahmi PASMAR 3", "titleEng": "PASMAR 3 Gathering", "ustadz": "Ustadz Abdul Somad", "videoId": "C3VmuPrZQ4s", "kategori": "UAS"},
    {"title": "Khutbah Jum'at di Sorong", "titleEng": "Friday Sermon in Sorong", "ustadz": "Ustadz Abdul Somad", "videoId": "eVg008mr-7g", "kategori": "UAS"},
    {"title": "Kerja Keras Tapi Rezeki Gitu-Gitu Aja?", "titleEng": "Working Hard but Sustenance Stagnates?", "ustadz": "Ustadz Abdul Somad", "videoId": "0-p3U_ePTxQ", "kategori": "UAS"},
    {"title": "Sahabat Sejati Memberi Manfaat", "titleEng": "True Friends Give Benefits", "ustadz": "Buya Yahya", "videoId": "vyQr__h0mb4", "kategori": "Buya"},
    {"title": "Nafkah Halal & Do'a", "titleEng": "Halal Sustenance & Prayer", "ustadz": "Buya Yahya", "videoId": "e_5AUiWySO4", "kategori": "Buya"},
    {"title": "Memilihkan Teman untuk Anak", "titleEng": "Choosing Friends for Children", "ustadz": "Buya Yahya", "videoId": "ptaixrJ9Xgw", "kategori": "Buya"},
    {"title": "Memahami Bahasa Cinta Pasangan", "titleEng": "Understanding Spouse's Love Language", "ustadz": "Buya Yahya", "videoId": "DeDoK2PGld0", "kategori": "Buya"},
  ];

  final List<String> _tabs = ["Semua", "UAH", "UHA", "UKB", "UAS", "Buya"];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Map<String, String>> _getFilteredList(String kategori) {
    if (kategori == "Semua") return _allCeramah;
    return _allCeramah.where((c) => c["kategori"] == kategori).toList();
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF2ECC71);
    final bool isDarkMode = context.watch<ThemeProvider>().isDarkMode;
    final bool isEng = context.watch<LanguageProvider>().isEnglish;
    final Color bg = isDarkMode ? const Color(0xFF0F120F) : const Color(0xFFF5F5F5);
    final Color cardBg = isDarkMode ? const Color(0xFF1A1D1A) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF0F120F);
    final Color subTextColor = isDarkMode ? Colors.white54 : Colors.black54;
    final Color headerBg = isDarkMode ? const Color(0xFF0B2D20) : const Color(0xFF1FAF74);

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
          isEng ? "Lectures" : "Ceramah",
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 18,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: primaryGreen,
          labelColor: primaryGreen,
          unselectedLabelColor: Colors.white54,
          indicatorWeight: 3,
          labelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
          tabs: _tabs.map((t) {
            String label = t;
            if (t == "Semua" && isEng) label = "All";
            return Tab(text: label);
          }).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _tabs.map((tab) {
          final list = _getFilteredList(tab);
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final item = list[i];
              final thumb = "https://img.youtube.com/vi/${item['videoId']}/mqdefault.jpg";
              final String titleText = (isEng && item['titleEng'] != null)
                  ? item['titleEng']!
                  : item['title']!;

              return Container(
                margin: const EdgeInsets.only(bottom: 25),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => VideoPlayerPage(
                            videoId: item['videoId']!,
                            title: titleText,
                            ustadz: item['ustadz']!,
                          ),
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(20)),
                            child: Image.network(
                              thumb,
                              height: 200,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Container(
                                  height: 200,
                                  width: double.infinity,
                                  color: const Color(0xFF0B2D20),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      value: loadingProgress.expectedTotalBytes != null
                                          ? loadingProgress.cumulativeBytesLoaded /
                                              loadingProgress.expectedTotalBytes!
                                          : null,
                                      color: primaryGreen,
                                      strokeWidth: 2.5,
                                    ),
                                  ),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  height: 200,
                                  width: double.infinity,
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [Color(0xFF0B2D20), Color(0xFF133A2B)],
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.video_library,
                                          color: primaryGreen, size: 45),
                                      const SizedBox(height: 8),
                                      Text(
                                        titleText,
                                        style: const TextStyle(
                                            color: Colors.white54, fontSize: 12),
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          Container(
                            height: 200,
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.3),
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(20)),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: primaryGreen.withOpacity(0.8),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.play_arrow_rounded,
                                color: Colors.white, size: 40),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: primaryGreen.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.person,
                                color: primaryGreen, size: 20),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  titleText,
                                  style: GoogleFonts.plusJakartaSans(
                                    color: textColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item['ustadz']!,
                                  style: TextStyle(
                                      color: subTextColor, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }
}

class VideoPlayerPage extends StatefulWidget {
  final String videoId;
  final String title;
  final String ustadz;

  const VideoPlayerPage({
    super.key,
    required this.videoId,
    required this.title,
    required this.ustadz,
  });

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        mute: false,
      ),
    );
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = context.watch<ThemeProvider>().isDarkMode;
    final bool isEng = context.watch<LanguageProvider>().isEnglish;
    final Color bg = isDarkMode ? const Color(0xFF0F120F) : const Color(0xFFF5F5F5);
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF0F120F);
    final Color subTextColor = isDarkMode ? Colors.white38 : Colors.black45;

    return YoutubePlayerScaffold(
      controller: _controller,
      builder: (context, player) {
        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
            backgroundColor: isDarkMode ? Colors.black : const Color(0xFF1FAF74),
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new,
                  color: Colors.white, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              widget.title,
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: player),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2ECC71).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isEng ? "Islamic Study" : "Kajian Islam",
                          style: const TextStyle(
                            color: Color(0xFF2ECC71),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        widget.title,
                        style: GoogleFonts.plusJakartaSans(
                          color: textColor,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: isDarkMode
                                ? const Color(0xFF1A1D1A)
                                : Colors.grey.shade200,
                            child: const Icon(Icons.person,
                                color: Color(0xFF2ECC71)),
                          ),
                          const SizedBox(width: 15),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.ustadz,
                                style: TextStyle(
                                  color: textColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                isEng ? "Preacher" : "Pendakwah",
                                style: TextStyle(
                                    color: subTextColor, fontSize: 12),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      const Divider(color: Colors.white10),
                      const SizedBox(height: 15),
                      Text(
                        isEng ? "Notes:" : "Catatan:",
                        style: TextStyle(
                            color: textColor.withOpacity(0.7),
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isEng
                            ? "This video is streamed directly from YouTube using the official API."
                            : "Video ini diputar langsung dari YouTube menggunakan API resmi.",
                        style: TextStyle(
                            color: subTextColor, height: 1.5, fontSize: 13),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}