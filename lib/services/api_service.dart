import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://13.60.89.246:10000';

  static Future<Map<String, dynamic>> scrape({
    required String query,
    required int fetchLimit,
    required bool headless,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/scrape'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'query': query,
        'fetch_limit': fetchLimit,
        'headless': headless,
      }),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(response.body);
    }
  }
}
