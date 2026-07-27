import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'auth_service.dart';
import 'token_service.dart';

class VisionService {
  static const String baseUrl = AuthService.baseUrl;

  static Future<Map<String, dynamic>> analyzeVideo(
      File videoFile,
      String babyId,
  ) async {

    final token = await TokenService.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception("User not authenticated");
    }

    var request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/video/analyze-video'),
    );

    request.headers['Authorization'] = "Bearer $token";
    request.fields['baby_id'] = babyId;

    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        videoFile.path,
      ),
    );

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      return jsonDecode(responseBody);
    } else {
      throw Exception("Video analyze failed: $responseBody");
    }
  }
}