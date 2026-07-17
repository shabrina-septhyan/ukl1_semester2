import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/bill_model.dart';
import 'url.dart'; // File eksternal yang berisi baseUrl dan appKey milikmu

class BillService {
  
  // Helper internal untuk standarisasi Header di semua request API Tagihan
  Map<String, String> _buildHeaders(String token) {
    return {
      "Content-Type": "application/json",
      "Accept": "application/json",
      "Authorization": "Bearer $token",
      "APP-KEY": appKey,
    };
  }

  // ==========================
  // GET ALL BILLS
  // ==========================
  Future<Map<String, dynamic>> getBills({
    required String token,
    String? customerId,
    String? status,
  }) async {
    try {
      final queryParameters = <String, String>{};
      if (customerId != null) queryParameters['customer_id'] = customerId;
      if (status != null) queryParameters['status'] = status;

      final baseUri = Uri.parse("$baseUrl/bills");
      final finalUri = baseUri.replace(queryParameters: queryParameters);

      print("Menembak API [GET]: $finalUri");

      final response = await http.get(
        finalUri,
        headers: _buildHeaders(token),
      );

      print("Response GET BILLS (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200) {
        final decodedBody = jsonDecode(response.body);
        List<dynamic> listData = [];
        
        if (decodedBody is Map<String, dynamic> && decodedBody.containsKey('data')) {
          listData = decodedBody['data'] is List ? decodedBody['data'] : [];
        } else if (decodedBody is List) {
          listData = decodedBody;
        }

        return {
          "success": true,
          "data": listData.map<Bill>((bill) {
            try {
              return Bill.fromJson(bill);
            } catch (e) {
              print("Error parsing data bill: $e, data item: $bill");
              rethrow;
            }
          }).toList(),
          "message": decodedBody is Map ? (decodedBody['message'] ?? "Success") : "Success",
        };
      } else {
        return {
          "success": false,
          "data": [],
          "message": "Failed to fetch bills (Status: ${response.statusCode})",
        };
      }
    } catch (e) {
      print("BILLS API ERROR [GET ALL]: $e");
      return {
        "success": false,
        "data": [],
        "message": e.toString(),
      };
    }
  }

