import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shop_admin_portal/models/auth_response.dart';

class AuthService extends ChangeNotifier {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final String _baseUrl = 'http://localhost:8080/api/auth';
  
  bool _isLoggedIn = false;
  String? _username;
  String? _role;

  bool get isLoggedIn => _isLoggedIn;
  String? get username => _username;
  String? get role => _role;

  AuthService() {
    _initializeAuthState();
  }

  Future<void> _initializeAuthState() async {
    await _checkAuthState();
  }

  Future<void> _checkAuthState() async {
    try {
      final token = await _storage.read(key: 'access_token');
      final storedUsername = await _storage.read(key: 'username');
      final storedRole = await _storage.read(key: 'role');
      
      _isLoggedIn = token != null && token.isNotEmpty;
      _username = storedUsername;
      _role = storedRole;
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error checking auth state: $e');
      _isLoggedIn = false;
      _username = null;
      _role = null;
      notifyListeners();
    }
  }

  Future<AuthResponse> login(String username, String password) async {
    try {
      debugPrint('Making login request to: $_baseUrl/login');
      debugPrint('Request body: {"username": "$username", "password": "***"}');
      
      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'username': username,
          'password': password,
        }),
      );

      debugPrint('Response status code: ${response.statusCode}');
      debugPrint('Response headers: ${response.headers}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        debugPrint('Parsed response body: $responseBody');
        
        // Try to create AuthResponse with fallback approach
        AuthResponse authResponse;
        try {
          if (responseBody is Map<String, dynamic>) {
            // Check if response has a 'data' wrapper
            if (responseBody.containsKey('data')) {
              debugPrint('Response has data wrapper: ${responseBody['data']}');
              authResponse = AuthResponse.fromJson(responseBody['data']);
            } else {
              debugPrint('Response is direct: $responseBody');
              authResponse = AuthResponse.fromJson(responseBody);
            }
          } else {
            throw Exception('Invalid response format: expected Map but got ${responseBody.runtimeType}');
          }
        } catch (parseError) {
          debugPrint('Failed to parse response with standard format: $parseError');
          debugPrint('Attempting fallback parsing...');
          
          // Fallback: try to extract fields manually
          authResponse = _createAuthResponseFromFallback(responseBody, username);
        }
        
        debugPrint('Successfully created AuthResponse: ${authResponse.toString()}');
        
        await _saveAuthData(authResponse);
        
        // Update local state
        _isLoggedIn = true;
        _username = authResponse.username;
        _role = authResponse.role;
        
        debugPrint('Updated local state - isLoggedIn: $_isLoggedIn, username: $_username, role: $_role');
        
        // Notify listeners about the state change
        notifyListeners();
        
        return authResponse;
      } else {
        final errorBody = json.decode(response.body);
        String errorMessage = 'Login failed: ${response.statusCode}';
        
        if (errorBody is Map<String, dynamic>) {
          if (errorBody.containsKey('message')) {
            errorMessage = errorBody['message'];
          } else if (errorBody.containsKey('error')) {
            errorMessage = errorBody['error'];
          }
        }
        
        debugPrint('Login failed with error: $errorMessage');
        throw Exception(errorMessage);
      }
    } catch (e) {
      debugPrint('Login error: $e');
      rethrow;
    }
  }

  // Fallback method to create AuthResponse from various response formats
  AuthResponse _createAuthResponseFromFallback(dynamic responseBody, String username) {
    debugPrint('Using fallback parsing for response: $responseBody');
    
    String accessToken = '';
    String refreshToken = '';
    String userRole = 'USER';
    
    if (responseBody is Map<String, dynamic>) {
      // Try to find access token in various possible locations
      accessToken = responseBody['accessToken'] ?? 
                   responseBody['access_token'] ?? 
                   responseBody['token'] ?? 
                   responseBody['jwt'] ?? 
                   responseBody['authToken'] ?? 
                   responseBody['bearer'] ?? 
                   '';
      
      // Try to find refresh token
      refreshToken = responseBody['refreshToken'] ?? 
                    responseBody['refresh_token'] ?? 
                    responseBody['refresh'] ?? 
                    '';
      
      // Try to find role
      userRole = responseBody['role'] ?? 
                responseBody['userRole'] ?? 
                responseBody['authority'] ?? 
                responseBody['permission'] ?? 
                responseBody['type'] ?? 
                'USER';
    }
    
    // If still no access token, throw error
    if (accessToken.isEmpty) {
      throw Exception('Could not find access token in response. Available keys: ${responseBody is Map ? responseBody.keys.toList() : 'Not a map'}');
    }
    
    debugPrint('Fallback parsing result - accessToken: ${accessToken.isNotEmpty ? '***' : 'null'}, refreshToken: ${refreshToken.isNotEmpty ? '***' : 'null'}, username: $username, role: $userRole');
    
    return AuthResponse(
      accessToken: accessToken,
      refreshToken: refreshToken,
      username: username,
      role: userRole,
    );
  }

  Future<void> _saveAuthData(AuthResponse authResponse) async {
    try {
      debugPrint('Saving auth data to secure storage...');
      await _storage.write(key: 'access_token', value: authResponse.accessToken);
      await _storage.write(key: 'refresh_token', value: authResponse.refreshToken);
      await _storage.write(key: 'username', value: authResponse.username);
      await _storage.write(key: 'role', value: authResponse.role);
      debugPrint('Auth data saved successfully');
    } catch (e) {
      debugPrint('Error saving auth data: $e');
      throw Exception('Failed to save authentication data');
    }
  }

  Future<String?> getAccessToken() async {
    try {
      return await _storage.read(key: 'access_token');
    } catch (e) {
      debugPrint('Error getting access token: $e');
      return null;
    }
  }

  Future<void> logout() async {
    try {
      await _storage.delete(key: 'access_token');
      await _storage.delete(key: 'refresh_token');
      await _storage.delete(key: 'username');
      await _storage.delete(key: 'role');
      
      // Update local state
      _isLoggedIn = false;
      _username = null;
      _role = null;
      
      // Notify listeners about the state change
      notifyListeners();
    } catch (e) {
      debugPrint('Error during logout: $e');
      // Even if storage fails, update the local state
      _isLoggedIn = false;
      _username = null;
      _role = null;
      notifyListeners();
    }
  }

  // Method to clear all stored data (useful for testing)
  Future<void> clearAllData() async {
    try {
      await _storage.deleteAll();
      
      // Update local state
      _isLoggedIn = false;
      _username = null;
      _role = null;
      
      // Notify listeners about the state change
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing data: $e');
    }
  }
}