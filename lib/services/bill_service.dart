import 'dart:convert';

import 'package:http/http.dart' as http;

import '../model/bill_model.dart';
import 'url.dart';

class BillService {

  // ==========================
  // GET ALL BILLS
  // ==========================
  Future<Map<String, dynamic>> getBills({
    required String token,
    String? customerId,
    String? status,
  }) async {

    try {

      String url = "$baseUrl/bills";

      if (customerId != null || status != null) {
        url += "?";
        if (customerId != null) {
          url += "customer_id=$customerId";
        }
        if (status != null) {
          if (customerId != null) url += "&";
          url += "status=$status";
        }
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
              .map<Bill>((bill) => Bill.fromJson(bill))
              .toList(),
          "message": data['message'] ?? "Success",
        };
      } else {
        return {
          "success": false,
          "data": [],
          "message": "Failed to fetch bills",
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
  // GET BILL BY ID
  // ==========================
  Future<Map<String, dynamic>> getBillById({
    required String token,
    required String billId,
  }) async {

    try {

      final response = await http.get(
        Uri.parse("$baseUrl/bills/$billId"),

        headers: {
          ...getHeaders(),
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          "success": true,
          "data": Bill.fromJson(data['data']),
          "message": "Success",
        };
      } else {
        return {
          "success": false,
          "message": "Failed to fetch bill",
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
  // CREATE BILL
  // ==========================
  Future<Map<String, dynamic>> createBill({
    required String token,
    required String customerId,
    required String month,
    required double amount,
    String? dueDate,
  }) async {

    try {

      final body = {
        "customer_id": customerId,
        "month": month,
        "amount": amount,
        "status": "pending",
      };

      if (dueDate != null) {
        body["due_date"] = dueDate;
      }

      final response = await http.post(
        Uri.parse("$baseUrl/bills"),

        headers: {
          ...getHeaders(),
          "Authorization": "Bearer $token",
        },

        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return {
          "success": true,
          "data": Bill.fromJson(data['data']),
          "message": data['message'] ?? "Bill created successfully",
        };
      } else {
        return {
          "success": false,
          "message": "Failed to create bill",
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
  // UPDATE BILL
  // ==========================
  Future<Map<String, dynamic>> updateBill({
    required String token,
    required String billId,
    String? month,
    double? amount,
    String? status,
    String? dueDate,
  }) async {

    try {

      final body = <String, dynamic>{};

      if (month != null) body["month"] = month;
      if (amount != null) body["amount"] = amount;
      if (status != null) body["status"] = status;
      if (dueDate != null) body["due_date"] = dueDate;

      final response = await http.put(
        Uri.parse("$baseUrl/bills/$billId"),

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
          "data": Bill.fromJson(data['data']),
          "message": data['message'] ?? "Bill updated successfully",
        };
      } else {
        return {
          "success": false,
          "message": "Failed to update bill",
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
  // DELETE BILL
  // ==========================
  Future<Map<String, dynamic>> deleteBill({
    required String token,
    required String billId,
  }) async {

    try {

      final response = await http.delete(
        Uri.parse("$baseUrl/bills/$billId"),

        headers: {
          ...getHeaders(),
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        return {
          "success": true,
          "message": "Bill deleted successfully",
        };
      } else {
        return {
          "success": false,
          "message": "Failed to delete bill",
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
  // GET BILLS BY CUSTOMER
  // ==========================
  Future<Map<String, dynamic>> getBillsByCustomer({
    required String token,
    required String customerId,
  }) async {
    // Use getBills with customer_id query parameter instead of /customers/{id}/bills endpoint
    return await getBills(token: token, customerId: customerId);
  }
}