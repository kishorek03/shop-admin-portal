import 'dart:convert';

class AuthResponse {
  final String accessToken;
  final String refreshToken;
  final String username;
  final String role;

  AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.username,
    required this.role,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    // Handle different possible field names and null values
    final accessToken = json['accessToken'] ?? 
                       json['access_token'] ?? 
                       json['token'] ?? 
                       json['jwt'] ?? 
                       '';
    
    final refreshToken = json['refreshToken'] ?? 
                        json['refresh_token'] ?? 
                        json['refreshToken'] ?? 
                        '';
    
    // Extract username and role from JWT token if not provided directly
    String username = json['username'] ?? 
                    json['user'] ?? 
                    json['name'] ?? 
                    json['email'] ?? 
                    '';
    
    String role = json['role'] ?? 
                json['userRole'] ?? 
                json['authority'] ?? 
                json['permission'] ?? 
                '';

    // If username and role are not in response, try to extract from JWT token
    if (username.isEmpty || role.isEmpty) {
      try {
        final jwtData = _extractJwtData(accessToken);
        if (username.isEmpty) {
          username = jwtData['sub'] ?? jwtData['username'] ?? 'Admin';
        }
        if (role.isEmpty) {
          final roles = jwtData['roles'] ?? jwtData['authorities'] ?? [];
          if (roles.isNotEmpty) {
            role = roles.first.toString().replaceAll('ROLE_', '');
          } else {
            role = 'ROLE_SUPERADMIN';
          }
        }
      } catch (e) {
        // Fallback values if JWT parsing fails
        username = username.isEmpty ? 'Admin' : username;
        role = role.isEmpty ? 'ADMIN' : role;
      }
    }

    // Validate required fields
    if (accessToken.isEmpty) {
      throw Exception('Access token is required but was not provided');
    }

    return AuthResponse(
      accessToken: accessToken,
      refreshToken: refreshToken,
      username: username,
      role: role,
    );
  }

  // Helper method to extract data from JWT token
  static Map<String, dynamic> _extractJwtData(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        throw Exception('Invalid JWT token format');
      }
      
      final payload = parts[1];
      // Add padding if needed
      final paddedPayload = payload + '=' * (4 - payload.length % 4);
      final decoded = utf8.decode(base64Url.decode(paddedPayload));
      return json.decode(decoded);
    } catch (e) {
      throw Exception('Failed to decode JWT token: $e');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'username': username,
      'role': role,
    };
  }

  @override
  String toString() {
    return 'AuthResponse(accessToken: ${accessToken.isNotEmpty ? '***' : 'null'}, refreshToken: ${refreshToken.isNotEmpty ? '***' : 'null'}, username: $username, role: $role)';
  }
}