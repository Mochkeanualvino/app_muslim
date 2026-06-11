class KotaIndonesia {
  static const List<Map<String, dynamic>> list = [
    {"nama": "DKI Jakarta", "id": 1301},
    {"nama": "Jawa Barat", "id": 1209},
    {"nama": "Jawa Tengah", "id": 1501},
    {"nama": "Jawa Timur", "id": 1601},
    {"nama": "Banten", "id": 1206},
    {"nama": "DI Yogyakarta", "id": 1505},
    {"nama": "Aceh", "id": 1101},
    {"nama": "Sumatera Utara", "id": 1201},
    {"nama": "Sumatera Barat", "id": 1302},
    {"nama": "Riau", "id": 1401},
    {"nama": "Kepulauan Riau", "id": 1410},
    {"nama": "Jambi", "id": 1502},
    {"nama": "Sumatera Selatan", "id": 1602},
    {"nama": "Bengkulu", "id": 1701},
    {"nama": "Lampung", "id": 1801},
    {"nama": "Bangka Belitung", "id": 1901},
    {"nama": "Bali", "id": 5101},
    {"nama": "NTB", "id": 5201},
    {"nama": "NTT", "id": 5301},
    {"nama": "Kalimantan Barat", "id": 6101},
    {"nama": "Kalimantan Tengah", "id": 6201},
    {"nama": "Kalimantan Selatan", "id": 6301},
    {"nama": "Kalimantan Timur", "id": 6401},
    {"nama": "Kalimantan Utara", "id": 6501},
    {"nama": "Sulawesi Utara", "id": 7101},
    {"nama": "Sulawesi Tengah", "id": 7201},
    {"nama": "Sulawesi Selatan", "id": 7301},
    {"nama": "Sulawesi Tenggara", "id": 7401},
    {"nama": "Gorontalo", "id": 7501},
    {"nama": "Sulawesi Barat", "id": 7601},
    {"nama": "Maluku", "id": 8101},
    {"nama": "Maluku Utara", "id": 8201},
    {"nama": "Papua", "id": 9101},
    {"nama": "Papua Barat", "id": 9201},
  ];
  static String getCityName(int id) {
    final kota = list.firstWhere(
      (e) => e["id"] == id,
      orElse: () => {"nama": "Jakarta"},
    );
    return kota["nama"];
  }

}
