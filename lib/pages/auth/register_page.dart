import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Controller untuk menangkap inputan user
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Fungsi untuk memproses pendaftaran
  void _handleRegister() {
    String name = _nameController.text.trim();
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    // 1. Validasi: Semua field wajib diisi
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _showSnackBar("Harap isi semua kolom!", Colors.orange);
      return;
    }

    // 2. Validasi: Format email sederhana
    if (!email.contains('@')) {
      _showSnackBar("Format email tidak valid!", Colors.redAccent);
      return;
    }

    // 3. Panggil fungsi register di AuthProvider (3 Parameter: Nama, Email, Password)
    // Ini bagian yang tadi error, sekarang sudah diperbaiki
    context.read<AuthProvider>().register(name, email, password);

    // 4. Kasih feedback sukses
    _showSnackBar("Registrasi Berhasil! Silakan masuk.", const Color(0xFF2ECC71));

    // 5. Kembali ke halaman Login setelah 1 detik
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) Navigator.pop(context);
    });
  }

  // Fungsi pembantu untuk menampilkan pesan di bawah layar
  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  void dispose() {
    // Bersihkan memori controller saat halaman ditutup
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F120F),
      // Tombol Back di AppBar
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Daftar Akun",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Lengkapi data di bawah untuk bergabung",
                style: GoogleFonts.plusJakartaSans(color: Colors.white54),
              ),
              const SizedBox(height: 40),

              // Input Nama
              _buildTextField(
                label: "Nama Lengkap",
                icon: Icons.person_outline,
                hint: "Contoh: Keanu Alvino",
                controller: _nameController,
              ),
              const SizedBox(height: 20),

              // Input Email
              _buildTextField(
                label: "Email",
                icon: Icons.email_outlined,
                hint: "nama@email.com",
                controller: _emailController,
              ),
              const SizedBox(height: 20),

              // Input Password
              _buildTextField(
                label: "Password",
                icon: Icons.lock_outline,
                hint: "******",
                isPassword: true,
                controller: _passwordController,
              ),

              const SizedBox(height: 40),

              // Tombol Daftar
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2ECC71),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 0,
                  ),
                  onPressed: _handleRegister,
                  child: Text(
                    "Daftar Sekarang",
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Widget khusus untuk membuat Input Field agar kode tidak berulang
  Widget _buildTextField({
    required String label,
    required IconData icon,
    required String hint,
    required TextEditingController controller,
    bool isPassword = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          obscureText: isPassword,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
            prefixIcon: Icon(icon, color: const Color(0xFF2ECC71), size: 20),
            filled: true,
            fillColor: const Color(0xFF1A1D1A),
            contentPadding: const EdgeInsets.symmetric(vertical: 18),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Color(0xFF2ECC71), width: 1),
            ),
          ),
        ),
      ],
    );
  }
}