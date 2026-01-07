import 'dart:convert'; // <- pour jsonDecode
import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class ApiClient {
  final String baseUrl = dotenv.get('API_BASE_URL', fallback: 'http://10.0.2.2:8000');

  Future<Map<String, dynamic>> analyzeImage(File image) async {
    final uri = Uri.parse('$baseUrl/analyze');
    final req = http.MultipartRequest('POST', uri)
      ..files.add(await http.MultipartFile.fromPath('file', image.path));

    // Timeout pour éviter loader infini si l’API ne répond pas
    final streamed = await req.send().timeout(const Duration(seconds: 15));
    final resp = await http.Response.fromStream(streamed);

    print('analyze status=${resp.statusCode} body=${resp.body}');

    if (resp.statusCode != 200) {
      throw Exception('Analysis failed: ${resp.statusCode} ${resp.body}');
    }

    final body = resp.body.isNotEmpty ? jsonDecode(resp.body) : {};
    return Map<String, dynamic>.from(body);
  }
}
