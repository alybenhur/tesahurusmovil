import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/api_response.dart';
import '../models/clue_models.dart' hide ApiResponse;
 // ✅ AGREGAR IMPORT
import '../models/player_progress_models.dart' hide CollaborativeClueStatus;

class CollaborativeClueApiService {
  //static const String _baseUrl = 'http://192.168.42.90:3000/api'; // ✅ Actualizar con tu IP
  static const String _baseUrl = 'https://tesaurusbacked.onrender.com';
  // ✅ AGREGAR: Método para obtener headers
  static Map<String, String> _getHeaders([String? token]) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  // ✅ AGREGAR: Timeout duration
  static const Duration _timeoutDuration = Duration(seconds: 30);

  /// Registra la lectura de una pista colaborativa
  static Future<ApiResponse<CollaborativeClueResponse>> readCollaborativeClue({
    required String gameId,
    required String clueId,
    required String playerId,
    String? token,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl/games/$gameId/clues/$clueId/read-collaborative');

      final body = json.encode({
        'playerId': playerId,
        'timestamp': DateTime.now().toIso8601String(),
      });

      final response = await http.post(
        url,
        headers: _getHeaders(token),
        body: body,
      ).timeout(_timeoutDuration);

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        final collaborativeResponse = CollaborativeClueResponse.fromJson(responseData['data']);
        return ApiResponse.success(data: collaborativeResponse);
      } else {
        return ApiResponse.error(
          message: responseData['message'] ?? 'Error al leer la pista colaborativa',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse.error(message: 'Error de conexión: $e');
    }
  }

  /// Obtiene el estado actual de una pista colaborativa
  static Future<ApiResponse<CollaborativeClueStatus>> getCollaborativeClueStatus({
    required String gameId,
    required String clueId,
    String? token,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl/games/$gameId/clues/$clueId/collaborative-status');

      final response = await http.get(
        url,
        headers: _getHeaders(token),
      ).timeout(_timeoutDuration);

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        final status = CollaborativeClueStatus.fromJson(responseData['data']);
        return ApiResponse.success(data: status);
      } else {
        return ApiResponse.error(
          message: responseData['message'] ?? 'Error al obtener el estado de la pista',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse.error(message: 'Error de conexión: $e');
    }
  }

  /// Obtiene todas las pistas colaborativas activas de un juego
  static Future<ApiResponse<List<CollaborativeClueStatus>>> getActiveCollaborativeClues({
    required String gameId,
    String? token,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl/games/$gameId/collaborative-clues/active');

      final response = await http.get(
        url,
        headers: _getHeaders(token),
      ).timeout(_timeoutDuration);

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        final List<dynamic> cluesData = responseData['data'];
        final clues = cluesData
            .map((data) => CollaborativeClueStatus.fromJson(data))
            .toList();
        return ApiResponse.success(data: clues);
      } else {
        return ApiResponse.error(
          message: responseData['message'] ?? 'Error al obtener las pistas colaborativas',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse.error(message: 'Error de conexión: $e');
    }
  }

  /// Reinicia una pista colaborativa
  static Future<ApiResponse<String>> resetCollaborativeClue({
    required String gameId,
    required String clueId,
    String? adminId,
    String? token,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl/games/$gameId/clues/$clueId/reset-collaborative');

      final body = json.encode({
        if (adminId != null) 'adminId': adminId,
        'timestamp': DateTime.now().toIso8601String(),
      });

      final response = await http.post(
        url,
        headers: _getHeaders(token),
        body: body,
      ).timeout(_timeoutDuration);

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse.success(
            data: responseData['message'] ?? 'Pista reiniciada exitosamente'
        );
      } else {
        return ApiResponse.error(
          message: responseData['message'] ?? 'Error al reiniciar la pista colaborativa',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse.error(message: 'Error de conexión: $e');
    }
  }

  /// Obtiene el historial de lecturas de una pista colaborativa
  static Future<ApiResponse<List<CollaborativeClueReading>>> getCollaborativeClueHistory({
    required String gameId,
    required String clueId,
    String? token,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl/games/$gameId/clues/$clueId/collaborative-history');

      final response = await http.get(
        url,
        headers: _getHeaders(token),
      ).timeout(_timeoutDuration);

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        final List<dynamic> historyData = responseData['data'];
        final history = historyData
            .map((data) => CollaborativeClueReading.fromJson(data))
            .toList();
        return ApiResponse.success(data: history);
      } else {
        return ApiResponse.error(
          message: responseData['message'] ?? 'Error al obtener el historial de la pista',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse.error(message: 'Error de conexión: $e');
    }
  }

  /// Verifica si un jugador puede leer una pista colaborativa
  static Future<ApiResponse<bool>> canReadCollaborativeClue({
    required String gameId,
    required String clueId,
    required String playerId,
    String? token,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl/games/$gameId/clues/$clueId/can-read-collaborative');

      final response = await http.get(
        url.replace(queryParameters: {'playerId': playerId}),
        headers: _getHeaders(token),
      ).timeout(_timeoutDuration);

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse.success(data: responseData['data']['canRead'] as bool);
      } else {
        return ApiResponse.error(
          message: responseData['message'] ?? 'Error al verificar permisos de lectura',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse.error(message: 'Error de conexión: $e');
    }
  }

  /// Notifica cuando un jugador sale del rango de una pista colaborativa
  static Future<ApiResponse<String>> notifyPlayerLeft({
    required String gameId,
    required String clueId,
    required String playerId,
    String? token,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl/games/$gameId/clues/$clueId/player-left');

      final body = json.encode({
        'playerId': playerId,
        'timestamp': DateTime.now().toIso8601String(),
      });

      final response = await http.post(
        url,
        headers: _getHeaders(token),
        body: body,
      ).timeout(_timeoutDuration);

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse.success(
            data: responseData['message'] ?? 'Salida registrada'
        );
      } else {
        return ApiResponse.error(
          message: responseData['message'] ?? 'Error al registrar la salida',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse.error(message: 'Error de conexión: $e');
    }
  }
}

/// Modelo de respuesta para la lectura de una pista colaborativa
class CollaborativeClueResponse {
  final Clue clue;
  final CollaborativeClueStatus status;
  final bool wasFirstReading;
  final bool wasCompleted;
  final String message;

  CollaborativeClueResponse({
    required this.clue,
    required this.status,
    required this.wasFirstReading,
    required this.wasCompleted,
    required this.message,
  });

  factory CollaborativeClueResponse.fromJson(Map<String, dynamic> json) {
    return CollaborativeClueResponse(
      clue: Clue.fromJson(json['clue']),
      status: CollaborativeClueStatus.fromJson(json['status']),
      wasFirstReading: json['wasFirstReading'] ?? false,
      wasCompleted: json['wasCompleted'] ?? false,
      message: json['message'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'clue': clue.toJson(),
      'status': status.toJson(),
      'wasFirstReading': wasFirstReading,
      'wasCompleted': wasCompleted,
      'message': message,
    };
  }
}

/// Modelo para una lectura individual de pista colaborativa
class CollaborativeClueReading {
  final String playerId;
  final DateTime readAt;
  final String status;
  final int attemptNumber;

  CollaborativeClueReading({
    required this.playerId,
    required this.readAt,
    required this.status,
    required this.attemptNumber,
  });

  factory CollaborativeClueReading.fromJson(Map<String, dynamic> json) {
    return CollaborativeClueReading(
      playerId: json['playerId'],
      readAt: DateTime.parse(json['readAt']),
      status: json['status'],
      attemptNumber: json['attemptNumber'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'playerId': playerId,
      'readAt': readAt.toIso8601String(),
      'status': status,
      'attemptNumber': attemptNumber,
    };
  }
}