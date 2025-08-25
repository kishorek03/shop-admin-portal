import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shop_admin_portal/models/expense.dart';
import 'package:shop_admin_portal/services/auth_service.dart';

class ExpenseService {
  final String _baseUrl = 'http://localhost:8080/api/expenses';
  final AuthService _authService;

  ExpenseService(this._authService);

  Future<List<Expense>> getAllExpenses({DateTime? start, DateTime? end}) async {
    try {
      final token = await _authService.getAccessToken();
      if (token == null) {
        throw Exception('No access token available');
      }

      // Default range: current month if not provided
      final DateTime now = DateTime.now();
      final DateTime defaultStart = DateTime(now.year, now.month, 1);
      final DateTime defaultEnd = DateTime(now.year, now.month + 1, 1).subtract(const Duration(seconds: 1));

      final queryParams = <String, String>{
        'start': (start ?? defaultStart).toIso8601String(),
        'end': (end ?? defaultEnd).toIso8601String(),
      };

      // Primary endpoint
      final uri = Uri.parse(_baseUrl).replace(queryParameters: queryParams);
      http.Response response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      // If server error, try common alternative paths
      if (response.statusCode >= 500) {
        final alternatives = <String>[
          // Often pluralization mismatches or missing "/api"
          (_baseUrl.endsWith('/') ? '${_baseUrl}all' : '$_baseUrl/all') + '?start=${queryParams['start']}&end=${queryParams['end']}',
          _baseUrl.replaceAll('/api/expenses', '/api/expense') + '?start=${queryParams['start']}&end=${queryParams['end']}',
          _baseUrl.replaceAll('/api/expenses', '/expenses') + '?start=${queryParams['start']}&end=${queryParams['end']}',
        ];
        for (final alt in alternatives) {
          try {
            final altResp = await http.get(
              Uri.parse(alt),
              headers: {
                'Authorization': 'Bearer $token',
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
            );
            if (altResp.statusCode == 200) {
              response = altResp;
              break;
            }
          } catch (_) {
            // Ignore and keep trying
          }
        }
      }

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final List<dynamic> list = decoded is List
            ? decoded
            : (decoded['data'] as List<dynamic>? ?? []);
        return list
            .map((item) => Expense.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        debugPrint('Failed to fetch expenses: ${response.statusCode}');
        throw Exception('Failed to fetch expenses: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching expenses: $e');
      rethrow;
    }
  }

  Future<Expense> createExpense(Expense expense) async {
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
        body: json.encode(expense.toJson()),
      );

      if (response.statusCode == 201) {
        final jsonData = json.decode(response.body);
        return Expense.fromJson(jsonData);
      } else {
        throw Exception('Failed to create expense: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating expense: $e');
    }
  }

  Future<Expense> updateExpense(int id, Expense updatedExpense) async {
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
        body: json.encode(updatedExpense.toJson()),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return Expense.fromJson(jsonData);
      } else {
        throw Exception('Failed to update expense: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating expense: $e');
    }
  }

  Future<void> deleteExpense(int id) async {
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
        throw Exception('Failed to delete expense: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting expense: $e');
    }
  }

  // Removed sample data fallback per requirement
}
