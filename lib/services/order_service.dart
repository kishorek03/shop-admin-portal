import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shop_admin_portal/models/order.dart';
import 'package:shop_admin_portal/services/auth_service.dart';

class OrderService {
  final String _baseUrl = 'http://localhost:8080/api/orders';
  final AuthService _authService;

  OrderService(this._authService);

  Future<List<Order>> getAllOrders() async {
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
        return list.map((item) => Order.fromJson(item as Map<String, dynamic>)).toList();
      } else {
        debugPrint('Failed to fetch orders: ${response.statusCode}');
        throw Exception('Failed to fetch orders: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching orders: $e');
      rethrow;
    }
  }

  Future<Order> getOrderById(int id) async {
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
        final Map<String, dynamic> obj =
            jsonData is Map<String, dynamic> && jsonData.containsKey('data')
                ? (jsonData['data'] as Map<String, dynamic>)
                : (jsonData as Map<String, dynamic>);
        return Order.fromJson(obj);
      } else {
        throw Exception('Failed to fetch order: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching order: $e');
    }
  }

  Future<List<OrderSummary>> getOrderSummaries(DateTime start, DateTime end) async {
    try {
      final token = await _authService.getAccessToken();
      if (token == null) {
        throw Exception('No access token available');
      }

      final queryParams = {
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
      };

      final uri = Uri.parse('$_baseUrl/summary').replace(queryParameters: queryParams);
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['data'] != null) {
          final List<dynamic> summariesData = jsonData['data'];
          return summariesData.map((json) => OrderSummary.fromJson(json)).toList();
        }
        return [];
      } else {
        throw Exception('Failed to fetch order summaries: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching order summaries: $e');
    }
  }

  Future<Order> createOrder(Order order) async {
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
        body: json.encode(order.toJson()),
      );

      if (response.statusCode == 201) {
        final jsonData = json.decode(response.body);
        return Order.fromJson(jsonData);
      } else {
        throw Exception('Failed to create order: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating order: $e');
    }
  }

  Future<Order> updateOrder(int id, Order updatedOrder) async {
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
        body: json.encode(updatedOrder.toJson()),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return Order.fromJson(jsonData);
      } else {
        throw Exception('Failed to update order: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating order: $e');
    }
  }

  Future<void> deleteOrder(int id) async {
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
        throw Exception('Failed to delete order: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting order: $e');
    }
  }

  // Removed sample data fallback per requirement
}

class OrderSummary {
  final int? id;
  final String? orderNumber;
  final String? customerName;
  final double? totalAmount;
  final String? status;
  final DateTime? orderDate;

  OrderSummary({
    this.id,
    this.orderNumber,
    this.customerName,
    this.totalAmount,
    this.status,
    this.orderDate,
  });

  factory OrderSummary.fromJson(Map<String, dynamic> json) {
    return OrderSummary(
      id: json['id'],
      orderNumber: json['orderNumber'],
      customerName: json['customerName'],
      totalAmount: json['totalAmount']?.toDouble(),
      status: json['status'],
      orderDate: json['orderDate'] != null 
          ? DateTime.parse(json['orderDate']) 
          : null,
    );
  }
}
