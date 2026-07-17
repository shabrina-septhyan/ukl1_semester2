import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/service_model.dart';
import 'url.dart'; // Pastikan berisi baseUrl dan appKey

class ServiceService {
  // Helper internal untuk memastikan Header selalu membawa Content-Type JSON
  Map<String, String> _buildHeaders(String token) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
      'APP-KEY': appKey,
    };
  }

  // ==========================
  // GET SERVICES
  // ==========================
  Future<Map<String, dynamic>> getServices({required String token}) async {
    try {
      print("Menembak API: $baseUrl/services");
      
      final response = await http.get(
        Uri.parse('$baseUrl/services'),
        headers: _buildHeaders(token),
      );

      print("Status Code Server: ${response.statusCode}");
      print("Response Body Server: ${response.body}");

      if (response.statusCode == 200) {
        final decodedBody = jsonDecode(response.body);
        List<dynamic> listData = [];

        if (decodedBody is Map<String, dynamic> && decodedBody.containsKey('data')) {
          listData = decodedBody['data'] is List ? decodedBody['data'] : [];
        } else if (decodedBody is List) {
          listData = decodedBody;
        }

        return {
          'success': true,
          'data': listData,
        };
      } else {
        return {
          'success': false,
          'message': 'Gagal memuat layanan (Status: ${response.statusCode}).',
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

  // ==========================
  // CREATE SERVICE
  // ==========================
  Future<Map<String, dynamic>> createService({
    required String token,
    required String name,
    required double minUsage,
    required double maxUsage,
    required double price,
  }) async {
    try {
      // PERBAIKAN: Kirim sebagai INT murni (jangan pakai .toString()), JSON otomatis mendeteksinya sebagai angka
      final body = {
        "name": name,
        "min_usage": minUsage.toInt(),
        "max_usage": maxUsage.toInt(),
        "price": price.toInt(),
      };

      print("Payload Create Service: ${jsonEncode(body)}");

      final response = await http.post(
        Uri.parse("$baseUrl/services"),
        headers: _buildHeaders(token),
        body: jsonEncode(body),
      );

      print("Response Create Service (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final serviceData = data['data'] is List 
            ? (data['data'].isNotEmpty ? data['data'][0] : null) 
            : data['data'];
            
        return {
          "success": true,
          "data": serviceData != null ? ServiceModel.fromJson(serviceData) : null,
          "message": data['message'] ?? "Service created successfully",
        };
      } else {
        // Tampilkan isi pesan error dari backend agar lebih jelas kerusakannya
        final errorMsg = jsonDecode(response.body);
        return {
          "success": false,
          "message": errorMsg['message'] ?? "Failed to create service: ${response.statusCode}",
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Error: ${e.toString()}",
      };
    }
  }

  // ==========================
  // UPDATE SERVICE
  // ==========================
  Future<Map<String, dynamic>> updateService({
    required String token,
    required String serviceId,
    String? name,
    double? minUsage,
    double? maxUsage,
    double? price,
  }) async {
    try {
      // PERBAIKAN: Kirim sebagai INT murni (tanpa .toString())
      final body = <String, dynamic>{
        if (name != null) "name": name,
        if (minUsage != null) "min_usage": minUsage.toInt(),
        if (maxUsage != null) "max_usage": maxUsage.toInt(),
        if (price != null) "price": price.toInt(),
      };

      print("Payload Update Service: ${jsonEncode(body)}");

      final response = await http.patch(
        Uri.parse("$baseUrl/services/$serviceId"),
        headers: _buildHeaders(token),
        body: jsonEncode(body),
      );

      print("Response Update Service (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          "success": true,
          "data": data['data'] != null ? ServiceModel.fromJson(data['data']) : null,
          "message": data['message'] ?? "Service updated successfully",
        };
      } else {
        final errorMsg = jsonDecode(response.body);
        return {
          "success": false,
          "message": errorMsg['message'] ?? "Failed to update service: ${response.statusCode}",
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Error: ${e.toString()}",
      };
    }
  }

  // ==========================
  // DELETE SERVICE
  // ==========================
  Future<Map<String, dynamic>> deleteService({
    required String token,
    required String serviceId,
  }) async {
    try {
      final response = await http.delete(
        Uri.parse("$baseUrl/services/$serviceId"),
        headers: _buildHeaders(token),
      );

      if (response.statusCode == 200) {
        return {
          "success": true,
          "message": "Service deleted successfully",
        };
      } else {
        return {
          "success": false,
          "message": "Failed to delete service. Status: ${response.statusCode}",
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Error: ${e.toString()}",
      };
    }
  }
}