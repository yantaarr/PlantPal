import 'dart:convert';
import 'package:http/http.dart' as http;

class Esp32Service {
  final String baseUrl;

  Esp32Service({required this.baseUrl});

  Future<Map<String, dynamic>> fetchMoisture() async {
    final response = await http.get(Uri.parse('$baseUrl/moisture'));

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Не вдалося отримати дані з ESP32');
    }
  }
}