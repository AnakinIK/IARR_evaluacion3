// FILE: auth_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  final String baseUrl = "http://127.0.0.1:8000";

  Future<dynamic> login(String email, String password) async {
    final url = Uri.parse("$baseUrl/login/");
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "username": email,
        "password": password,
      }),
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> register(String name, String email, String password) async {
    final url = Uri.parse("$baseUrl/register/");
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "username": email,
        "password": password,
        "full_name": name
      }),
    );

    return jsonDecode(response.body);
  }
}
