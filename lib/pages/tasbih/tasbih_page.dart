import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';

class TasbihPage extends StatefulWidget {
  const TasbihPage({super.key});

  @override
  State<TasbihPage> createState() => _TasbihPageState();
}

class _TasbihPageState extends State<TasbihPage> with SingleTickerProviderStateMixin {
  int _count = 0;
  int _totalCount = 0;
  int _targetCount = 33;
  int _currentDzikirIndex = 0;
  bool _vibrationEnabled = true;

  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  final List<Map<String, dynamic>> _dzikirList = [
    {'arabic': 'سُبْحَانَ اللّٰهِ', 'latin': 'Subhanallah', 'arti': 'Maha Suci Allah', 'target': 33},
    {'arabic': 'اَلْحَمْدُ لِلّٰهِ', 'latin': 'Alhamdulillah', 'arti': 'Segala Puji Bagi Allah', 'target': 33},
    {'arabic': 'اللّٰهُ أَكْبَرُ', 'latin': 'Allahu Akbar', 'arti': 'Allah Maha Besar', 'target': 34},
    {'arabic': 'لَا إِلٰهَ إِلَّا اللّٰهُ', 'latin': 'Laa Ilaaha Illallah', 'arti': 'Tiada Tuhan Selain Allah', 'target': 100},
    {'arabic': 'أَسْتَغْفِرُ اللّٰهَ', 'latin': 'Astaghfirullah', 'arti': 'Aku Mohon Ampun kepada Allah', 'target': 100},
    {'arabic': 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللّٰهِ', 'latin': 'Laa Hawla wa Laa Quwwata Illa Billah', 'arti': 'Tiada Daya dan Upaya Kecuali dengan Allah', 'target': 33},
  ];

  @override
  void initState() {
    super.initState();
    _targetCount = _dzikirList[0]['target'];
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 150));
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _increment() {
    if (_vibrationEnabled) HapticFeedback.lightImpact();
    _animController.forward().then((_) => _animController.reverse());
    setState(() {
      _count++;
      _totalCount++;
      if (_count >= _targetCount) {
        HapticFeedback.heavyImpact();
        _showCompletionDialog();
      }
    });
  }

  void _reset() => setState(() => _count = 0);
  void _resetAll() => setState(() { _count = 0; _totalCount = 0; });

