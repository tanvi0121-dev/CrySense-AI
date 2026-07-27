import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';
import 'token_service.dart';

class CryService {
  static const String baseUrl = AuthService.baseUrl;

  // CREATE CRY
  static Future<void> createCry({
    required String babyId,
    required String cryType,
  }) async {
    final token = await TokenService.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception("User not authenticated");
    }

    final response = await http.post(
      Uri.parse("$baseUrl/cry/create"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "baby_id": babyId,
        "cry_type": cryType,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to create cry");
    }
  }

  // GET TODAY SUMMARY
  static Future<Map<String, dynamic>> getTodaySummary({
    required String babyId,
  }) async {
    final token = await TokenService.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception("User not authenticated");
    }

    final response = await http.get(
      Uri.parse("$baseUrl/cry/today/$babyId"),
      headers: {
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to load summary");
    }

    return jsonDecode(response.body);
  }

  // ANALYZE AUDIO
  static Future<Map<String, dynamic>> analyzeAudio({
    required String babyId,
    required String filePath,
  }) async {
    final token = await TokenService.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception("User not authenticated");
    }

    var request = http.MultipartRequest(
      'POST',
      Uri.parse("$baseUrl/cry/analyze-audio"),
    );

    request.headers['Authorization'] = "Bearer $token";
    request.fields['baby_id'] = babyId;

    request.files.add(
      await http.MultipartFile.fromPath('file', filePath),
    );

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      return jsonDecode(responseBody);
    } else {
      throw Exception("Analyze failed: $responseBody");
    }
  }
}