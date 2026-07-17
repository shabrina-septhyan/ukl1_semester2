import 'dart:convert';

import 'package:http/http.dart' as http;

import '../model/customer_model.dart';
import 'url.dart';

class CustomerService {

  // ==========================
  // GET ALL CUSTOMERS
  // ==========================
  Future<Map<String, dynamic>> getCustomers({
    required String token,
  }) async {

    try {

      final response = await http.get(
        Uri.parse("$baseUrl/customers"),

        headers: {
          ...getHeaders(),
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final decodedBody = jsonDecode(response.body);
        print("GET CUSTOMERS RESPONSE: $decodedBody");

        List<dynamic> listData = [];
        if (decodedBody is Map<String, dynamic> && decodedBody.containsKey('data')) {
          listData = decodedBody['data'] is List ? decodedBody['data'] : [];
        } else if (decodedBody is List) {
          listData = decodedBody;
        }

        return {
          "success": true,
          "data": listData.map<Customer>((customer) {
            try {
              return Customer.fromJson(customer);
            } catch (e) {
              print("Error parsing customer: $e, data: $customer");
              rethrow;
            }
          }).toList(),
          "message": decodedBody is Map ? (decodedBody['message'] ?? "Success") : "Success",
        };
      } else {
        print("GET CUSTOMERS FAILED: ${response.statusCode} - ${response.body}");
        return {
          "success": false,
          "data": [],
          "message": "Failed to fetch customers",
        };
      }

    } catch (e) {
      print("GET CUSTOMERS ERROR: $e");
      return {
        "success": false,
        "data": [],
        "message": e.toString(),
      };
    }
  }

  // ==========================
  // GET CUSTOMER BY ID
  // ==========================
  Future<Map<String, dynamic>> getCustomerById({
    required String token,
    required String customerId,
  }) async {

    try {

      final response = await http.get(
        Uri.parse("$baseUrl/customers/$customerId"),

        headers: {
          ...getHeaders(),
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          "success": true,
          "data": Customer.fromJson(data['data']),
          "message": "Success",
        };
      } else {
        return {
          "success": false,
          "message": "Failed to fetch customer",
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
  // CREATE CUSTOMER
  // ==========================
  Future<Map<String, dynamic>> createCustomer({
    required String token,
    required String username,
    required String password,
    required String customerNumber,
    required String name,
    required String phone,
    required String address,
    required int serviceId,
  }) async {

    try {
      final body = {
        "username": username,
        "password": password,
        "customer_number": customerNumber,
        "name": name,
        "phone": phone,
        "address": address,
        "service_id": serviceId,
      };

      final response = await http.post(
        Uri.parse("$baseUrl/customers"),
        headers: {
          ...getHeaders(),
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final customerData = data['data'] is List ? (data['data'].isNotEmpty ? data['data'][0] : null) : data['data'];
        return {
          "success": true,
          "data": customerData != null ? Customer.fromJson(customerData) : null,
          "message": data['message'] ?? "Customer created successfully",
        };
      } else {
        return {
          "success": false,
          "message": "Failed to create customer: ${response.statusCode}",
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
  // UPDATE CUSTOMER
  // ==========================
  Future<Map<String, dynamic>> updateCustomer({
    required String token,
    required String customerId,
    String? customerNumber,
    String? name,
    String? phone,
    String? address,
    int? serviceId,
  }) async {

    try {
      final body = <String, dynamic>{};

      if (customerNumber != null) body["customer_number"] = customerNumber;
      if (name != null) body["name"] = name;
      if (phone != null) body["phone"] = phone;
      if (address != null) body["address"] = address;
      if (serviceId != null) body["service_id"] = serviceId;

      final response = await http.patch(
        Uri.parse("$baseUrl/customers/$customerId"),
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
          "data": Customer.fromJson(data['data']),
          "message": data['message'] ?? "Customer updated successfully",
        };
      } else {
        return {
          "success": false,
          "message": "Failed to update customer: ${response.statusCode}",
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
  // DELETE CUSTOMER
  // ==========================
  Future<Map<String, dynamic>> deleteCustomer({
    required String token,
    required String customerId,
  }) async {

    try {

      final response = await http.delete(
        Uri.parse("$baseUrl/customers/$customerId"),

        headers: {
          ...getHeaders(),
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        return {
          "success": true,
          "message": "Customer deleted successfully",
        };
      } else {
        return {
          "success": false,
          "message": "Failed to delete customer",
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
  // SEARCH CUSTOMERS
  // ==========================
  Future<Map<String, dynamic>> searchCustomers({
    required String token,
    required String query,
  }) async {

    try {

      final response = await http.get(
        Uri.parse("$baseUrl/customers/search?q=$query"),

        headers: {
          ...getHeaders(),
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final decodedBody = jsonDecode(response.body);
        print("SEARCH CUSTOMERS RESPONSE: $decodedBody");

        List<dynamic> listData = [];
        if (decodedBody is Map<String, dynamic> && decodedBody.containsKey('data')) {
          listData = decodedBody['data'] is List ? decodedBody['data'] : [];
        } else if (decodedBody is List) {
          listData = decodedBody;
        }

        return {
          "success": true,
          "data": listData.map<Customer>((customer) {
            try {
              return Customer.fromJson(customer);
            } catch (e) {
              print("Error parsing search customer: $e, data: $customer");
              rethrow;
            }
          }).toList(),
          "message": decodedBody is Map ? (decodedBody['message'] ?? "Success") : "Success",
        };
      } else {
        print("SEARCH CUSTOMERS FAILED: ${response.statusCode} - ${response.body}");
        return {
          "success": false,
          "data": [],
          "message": "Failed to search customers",
        };
      }

    } catch (e) {
      print("SEARCH CUSTOMERS ERROR: $e");
      return {
        "success": false,
        "data": [],
        "message": e.toString(),
      };
    }
  }
}