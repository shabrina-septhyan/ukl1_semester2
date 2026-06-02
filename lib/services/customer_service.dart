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
        final data = jsonDecode(response.body);
        return {
          "success": true,
          "data": (data['data'] as List)
              .map<Customer>((customer) => Customer.fromJson(customer))
              .toList(),
          "message": data['message'] ?? "Success",
        };
      } else {
        return {
          "success": false,
          "data": [],
          "message": "Failed to fetch customers",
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
    required String name,
    required String phone,
    required String address,
    required String email,
    required String accountNumber,
    String? meterNumber,
  }) async {

    try {

      final body = {
        "name": name,
        "phone": phone,
        "address": address,
        "email": email,
        "account_number": accountNumber,
      };

      if (meterNumber != null) {
        body["meter_number"] = meterNumber;
      }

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
        return {
          "success": true,
          "data": Customer.fromJson(data['data']),
          "message": data['message'] ?? "Customer created successfully",
        };
      } else {
        return {
          "success": false,
          "message": "Failed to create customer",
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
    String? name,
    String? phone,
    String? address,
    String? email,
    String? accountNumber,
    String? meterNumber,
  }) async {

    try {

      final body = <String, dynamic>{};

      if (name != null) body["name"] = name;
      if (phone != null) body["phone"] = phone;
      if (address != null) body["address"] = address;
      if (email != null) body["email"] = email;
      if (accountNumber != null) body["account_number"] = accountNumber;
      if (meterNumber != null) body["meter_number"] = meterNumber;

      final response = await http.put(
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
          "message": "Failed to update customer",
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
        final data = jsonDecode(response.body);
        return {
          "success": true,
          "data": (data['data'] as List)
              .map<Customer>((customer) => Customer.fromJson(customer))
              .toList(),
          "message": "Success",
        };
      } else {
        return {
          "success": false,
          "data": [],
          "message": "Failed to search customers",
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