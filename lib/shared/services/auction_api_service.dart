// lib/shared/services/auction_api_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/auction_models.dart';

class AuctionApiService {
  // Usar la misma baseUrl que sponsor_api_service.dart
  static const String baseUrl = 'https://tesaurusbacked.onrender.com';

  /// Obtiene los resultados de subasta para un juego específico
  /// Endpoint: GET /game/:gameId/results
  static Future<GameAuctionResponse> getGameAuctionResults(
      String gameId, {
        required String token,
      }) async {
    try {
      debugPrint('🚀 Get game auction results - URL: $baseUrl/game/$gameId/results');

      // Validar parámetros
      if (gameId.trim().isEmpty) {
        throw Exception('ID del juego es requerido');
      }

      if (token.trim().isEmpty) {
        throw Exception('Token de autenticación es requerido');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/game/$gameId/results'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      // Manejar respuesta exitosa (200)
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);

        try {
          final gameAuctionResults = GameAuctionResults.fromJson(jsonData);
          final successResponse = GameAuctionResponse.success(gameAuctionResults);

          debugPrint('✅ Resultados de subasta obtenidos exitosamente');
          debugPrint('   - Tiene subasta: ${successResponse.hasAuction}');
          debugPrint('   - Total pistas: ${gameAuctionResults.totalClues}');
          debugPrint('   - Pistas ganadas: ${gameAuctionResults.wonClues}');

          return successResponse;
        } catch (parseError) {
          debugPrint('❌ Error parseando respuesta exitosa: $parseError');
          throw Exception('Error al procesar datos de subasta: $parseError');
        }
      }

      // Manejar error 404 (no hay subasta)
      if (response.statusCode == 404) {
        debugPrint('ℹ️ No hay subasta configurada para este juego');

        try {
          final Map<String, dynamic> errorData = jsonDecode(response.body);
          final auctionError = AuctionError.fromJson(errorData);
          return GameAuctionResponse.noAuction(auctionError);
        } catch (parseError) {
          debugPrint('⚠️ Error parseando respuesta 404: $parseError');
          // Crear error genérico si no se puede parsear
          final genericError = AuctionError(
            message: 'Auction not found for game: $gameId',
            error: 'Not Found',
            statusCode: 404,
          );
          return GameAuctionResponse.noAuction(genericError);
        }
      }

      // Manejar errores de autenticación (401)
      if (response.statusCode == 401) {
        debugPrint('🔐 Error de autenticación');
        throw Exception('Token de autenticación inválido o expirado');
      }

      // Manejar errores de autorización (403)
      if (response.statusCode == 403) {
        debugPrint('🚫 Error de autorización');
        throw Exception('No tienes permisos para acceder a esta información');
      }

      // Manejar otros errores del servidor
      if (response.statusCode >= 500) {
        debugPrint('🔥 Error del servidor: ${response.statusCode}');
        throw Exception('Error interno del servidor. Intenta más tarde.');
      }

      // Manejar otros códigos de estado
      debugPrint('⚠️ Código de estado no manejado: ${response.statusCode}');
      throw Exception('Error inesperado del servidor (${response.statusCode}). Intenta más tarde.');

    } on SocketException catch (e) {
      debugPrint('🌐 Error de conexión: $e');

      if (e.toString().contains('SocketException') || e.toString().contains('NetworkException')) {
        throw Exception('Error de conexión. Verifica tu internet');
      }

      throw Exception('Error de conexión: $e');
    } on FormatException catch (e) {
      debugPrint('📄 Error de formato JSON: $e');
      throw Exception('Error al procesar la respuesta del servidor');
    } catch (e) {
      debugPrint('💥 Error inesperado: $e');

      // Manejar diferentes tipos de errores de red
      if (e.toString().contains('SocketException') || e.toString().contains('NetworkException')) {
        throw Exception('Error de conexión. Verifica tu internet');
      }

      throw Exception('Error al obtener resultados de subasta: $e');
    }
  }

  /// Método auxiliar para validar que el token no esté vacío
  static bool _isTokenValid(String token) {
    return token.trim().isNotEmpty && token.toLowerCase() != 'null';
  }

  /// Método auxiliar para validar que el gameId sea válido
  static bool _isGameIdValid(String gameId) {
    // Validación básica para ObjectId de MongoDB (24 caracteres hexadecimales)
    final objectIdRegex = RegExp(r'^[0-9a-fA-F]{24}$');
    return gameId.trim().isNotEmpty && objectIdRegex.hasMatch(gameId);
  }

  /// Método de conveniencia para validar parámetros antes de hacer la llamada
  static String? validateParameters(String gameId, String token) {
    if (!_isGameIdValid(gameId)) {
      return 'ID del juego inválido. Debe ser un ObjectId válido.';
    }

    if (!_isTokenValid(token)) {
      return 'Token de autenticación inválido o vacío.';
    }

    return null; // Sin errores
  }

  /// Método para debug - obtener información de la llamada sin hacerla
  static Map<String, String> getRequestInfo(String gameId, String token) {
    final url = '$baseUrl/game/$gameId/results';

    return {
      'url': url,
      'method': 'GET',
      'gameId': gameId,
      'hasToken': token.isNotEmpty.toString(),
      'tokenLength': token.length.toString(),
      'isGameIdValid': _isGameIdValid(gameId).toString(),
      'isTokenValid': _isTokenValid(token).toString(),
    };
  }
}