  void _selectDzikir(int index) {
    setState(() { _currentDzikirIndex = index; _targetCount = _dzikirList[index]['target']; _count = 0; });
    Navigator.pop(context);
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1D1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("🎉 Alhamdulillah!", style: TextStyle(color: Colors.white)),
        content: Text(
          "Anda telah menyelesaikan ${_dzikirList[_currentDzikirIndex]['latin']} sebanyak $_targetCount kali.",
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () { Navigator.pop(ctx); _reset(); },
            child: const Text("Ulangi", style: TextStyle(color: Color(0xFF1FAF74))),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              if (_currentDzikirIndex < _dzikirList.length - 1) {
                _selectDzikir(_currentDzikirIndex + 1);
              } else {
                _reset();
              }
            },
            child: const Text("Lanjut", style: TextStyle(color: Color(0xFF1FAF74))),
          ),
        ],
      ),
    );
  }

  void _showDzikirPicker() {
    final bool isDarkMode = context.read<ThemeProvider>().isDarkMode;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDarkMode ? const Color(0xFF1A1D1A) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      isScrollControlled: true,
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false, initialChildSize: 0.55, minChildSize: 0.3, maxChildSize: 0.8,
          builder: (context, scrollCtrl) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 20),
                Text("Pilih Dzikir", style: GoogleFonts.plusJakartaSans(color: const Color(0xFF1FAF74), fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    controller: scrollCtrl,
                    itemCount: _dzikirList.length,
                    itemBuilder: (c, i) {
                      final dz = _dzikirList[i];
                      final sel = i == _currentDzikirIndex;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: sel ? const Color(0xFF0B2D20) : Colors.white.withOpacity(0.03),
                          borderRadius: BorderRadius.circular(15),
                          border: sel ? Border.all(color: const Color(0xFF1FAF74), width: 1) : null,
                        ),
                        child: ListTile(
                          onTap: () => _selectDzikir(i),
                          title: Text(dz['latin'], style: TextStyle(color: sel ? const Color(0xFF1FAF74) : Colors.white, fontWeight: FontWeight.w600)),
                          subtitle: Text("${dz['arti']} • ${dz['target']}x", style: const TextStyle(color: Colors.white38, fontSize: 12)),
                          trailing: Text(dz['arabic'], style: GoogleFonts.amiri(color: Colors.white60, fontSize: 16)),
                        ),
                      );
                    },
                  ),
                ),
              ]),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = context.watch<ThemeProvider>().isDarkMode;
    final Color bg = isDarkMode ? const Color(0xFF0F120F) : const Color(0xFFF5F5F5);
    final Color cardColor = isDarkMode ? const Color(0xFF1A1D1A) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF0F120F);
    final Color headerBg = isDarkMode ? Colors.transparent : const Color(0xFF1FAF74);

    final dzikir = _dzikirList[_currentDzikirIndex];
    final double progress = _targetCount > 0 ? _count / _targetCount : 0;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: headerBg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: isDarkMode ? Colors.white : Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Tasbih Digital",
            style: GoogleFonts.plusJakartaSans(
                color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_vibrationEnabled ? Icons.vibration : Icons.phone_android,
                color: const Color(0xFF1FAF74)),
            onPressed: () => setState(() => _vibrationEnabled = !_vibrationEnabled),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(children: [
                  const SizedBox(height: 10),
                  // Dzikir Selector
                  GestureDetector(
                    onTap: _showDzikirPicker,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 30),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: isDarkMode ? const Color(0xFF0B2D20) : const Color(0xFFE8F5EE),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFF1FAF74).withOpacity(0.3)),
                      ),
                      child: Row(children: [
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(dzikir['latin'], style: GoogleFonts.plusJakartaSans(color: const Color(0xFF1FAF74), fontWeight: FontWeight.bold, fontSize: 15)),
                          Text(dzikir['arti'], style: TextStyle(color: textColor.withOpacity(0.4), fontSize: 11)),
                        ])),
                        Flexible(child: Text(dzikir['arabic'], style: GoogleFonts.amiri(color: textColor, fontSize: 18), overflow: TextOverflow.ellipsis)),
                        const SizedBox(width: 6),
                        Icon(Icons.keyboard_arrow_down, color: textColor.withOpacity(0.4)),
                      ]),
                    ),
                  ),
                  const Spacer(flex: 2),
                  // Counter
                  GestureDetector(
                    onTap: _increment,
                    child: AnimatedBuilder(
                      animation: _scaleAnimation,
                      builder: (context, child) => Transform.scale(scale: _scaleAnimation.value, child: child),
                      child: SizedBox(
                        width: 210, height: 210,
                        child: Stack(alignment: Alignment.center, children: [
                          SizedBox(
                            width: 210, height: 210,
                            child: CircularProgressIndicator(
                              value: progress.clamp(0.0, 1.0),
                              strokeWidth: 5,
                              backgroundColor: Colors.white.withOpacity(0.05),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  progress >= 1.0 ? const Color(0xFFFFB300) : const Color(0xFF1FAF74)),
                            ),
                          ),
                          Container(
                            width: 175, height: 175,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: cardColor,
                              boxShadow: [BoxShadow(color: const Color(0xFF1FAF74).withOpacity(0.08), blurRadius: 30, spreadRadius: 5)],
                            ),
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Text("$_count", style: GoogleFonts.plusJakartaSans(color: textColor, fontSize: 52, fontWeight: FontWeight.w300)),
                              Text("dari $_targetCount", style: TextStyle(color: textColor.withOpacity(0.3), fontSize: 12)),
                            ]),
                          ),
                        ]),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text("Ketuk lingkaran untuk menghitung", style: TextStyle(color: textColor.withOpacity(0.2), fontSize: 11)),
                  const Spacer(flex: 2),
                  // Total
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 40),
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                    decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(20)),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Icon(Icons.all_inclusive, color: Color(0xFF1FAF74), size: 18),
                      const SizedBox(width: 10),
                      Text("Total: $_totalCount", style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 15)),
                    ]),
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Row(children: [
                      Expanded(child: _btn(Icons.refresh, "Reset", _reset, cardColor, textColor)),
                      const SizedBox(width: 12),
                      Expanded(child: _btn(Icons.restart_alt, "Reset Semua", _resetAll, cardColor, textColor)),
                    ]),
                  ),
                  const SizedBox(height: 24),
                ]),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _btn(IconData icon, String label, VoidCallback onTap, Color cardColor, Color textColor) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.refresh, color: Color(0xFF1FAF74), size: 16),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: textColor, fontWeight: FontWeight.w600, fontSize: 12)),
          ]),
        ),
      ),
    );
  }
}