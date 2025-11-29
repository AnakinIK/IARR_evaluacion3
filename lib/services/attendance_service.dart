// FILE: attendance_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class AttendanceService {
  final String baseUrl = "http://127.0.0.1:8000";

  Future<dynamic> registrarAsistencia(
      int userId, double lat, double lon) async {
    final url = Uri.parse("$baseUrl/attendance/");
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "user_id": userId,
        "latitude": lat,
        "longitude": lon,
      }),
    );

    return jsonDecode(response.body);
  }

  Future<List<dynamic>> obtenerHistorial(int userId) async {
    final url = Uri.parse("$baseUrl/attendance/$userId");
    final response = await http.get(url);
    return jsonDecode(response.body);
  }
}
