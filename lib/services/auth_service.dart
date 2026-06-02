import 'dart:convert';

import 'package:http/http.dart' as http;

import 'url.dart';

class AuthService {

  // ==========================
  // REGISTER ADMIN
  // ==========================
  Future<Map<String, dynamic>> registerAdmin({
    required String username,
    required String password,
    required String name,
    required String phone,
  }) async {

    try {

      final response = await http.post(
        Uri.parse("$baseUrl/admins"),

        headers: getHeaders(),

        body: jsonEncode({
          "username": username,
          "password": password,
          "name": name,
          "phone": phone,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        return {
          "success": false,
          "message": "Failed to register admin: ${response.statusCode}",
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
  // LOGIN
  // ==========================
  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {

    try {

      final response = await http.post(
        Uri.parse("$baseUrl/auth"),

        headers: getHeaders(),

        body: jsonEncode({
          "username": username,
          "password": password,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        
        // Handle different response formats
        if (data is Map<String, dynamic>) {
          // If response already has success field, return as is
          if (data.containsKey('success')) {
            return data;
          }
          // If response doesn't have success field, assume success
          return {
            "success": true,
            ...data,
          };
        }
        
        return {
          "success": true,
          "data": data,
        };
      } else {
        return {
          "success": false,
          "message": "Login gagal: ${response.statusCode}",
          "statusCode": response.statusCode,
          "responseBody": response.body,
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
  // REGISTER CUSTOMER
  // ==========================
  Future<Map<String, dynamic>> registerCustomer({
    required String username,
    required String password,
    required String name,
    required String phone,
    required String email,
    required String address,
  }) async {

    try {

      final response = await http.post(
        Uri.parse("$baseUrl/customers"),

        headers: getHeaders(),

        body: jsonEncode({
          "username": username,
          "password": password,
          "name": name,
          "phone": phone,
          "email": email,
          "address": address,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        return {
          "success": false,
          "message": "Failed to register customer",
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
  // LOGOUT
  // ==========================
  Future<Map<String, dynamic>> logout({
    required String token,
  }) async {

    try {

      final response = await http.post(
        Uri.parse("$baseUrl/auth/logout"),

        headers: {
          ...getHeaders(),
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          "success": false,
          "message": "Logout gagal",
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
  // GET CURRENT USER
  // ==========================
  Future<Map<String, dynamic>> getCurrentUser({
    required String token,
  }) async {

    try {

      final response = await http.get(
        Uri.parse("$baseUrl/auth/me"),

        headers: {
          ...getHeaders(),
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          "success": false,
          "message": "Failed to get current user",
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
  // UPDATE PROFILE
  // ==========================
  Future<Map<String, dynamic>> updateProfile({
    required String token,
    required String name,
    required String phone,
    String? email,
  }) async {

    try {

      final body = {
        "name": name,
        "phone": phone,
      };

      if (email != null) {
        body["email"] = email;
      }

      final response = await http.put(
        Uri.parse("$baseUrl/auth/profile"),

        headers: {
          ...getHeaders(),
          "Authorization": "Bearer $token",
        },

        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          "success": false,
          "message": "Failed to update profile",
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
  // CHANGE PASSWORD
  // ==========================
  Future<Map<String, dynamic>> changePassword({
    required String token,
    required String oldPassword,
    required String newPassword,
  }) async {

    try {

      final response = await http.post(
        Uri.parse("$baseUrl/auth/change-password"),

        headers: {
          ...getHeaders(),
          "Authorization": "Bearer $token",
        },

        body: jsonEncode({
          "old_password": oldPassword,
          "new_password": newPassword,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          "success": false,
          "message": "Failed to change password",
        };
      }

    } catch (e) {

      return {
        "success": false,
        "message": e.toString(),
      };
    }
  }
}