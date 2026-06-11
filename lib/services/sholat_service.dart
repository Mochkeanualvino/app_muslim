import 'dart:convert';
import 'package:http/http.dart' as http;

class SholatService {
  static Future<List<dynamic>> fetchMonthlySchedule({
    required String city,
    required int year,
    required int month,
  }) async {
    try {
      final url =
          "https://api.aladhan.com/v1/calendarByCity?city=${Uri.encodeComponent(city)}&country=Indonesia&method=11&month=$month&year=$year";

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        // Pastikan kita mengakses result['data'] dan tipenya adalah List
        if (result != null && result['data'] is List) {
          return result['data'];
        }
      }
      return []; // Jika status bukan 200, kembalikan list kosong
    } catch (e) {
      print("Error di Service: $e");
      return []; // Jika error/koneksi gagal, kembalikan list kosong
    }
  }
}