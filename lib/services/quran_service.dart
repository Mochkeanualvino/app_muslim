import 'dart:convert';
import 'package:http/http.dart' as http;

class QuranService {
  static Future<List<dynamic>> getSurah() async {
    try {
      final response = await http.get(Uri.parse("https://equran.id/api/v2/surat"));
      if (response.statusCode == 200) {
        // PERBAIKAN: Harus ambil ['data']
        return jsonDecode(response.body)['data'];
      }
    } catch (e) {
      print("Error API: $e");
    }
    return [];
  }

  static Future<Map<String, dynamic>> getDetailSurat(int nomor) async {
    try {
      final response = await http.get(Uri.parse("https://equran.id/api/v2/surat/$nomor"));
      if (response.statusCode == 200) {
        // PERBAIKAN: Harus ambil ['data']
        return jsonDecode(response.body)['data'];
      }
    } catch (e) {
      print("Error API Detail: $e");
    }
    return {};
  }
}