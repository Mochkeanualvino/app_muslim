import 'package:flutter/material.dart';

class SholatDetailPage extends StatelessWidget {
  final String nama;
  final String waktu;

  SholatDetailPage({required this.nama, required this.waktu});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F120F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F120F),
        elevation: 0,
        centerTitle: true,
        title: Text(
          nama,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              nama.toUpperCase(),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 10),
            Text(
              waktu,
              style: const TextStyle(fontSize: 24, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
