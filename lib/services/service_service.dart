import 'package:http/http.dart' as http;
import 'dart:convert';
import 'url.dart';

class ServiceService {
  Future<Map<String, dynamic>> getServices({required String token}) async {
    try {
      print("Menembak API: ${baseUrl}/services?page=1&quantity=10&search=");
      print("Token yang digunakan: Bearer $token");

      final response = await http.get(
        Uri.parse('${baseUrl}/services?page=1&quantity=10&search='),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      // MELACAK: Melihat status code asli dari server di Debug Console
      print("Status Code Server: ${response.statusCode}");
      print("Response Body Server: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data['data'],
        };
      } else {
        return {
          'success': false,
          'message': 'Gagal (Status: ${response.statusCode}). Cek Debug Console!',
        };
      }
    } catch (e) {
      print("Error Jaringan: $e");
      return {
        'success': false,
        'message': 'Terjadi kesalahan jaringan: $e',
      };
    }
  }
}