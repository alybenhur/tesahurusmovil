// lib/shared/services/password_reset_api_service.dart
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../models/password_reset_models.dart';

class PasswordResetApiService {
  // ✅ Usar la misma baseUrl que auth_api_service.dart
  static const String baseUrl = 'https://tesaurusbacked.onrender.com';

  // ✅ PASO 1: Solicitar código de verificación por email
  static Future<PasswordResetResponse> requestPasswordReset(PasswordResetRequest request) async {
    try {
      debugPrint('🚀 Password reset request - URL: $baseUrl/password-reset/request');
      debugPrint('📤 Request data: ${jsonEncode(request.toJson())}');

      final response = await http.post(
        Uri.parse('$baseUrl/password-reset/request'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(request.toJson()),
      );

      debugPrint('🔥 Response status: ${response.statusCode}');
      debugPrint('🔥 Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return PasswordResetResponse.fromJson(data);
      } else {
        // Manejar diferentes códigos de error
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Error al solicitar código de verificación');
      }
    } catch (e) {
      debugPrint('❌ Network error in requestPasswordReset: $e');
      throw Exception('Error de conexión: $e');
    }
  }

  // ✅ PASO 2: Verificar el código de 4 dígitos
  static Future<PasswordResetVerifyResponse> verifyPasswordResetCode(PasswordResetVerifyRequest request) async {
    try {
      debugPrint('🚀 Verify code request - URL: $baseUrl/password-reset/verify');
      debugPrint('📤 Request data: ${jsonEncode(request.toJson())}');

      final response = await http.post(
        Uri.parse('$baseUrl/password-reset/verify'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(request.toJson()),
      );

      debugPrint('🔥 Response status: ${response.statusCode}');
      debugPrint('🔥 Response body: ${response.body}');

      // ✅ IMPORTANTE: Tanto códigos válidos como inválidos pueden retornar 200
      // La validez se determina por el campo "isValid" en la respuesta
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return PasswordResetVerifyResponse.fromJson(data);
      } else {
        // Si hay error HTTP, crear respuesta de error
        final errorData = jsonDecode(response.body);
        return PasswordResetVerifyResponse(
          message: errorData['message'] ?? 'Error al verificar código',
          isValid: false,
          canProceed: false,
          attemptsRemaining: 0,
        );
      }
    } catch (e) {
      debugPrint('❌ Network error in verifyPasswordResetCode: $e');
      // Retornar respuesta de error en lugar de throw Exception
      return PasswordResetVerifyResponse(
        message: 'Error de conexión: $e',
        isValid: false,
        canProceed: false,
        attemptsRemaining: 0,
      );
    }
  }

  // ✅ PASO 3: Confirmar cambio de contraseña
  static Future<PasswordResetConfirmResponse> confirmPasswordReset(PasswordResetConfirmRequest request) async {
    try {
      debugPrint('🚀 Confirm password reset - URL: $baseUrl/password-reset/confirm');
      debugPrint('📤 Request data: ${jsonEncode({
        'email': request.email,
        'token': request.token,
        // No loguear las contraseñas por seguridad
        'newPassword': '[HIDDEN]',
        'confirmPassword': '[HIDDEN]'
      })}');

      final response = await http.post(
        Uri.parse('$baseUrl/password-reset/confirm'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(request.toJson()),
      );

      debugPrint('🔥 Response status: ${response.statusCode}');
      debugPrint('🔥 Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return PasswordResetConfirmResponse.fromJson(data);
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Error al cambiar contraseña');
      }
    } catch (e) {
      debugPrint('❌ Network error in confirmPasswordReset: $e');
      throw Exception('Error de conexión: $e');
    }
  }

  // ✅ UTILITY: Validar formato de email
  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  // ✅ UTILITY: Validar código de 4 dígitos
  static bool isValidResetCode(String code) {
    return RegExp(r'^\d{4}$').hasMatch(code);
  }

  // ✅ UTILITY: Validar contraseña (personalizable según tus reglas)
  static bool isValidPassword(String password) {
    // Mínimo 6 caracteres (ajusta según tus reglas)
    return password.length >= 6;
  }

  // ✅ UTILITY: Validar que las contraseñas coincidan
  static bool doPasswordsMatch(String password, String confirmPassword) {
    return password == confirmPassword;
  }
}