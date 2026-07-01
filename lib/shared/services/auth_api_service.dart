// lib/shared/services/auth_api_service.dart
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../models/user_models.dart'; // ✅ Importar todas las clases desde user_models

class AuthApiService {
  //static const String baseUrl = 'http://localhost:3000';
  static const String baseUrl = 'https://tesaurusbacked.onrender.com'; // ✅ CAMBIA POR TU URL

  // ✅ CORREGIDO: Usar LoginRequest de user_models.dart
  static Future<AuthResponse> login(LoginRequest request) async {
    try {
      debugPrint('🚀 Login attempt - URL: $baseUrl/auth/login');
      debugPrint('📤 Login request: ${jsonEncode(request.toJson())}');

      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(request.toJson()),
      );

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return AuthResponse.fromJson(data);
      } else {
        throw Exception('Login failed: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // ✅ CORREGIDO: Usar CreateUserRequest de user_models.dart
  static Future<AuthResponse> register(CreateUserRequest request) async {
    try {
      debugPrint('🚀 Register attempt - URL: $baseUrl/auth/register');
      debugPrint('📤 Register request: ${jsonEncode(request.toJson())}');

      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(request.toJson()),
      );

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return AuthResponse.fromJson(data);
      } else {
        throw Exception('Registration failed: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<User> getCurrentUser(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/auth/me'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return User.fromJson(data);
      } else {
        throw Exception('Failed to get user: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<Map<String, String>> refreshToken(String refreshToken, String userId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/refresh'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'refreshToken': refreshToken,
          'userId': userId,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'accessToken': data['accessToken'] ?? data['token'],
          'refreshToken': data['refreshToken'],
        };
      } else {
        throw Exception('Token refresh failed: ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  static Future<void> logout(String token) async {
    try {
      await http.post(
        Uri.parse('$baseUrl/auth/logout'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
    } catch (e) {
      // Log error but don't throw - logout should always succeed locally
      print('Logout error: $e');
    }
  }
}

// ✅ NUEVA: AuthResponse solo en este archivo (no duplicada)
class AuthResponse {
  final User user;
  final String token;
  final String? refreshToken;

  AuthResponse({
    required this.user,
    required this.token,
    this.refreshToken,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    try {
      print('🔄 Creating AuthResponse from: $json');

      // ✅ Verificar estructura
      if (json['user'] == null) {
        throw Exception('User data is missing from response');
      }

      // ✅ Manejar diferentes nombres de token según tu backend
      String? token = json['token'] ??
          json['accessToken'] ??
          json['refreshToken']; // ✅ Como último recurso

      if (token == null) {
        throw Exception('Token is missing from response');
      }

      // ✅ RefreshToken puede tener diferentes nombres
      String? refreshToken = json['refreshToken'] ??
          json['refresh_token'] ??
          token; // ✅ Usar el mismo token como fallback

      return AuthResponse(
        user: User.fromJson(json['user']),
        token: token,
        refreshToken: refreshToken,
      );
    } catch (e) {
      print('❌ Error creating AuthResponse: $e');
      print('🔍 JSON structure: $json');
      rethrow;
    }
  }
}