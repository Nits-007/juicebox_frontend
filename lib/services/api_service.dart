import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://13.60.89.246:10000';
  // static const String baseUrl = 'http://127.0.0.1:8000';

  static Future<Map<String, dynamic>> scrape({
    required String query,
    List<String> criteria = const [],
    required int fetchLimit,
    int? distance,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/scrape'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'query': query,
        'criteria': criteria,
        'fetch_limit': fetchLimit,
        'headless': true,
        if (distance != null) 'distance': distance,
      }),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(response.body);
    }
  }
}