  // ==========================
  // GET BILL BY ID
  // ==========================
  Future<Map<String, dynamic>> getBillById({
    required String token,
    required String billId,
  }) async {
    try {
      print("Menembak API [GET BY ID]: $baseUrl/bills/$billId");

      final response = await http.get(
        Uri.parse("$baseUrl/bills/$billId"),
        headers: _buildHeaders(token),
      );

      print("Response GET BILL BY ID (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          "success": true,
          "data": Bill.fromJson(data['data']),
          "message": data['message'] ?? "Success",
        };
      } else {
        return {
          "success": false,
          "message": "Failed to fetch bill. Status: ${response.statusCode}",
        };
      }
    } catch (e) {
      print("BILLS API ERROR [GET BY ID]: $e");
      return {
        "success": false,
        "message": e.toString(),
      };
    }
  }

  // ==========================
  // CREATE BILL
  // ==========================
  Future<Map<String, dynamic>> createBill({
    required String token,
    required String customerId,
    required int month,
    required int year,
    required String measurementNumber,
    required int usageValue,
  }) async {
    try {
      final parsedCustomerId = int.tryParse(customerId) ?? 0;

      final body = {
        "customer_id": parsedCustomerId,
        "month": month,
        "year": year,
        "measurement_number": measurementNumber,
        "usage_value": usageValue,
      };

      print("Menembak API [POST]: $baseUrl/bills");
      print("Payload Create Bill Body: ${jsonEncode(body)}");

      final response = await http.post(
        Uri.parse("$baseUrl/bills"),
        headers: _buildHeaders(token),
        body: jsonEncode(body),
      );

      print("Response CREATE BILL (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          "success": true,
          "data": Bill.fromJson(data['data'] is List ? data['data'][0] : data['data']),
          "message": data['message'] ?? "Bill created successfully",
        };
      } else {
        try {
          final errorData = jsonDecode(response.body);
          return {
            "success": false,
            "message": errorData['message'] ?? "Failed to create bill: ${response.statusCode}",
          };
        } catch (_) {
          return {
            "success": false,
            "message": "Gagal membuat tagihan. Server merespon: ${response.statusCode}",
          };
        }
      }
    } catch (e) {
      print("BILLS API ERROR [CREATE]: $e");
      return {
        "success": false,
        "message": "Terjadi kesalahan sistem: ${e.toString()}",
      };
    }
  }

  // ==========================
  // UPDATE BILL
  // ==========================
  Future<Map<String, dynamic>> updateBill({
    required String token,
    required String billId,
    int? month,
    int? year,
    String? measurementNumber,
    int? usageValue,
  }) async {
    try {
      final body = <String, dynamic>{};

      if (month != null) body["month"] = month;
      if (year != null) body["year"] = year;
      if (measurementNumber != null) body["measurement_number"] = measurementNumber;
      if (usageValue != null) body["usage_value"] = usageValue;

      print("Menembak API [PATCH]: $baseUrl/bills/$billId");
      print("Payload Update Bill Body: ${jsonEncode(body)}");

      final response = await http.patch(
        Uri.parse("$baseUrl/bills/$billId"),
        headers: _buildHeaders(token),
        body: jsonEncode(body),
      );

      print("Response UPDATE BILL (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          "success": true,
          "data": Bill.fromJson(data['data']),
          "message": data['message'] ?? "Bill updated successfully",
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          "success": false,
          "message": errorData['message'] ?? "Failed to update bill: ${response.statusCode}",
        };
      }
    } catch (e) {
      print("BILLS API ERROR [UPDATE]: $e");
      return {
        "success": false,
        "message": e.toString(),
      };
    }
  }

  // ==========================
  // DELETE BILL
  // ==========================
  Future<Map<String, dynamic>> deleteBill({
    required String token,
    required String billId,
  }) async {
    try {
      print("Menembak API [DELETE]: $baseUrl/bills/$billId");

      final response = await http.delete(
        Uri.parse("$baseUrl/bills/$billId"),
        headers: _buildHeaders(token),
      );

      print("Response DELETE BILL (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200) {
        return {
          "success": true,
          "message": "Bill deleted successfully",
        };
      } else {
        return {
          "success": false,
          "message": "Failed to delete bill. Status: ${response.statusCode}",
        };
      }
    } catch (e) {
      print("BILLS API ERROR [DELETE]: $e");
      return {
        "success": false,
        "message": e.toString(),
      };
    }
  }

  // ==========================
  // VERIFY PAYMENT (ACCEPT)
  // ==========================
  Future<Map<String, dynamic>> verifyPayment({
    required String token,
    required String paymentId,
  }) async {
    try {
      print("Menembak API [VERIFY PAYMENT]: $baseUrl/payments/$paymentId");

      final response = await http.patch(
        Uri.parse("$baseUrl/payments/$paymentId"),
        headers: _buildHeaders(token),
      );

      print("Response VERIFY PAYMENT (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          "success": true,
          "message": data['message'] ?? "Payment verified successfully",
        };
      } else {
        return {
          "success": false,
          "message": "Failed to verify payment: ${response.statusCode}",
        };
      }
    } catch (e) {
      print("PAYMENT API ERROR [VERIFY]: $e");
      return {
        "success": false,
        "message": e.toString(),
      };
    }
  }

  // ==========================
  // REJECT PAYMENT (DELETE)
  // ==========================
  Future<Map<String, dynamic>> rejectPayment({
    required String token,
    required String paymentId,
  }) async {
    try {
      print("Menembak API [REJECT PAYMENT]: $baseUrl/payments/$paymentId");

      final response = await http.delete(
        Uri.parse("$baseUrl/payments/$paymentId"),
        headers: _buildHeaders(token),
      );

      print("Response REJECT PAYMENT (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          "success": true,
          "message": data['message'] ?? "Payment rejected successfully",
        };
      } else {
        return {
          "success": false,
          "message": "Failed to reject payment: ${response.statusCode}",
        };
      }
    } catch (e) {
      print("PAYMENT API ERROR [REJECT]: $e");
      return {
        "success": false,
        "message": e.toString(),
      };
    }
  }

  // ==========================
  // GET BILLS BY CUSTOMER (Filter aman menggunakan Objek Model)
  // ==========================
  Future<Map<String, dynamic>> getBillsByCustomer({
    required String token,
    required String customerId,
  }) async {
    final result = await getBills(token: token);
    if (result['success'] == true) {
      final List<Bill> allBills = result['data'];
      final filteredBills = allBills.where((b) {
        final cust = b.customer; // Otomatis bertipe Customer?
        return cust != null && cust.userId?.toString() == customerId; // Menggunakan dot operator (.) yang aman
      }).toList();
      return {
        "success": true,
        "data": filteredBills,
        "message": "Success",
      };
    }
    return result;
  }
}