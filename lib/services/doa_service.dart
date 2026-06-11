import 'dart:convert';
import 'package:http/http.dart' as http;

class DoaService {
  static Future<List<dynamic>> getDoa() async {
    try {
      final response = await http.get(
        Uri.parse('https://islamic-api-zhirrr.vercel.app/api/doaharian'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is Map && data.containsKey('data')) {
          return data['data'];
        } else if (data is List) {
          return data;
        }
      }
    } catch (e) {
      print("Error ambil doa: $e");
    }
    return [];
  }
}