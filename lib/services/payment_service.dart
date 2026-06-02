import 'dart:convert';

import 'package:http/http.dart' as http;

import '../model/payment_model.dart';
import 'url.dart';

class PaymentService {

  // ==========================
  // GET ALL PAYMENTS
  // ==========================
  Future<Map<String, dynamic>> getPayments({
    required String token,
    String? status,
  }) async {

    try {

      String url = "$baseUrl/payments";

      if (status != null) {
        url += "?status=$status";
      }

      final response = await http.get(
        Uri.parse(url),

        headers: {
          ...getHeaders(),
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          "success": true,
          "data": (data['data'] as List)
              .map<Payment>((payment) => Payment.fromJson(payment))
              .toList(),
          "message": data['message'] ?? "Success",
        };
      } else {
        return {
          "success": false,
          "data": [],
          "message": "Failed to fetch payments",
        };
      }

    } catch (e) {

      return {
        "success": false,
        "data": [],
        "message": e.toString(),
      };
    }
  }

  // ==========================
  // GET PAYMENT BY ID
  // ==========================
  Future<Map<String, dynamic>> getPaymentById({
    required String token,
    required String paymentId,
  }) async {

    try {

      final response = await http.get(
        Uri.parse("$baseUrl/payments/$paymentId"),

        headers: {
          ...getHeaders(),
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          "success": true,
          "data": Payment.fromJson(data['data']),
          "message": "Success",
        };
      } else {
        return {
          "success": false,
          "message": "Failed to fetch payment",
        };
      }

    } catch (e) {

      return {
        "success": false,
        "message": e.toString(),
      };
    }
  }

  // ==========================
  // UPLOAD PAYMENT PROOF
  // ==========================
  Future<Map<String, dynamic>> uploadPaymentProof({
    required String token,
    required String billId,
    required String imagePath,
    String? paymentMethod,
  }) async {

    try {

      var request = http.MultipartRequest(
        'POST',
        Uri.parse("$baseUrl/payments"),
      );

      request.headers.addAll({
        ...getHeaders(),
        "Authorization": "Bearer $token",
      });

      request.fields['bill_id'] = billId;
      if (paymentMethod != null) {
        request.fields['payment_method'] = paymentMethod;
      }

      request.files.add(
        await http.MultipartFile.fromPath(
          'proof_image',
          imagePath,
        ),
      );

      var response = await request.send();

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = await response.stream.bytesToString();
        final data = jsonDecode(responseData);
        return {
          "success": true,
          "data": Payment.fromJson(data['data']),
          "message": data['message'] ?? "Payment proof uploaded successfully",
        };
      } else {
        return {
          "success": false,
          "message": "Failed to upload payment proof",
        };
      }

    } catch (e) {

      return {
        "success": false,
        "message": e.toString(),
      };
    }
  }

  // ==========================
  // VERIFY PAYMENT
  // ==========================
  Future<Map<String, dynamic>> verifyPayment({
    required String token,
    required String paymentId,
    required String status,
  }) async {

    try {

      final response = await http.put(
        Uri.parse("$baseUrl/payments/$paymentId/verify"),

        headers: {
          ...getHeaders(),
          "Authorization": "Bearer $token",
        },

        body: jsonEncode({
          "status": status,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          "success": true,
          "data": Payment.fromJson(data['data']),
          "message": data['message'] ?? "Payment verified successfully",
        };
      } else {
        return {
          "success": false,
          "message": "Failed to verify payment",
        };
      }

    } catch (e) {

      return {
        "success": false,
        "message": e.toString(),
      };
    }
  }

  // ==========================
  // REJECT PAYMENT
  // ==========================
  Future<Map<String, dynamic>> rejectPayment({
    required String token,
    required String paymentId,
    String? reason,
  }) async {

    try {

      final body = {
        "status": "rejected",
      };

      if (reason != null) {
        body["reason"] = reason;
      }

      final response = await http.put(
        Uri.parse("$baseUrl/payments/$paymentId/reject"),

        headers: {
          ...getHeaders(),
          "Authorization": "Bearer $token",
        },

        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          "success": true,
          "data": Payment.fromJson(data['data']),
          "message": data['message'] ?? "Payment rejected successfully",
        };
      } else {
        return {
          "success": false,
          "message": "Failed to reject payment",
        };
      }

    } catch (e) {

      return {
        "success": false,
        "message": e.toString(),
      };
    }
  }

  // ==========================
  // GET PAYMENTS BY BILL
  // ==========================
  Future<Map<String, dynamic>> getPaymentsByBill({
    required String token,
    required String billId,
  }) async {

    try {

      final response = await http.get(
        Uri.parse("$baseUrl/bills/$billId/payments"),

        headers: {
          ...getHeaders(),
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          "success": true,
          "data": (data['data'] as List)
              .map<Payment>((payment) => Payment.fromJson(payment))
              .toList(),
          "message": "Success",
        };
      } else {
        return {
          "success": false,
          "data": [],
          "message": "Failed to fetch bill payments",
        };
      }

    } catch (e) {

      return {
        "success": false,
        "data": [],
        "message": e.toString(),
      };
    }
  }

  // ==========================
  // GET PAYMENT HISTORY
  // ==========================
  Future<Map<String, dynamic>> getPaymentHistory({
    required String token,
    required String customerId,
  }) async {

    try {

      // Build URL with customer_id filter
      String url = "$baseUrl/payments?customer_id=$customerId";

      final response = await http.get(
        Uri.parse(url),

        headers: {
          ...getHeaders(),
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          "success": true,
          "data": (data['data'] as List)
              .map<Payment>((payment) => Payment.fromJson(payment))
              .toList(),
          "message": "Success",
        };
      } else {
        return {
          "success": false,
          "data": [],
          "message": "Failed to fetch payment history",
        };
      }

    } catch (e) {

      return {
        "success": false,
        "data": [],
        "message": e.toString(),
      };
    }
  }
}