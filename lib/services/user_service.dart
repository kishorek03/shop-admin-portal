import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shop_admin_portal/models/user.dart';
import 'package:shop_admin_portal/services/auth_service.dart';

class UserService {
  final String _baseUrl = 'http://localhost:8080/api/user';
  final AuthService _authService;

  UserService(this._authService);

  Future<List<User>> getAllUsers() async {
    try {
      final token = await _authService.getAccessToken();
      if (token == null) {
        throw Exception('No access token available');
      }

      final response = await http.get(
        Uri.parse(_baseUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final List<dynamic> list =
            decoded is List ? decoded : (decoded['data'] as List<dynamic>? ?? []);
        return list.map((item) => User.fromJson(item as Map<String, dynamic>)).toList();
      } else {
        debugPrint('Failed to fetch users: ${response.statusCode}');
        throw Exception('Failed to fetch users: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching users: $e');
      rethrow;
    }
  }

  Future<User> createUser(User user) async {
    try {
      final token = await _authService.getAccessToken();
      if (token == null) {
        throw Exception('No access token available');
      }

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(user.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final Map<String, dynamic> obj =
            jsonData is Map<String, dynamic> && jsonData.containsKey('data')
                ? (jsonData['data'] as Map<String, dynamic>)
                : (jsonData as Map<String, dynamic>);
        return User.fromJson(obj);
      } else {
        throw Exception('Failed to create user: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating user: $e');
    }
  }

  Future<User> updateUser(int id, User updatedUser) async {
    try {
      final token = await _authService.getAccessToken();
      if (token == null) {
        throw Exception('No access token available');
      }

      final response = await http.put(
        Uri.parse('$_baseUrl/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(updatedUser.toJson()),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final Map<String, dynamic> obj =
            jsonData is Map<String, dynamic> && jsonData.containsKey('data')
                ? (jsonData['data'] as Map<String, dynamic>)
                : (jsonData as Map<String, dynamic>);
        return User.fromJson(obj);
      } else {
        throw Exception('Failed to update user: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating user: $e');
    }
  }

  Future<void> deleteUser(int id) async {
    try {
      final token = await _authService.getAccessToken();
      if (token == null) {
        throw Exception('No access token available');
      }

      final response = await http.delete(
        Uri.parse('$_baseUrl/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete user: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting user: $e');
    }
  }

  // Removed test data fallback per requirement
}
