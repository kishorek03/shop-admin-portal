import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shop_admin_portal/models/sale.dart';
import 'package:shop_admin_portal/services/auth_service.dart';

class SaleService {
  final String _baseUrl = 'http://localhost:8080/api/sales';
  final AuthService _authService;

  SaleService(this._authService);

  Future<List<Sale>> getAllSales() async {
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
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> list = _parseSalesListFromBody(response.body);
        return list.map((item) => Sale.fromJson(item as Map<String, dynamic>)).toList();
      } else {
        debugPrint('Failed to fetch sales: ${response.statusCode}');
        throw Exception('Failed to fetch sales: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching sales: $e');
      rethrow;
    }
  }

  Future<Sale> getSaleById(int id) async {
    try {
      final token = await _authService.getAccessToken();
      if (token == null) {
        throw Exception('No access token available');
      }

      final response = await http.get(
        Uri.parse('$_baseUrl/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        // Support both direct object and wrapped { data: {...} }
        final Map<String, dynamic> obj =
            jsonData is Map<String, dynamic> && jsonData.containsKey('data')
                ? (jsonData['data'] as Map<String, dynamic>)
                : (jsonData as Map<String, dynamic>);
        return Sale.fromJson(obj);
      } else {
        throw Exception('Failed to fetch sale: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching sale: $e');
    }
  }

  Future<List<Sale>> filterSales(
    DateTime? startDate,
    DateTime? endDate,
    int? productId,
    int? flavourId,
    bool? parcel,
  ) async {
    try {
      final token = await _authService.getAccessToken();
      if (token == null) {
        throw Exception('No access token available');
      }

      final queryParams = <String, String>{};
      if (startDate != null) queryParams['startDate'] = startDate.toIso8601String();
      if (endDate != null) queryParams['endDate'] = endDate.toIso8601String();
      if (productId != null) queryParams['productId'] = productId.toString();
      if (flavourId != null) queryParams['flavourId'] = flavourId.toString();
      if (parcel != null) queryParams['parcel'] = parcel.toString();

      final uri = Uri.parse('$_baseUrl/fetch').replace(queryParameters: queryParams);
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final list = _parseSalesListFromBody(response.body);
        return list.map((item) => Sale.fromJson(item as Map<String, dynamic>)).toList();
      } else {
        throw Exception('Failed to filter sales: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error filtering sales: $e');
    }
  }

  Future<Sale> updateSale(int id, Sale updatedSale) async {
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
        body: json.encode(updatedSale.toJson()),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return Sale.fromJson(jsonData);
      } else {
        throw Exception('Failed to update sale: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating sale: $e');
    }
  }

  Future<void> deleteSale(int id) async {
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
        throw Exception('Failed to delete sale: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting sale: $e');
    }
  }

}

extension on SaleService {
  // Robustly parse API bodies that may include wrappers or extra characters
  List<dynamic> _parseSalesListFromBody(String body) {
    try {
      final decoded = json.decode(body);
      return _extractList(decoded);
    } on FormatException catch (e) {
      debugPrint('Primary JSON decode failed for sales: $e');
      // Attempt to trim any non-JSON noise before/after the root
      final trimmed = body.trim().replaceFirst('\uFEFF', '');
      // If there's an array root, pick from first '[' to last ']'
      final firstBracket = trimmed.indexOf('[');
      final lastBracket = trimmed.lastIndexOf(']');
      if (firstBracket != -1 && lastBracket != -1 && lastBracket > firstBracket) {
        final arraySlice = trimmed.substring(firstBracket, lastBracket + 1);
        try {
          final decoded = json.decode(arraySlice);
          return decoded is List ? decoded : [];
        } catch (_) {/* fallthrough */}
      }
      // If there's an object root, pick from first '{' to last '}' then extract list-like fields
      final firstBrace = trimmed.indexOf('{');
      final lastBrace = trimmed.lastIndexOf('}');
      if (firstBrace != -1 && lastBrace != -1 && lastBrace > firstBrace) {
        final objSlice = trimmed.substring(firstBrace, lastBrace + 1);
        try {
          final decoded = json.decode(objSlice);
          return _extractList(decoded);
        } catch (_) {/* fallthrough */}
      }
      // Give up with empty list; caller will handle as no data
      return [];
    }
  }

  List<dynamic> _extractList(dynamic decoded) {
    if (decoded is List) return decoded;
    if (decoded is Map<String, dynamic>) {
      for (final key in const ['data', 'content', 'items', 'results']) {
        final val = decoded[key];
        if (val is List) return val;
      }
    }
    return [];
  }
}
