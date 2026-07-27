import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';
import 'token_service.dart';

class BabyService {
  static const String baseUrl = AuthService.baseUrl;

  static Future<Map<String, String>> _authHeaders() async {
    final token = await TokenService.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception("Token missing. Please login again.");
    }

    return {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    };
  }

  // CREATE BABY
  static Future<void> createBaby({
    required String name,
    required String dob,
    required String gender,
    required double weight,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/baby/create"),
      headers: await _authHeaders(),
      body: jsonEncode({
        "name": name,
        "dob": dob,
        "gender": gender,
        "weight": weight,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(response.body);
    }
  }

  // GET BABIES
  static Future<List<dynamic>> getBabies() async {
    final response = await http.get(
      Uri.parse("$baseUrl/baby/list"),
      headers: await _authHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to load babies");
    }

    return jsonDecode(response.body);
  }

  // DELETE BABY
  static Future<void> deleteBaby(String id) async {
    final response = await http.delete(
      Uri.parse("$baseUrl/baby/$id"),
      headers: await _authHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to delete baby");
    }
  }

  // UPDATE BABY
  static Future<void> updateBaby({
    required String id,
    required String name,
    required String dob,
    required String gender,
    required double weight,
  }) async {
    final response = await http.put(
      Uri.parse("$baseUrl/baby/$id"),
      headers: await _authHeaders(),
      body: jsonEncode({
        "name": name,
        "dob": dob,
        "gender": gender,
        "weight": weight,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(response.body);
    }
  }
}