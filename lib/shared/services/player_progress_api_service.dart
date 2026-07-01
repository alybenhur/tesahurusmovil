// lib/shared/services/player_progress_api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/api_response.dart';
import '../models/player_progress_models.dart';

class PlayerProgressApiService {
  //static const String baseUrl = 'http://192.168.42.90:3000/api';
  static const String baseUrl = 'https://tesaurusbacked.onrender.com';
  // ✅ Headers básicos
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

  /// Obtener el progreso de un jugador en un juego específico
  static Future<ApiResponse<PlayerProgress>> getPlayerProgress(
      String playerId,
      String gameId, {
        String? token,
      }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/players/$playerId/games/$gameId/progress'),
        headers: _getHeaders(token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        final progress = PlayerProgress.fromJson(data);

        return ApiResponse<PlayerProgress>(
          success: true,
          data: progress,
          message: 'Progreso obtenido exitosamente',
        );
      } else if (response.statusCode == 404) {
        return ApiResponse<PlayerProgress>(
          success: true,
          data: null,
          message: 'No hay progreso registrado',
        );
      } else {
        return ApiResponse<PlayerProgress>(
          success: false,
          message: 'Error al obtener progreso: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ApiResponse<PlayerProgress>(
        success: false,
        message: 'Error de conexión: $e',
      );
    }
  }

  /// Obtener todos los progresos de un jugador
  static Future<ApiResponse<List<PlayerProgress>>> getAllPlayerProgress(
      String playerId, {
        String? token,
      }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/players/$playerId/progress'),
        headers: _getHeaders(token),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        final progressList = data.map((json) => PlayerProgress.fromJson(json)).toList();

        return ApiResponse<List<PlayerProgress>>(
          success: true,
          data: progressList,
          message: 'Progreso obtenido exitosamente',
        );
      } else {
        return ApiResponse<List<PlayerProgress>>(
          success: false,
          message: 'Error al obtener progreso: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ApiResponse<List<PlayerProgress>>(
        success: false,
        message: 'Error de conexión: $e',
      );
    }
  }

  /// Crear progreso inicial cuando un jugador se une a un juego
  static Future<ApiResponse<PlayerProgress>> createInitialProgress(
      CreateProgressRequest request, {
        String? token,
      }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/players/${request.playerId}/games/${request.gameId}/progress'),
        headers: _getHeaders(token),
        body: json.encode(request.toJson()),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body)['data'];
        final progress = PlayerProgress.fromJson(data);

        return ApiResponse<PlayerProgress>(
          success: true,
          data: progress,
          message: 'Progreso inicial creado exitosamente',
        );
      } else {
        return ApiResponse<PlayerProgress>(
          success: false,
          message: 'Error al crear progreso inicial: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ApiResponse<PlayerProgress>(
        success: false,
        message: 'Error de conexión: $e',
      );
    }
  }

  /// Actualizar progreso cuando se descubre una pista
  static Future<ApiResponse<PlayerProgress>> updateProgress(
      String playerId,
      String gameId,
      UpdateProgressRequest request, {
        String? token,
      }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/players/$playerId/games/$gameId/progress'),
        headers: _getHeaders(token),
        body: json.encode(request.toJson()),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        final progress = PlayerProgress.fromJson(data);

        return ApiResponse<PlayerProgress>(
          success: true,
          data: progress,
          message: 'Progreso actualizado exitosamente',
        );
      } else {
        return ApiResponse<PlayerProgress>(
          success: false,
          message: 'Error al actualizar progreso: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ApiResponse<PlayerProgress>(
        success: false,
        message: 'Error de conexión: $e',
      );
    }
  }

  /// Validar si un jugador puede descubrir una pista específica
  static Future<ApiResponse<bool>> validateClueOrder(
      String playerId,
      String gameId,
      String clueId,
      int clueOrder, {
        String? token,
      }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/players/$playerId/games/$gameId/validate-clue'),
        headers: _getHeaders(token),
        body: json.encode({
          'clue_id': clueId,
          'clue_order': clueOrder,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final isValid = data['data']['is_valid'] as bool;
        final message = data['data']['message'] as String?;

        return ApiResponse<bool>(
          success: true,
          data: isValid,
          message: message ?? (isValid ? 'Pista válida' : 'Orden de pista incorrecto'),
        );
      } else {
        return ApiResponse<bool>(
          success: false,
          message: 'Error al validar orden de pista: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ApiResponse<bool>(
        success: false,
        message: 'Error de conexión: $e',
      );
    }
  }

  /// Obtener estadísticas detalladas del progreso
  static Future<ApiResponse<ProgressStats>> getProgressStats(
      String playerId,
      String gameId, {
        String? token,
      }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/players/$playerId/games/$gameId/stats'),
        headers: _getHeaders(token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        final stats = ProgressStats.fromJson(data);

        return ApiResponse<ProgressStats>(
          success: true,
          data: stats,
          message: 'Estadísticas obtenidas exitosamente',
        );
      } else {
        return ApiResponse<ProgressStats>(
          success: false,
          message: 'Error al obtener estadísticas: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ApiResponse<ProgressStats>(
        success: false,
        message: 'Error de conexión: $e',
      );
    }
  }

  /// Pausar el progreso en un juego
  static Future<ApiResponse<PlayerProgress>> pauseProgress(
      String playerId,
      String gameId, {
        String? token,
      }) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/players/$playerId/games/$gameId/progress/pause'),
        headers: _getHeaders(token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        final progress = PlayerProgress.fromJson(data);

        return ApiResponse<PlayerProgress>(
          success: true,
          data: progress,
          message: 'Progreso pausado exitosamente',
        );
      } else {
        return ApiResponse<PlayerProgress>(
          success: false,
          message: 'Error al pausar progreso: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ApiResponse<PlayerProgress>(
        success: false,
        message: 'Error de conexión: $e',
      );
    }
  }

  /// Reanudar el progreso en un juego
  static Future<ApiResponse<PlayerProgress>> resumeProgress(
      String playerId,
      String gameId, {
        String? token,
      }) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/players/$playerId/games/$gameId/progress/resume'),
        headers: _getHeaders(token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        final progress = PlayerProgress.fromJson(data);

        return ApiResponse<PlayerProgress>(
          success: true,
          data: progress,
          message: 'Progreso reanudado exitosamente',
        );
      } else {
        return ApiResponse<PlayerProgress>(
          success: false,
          message: 'Error al reanudar progreso: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ApiResponse<PlayerProgress>(
        success: false,
        message: 'Error de conexión: $e',
      );
    }
  }

  /// Abandonar un juego
  static Future<ApiResponse<PlayerProgress>> abandonGame(
      String playerId,
      String gameId, {
        String? token,
      }) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/players/$playerId/games/$gameId/progress/abandon'),
        headers: _getHeaders(token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        final progress = PlayerProgress.fromJson(data);

        return ApiResponse<PlayerProgress>(
          success: true,
          data: progress,
          message: 'Juego abandonado exitosamente',
        );
      } else {
        return ApiResponse<PlayerProgress>(
          success: false,
          message: 'Error al abandonar juego: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ApiResponse<PlayerProgress>(
        success: false,
        message: 'Error de conexión: $e',
      );
    }
  }

  /// Obtener el ranking de jugadores en un juego
  static Future<ApiResponse<List<PlayerProgress>>> getGameRanking(
      String gameId, {
        String? token,
      }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/games/$gameId/ranking'),
        headers: _getHeaders(token),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        final ranking = data.map((json) => PlayerProgress.fromJson(json)).toList();

        return ApiResponse<List<PlayerProgress>>(
          success: true,
          data: ranking,
          message: 'Ranking obtenido exitosamente',
        );
      } else {
        return ApiResponse<List<PlayerProgress>>(
          success: false,
          message: 'Error al obtener ranking: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ApiResponse<List<PlayerProgress>>(
        success: false,
        message: 'Error de conexión: $e',
      );
    }
  }
}

// ✅ AGREGAR: Modelos faltantes si no existen

class CreateProgressRequest {
  final String playerId;
  final String gameId;

  CreateProgressRequest({
    required this.playerId,
    required this.gameId,
  });

  Map<String, dynamic> toJson() => {
    'playerId': playerId,
    'gameId': gameId,
  };
}

class UpdateProgressRequest {
  final String? clueId;
  final Map<String, dynamic>? data;

  UpdateProgressRequest({
    this.clueId,
    this.data,
  });

  Map<String, dynamic> toJson() => {
    if (clueId != null) 'clueId': clueId,
    if (data != null) ...data!,
  };
}

class ProgressStats {
  final int totalClues;
  final int discoveredClues;
  final double progressPercentage;

  ProgressStats({
    required this.totalClues,
    required this.discoveredClues,
    required this.progressPercentage,
  });

  factory ProgressStats.fromJson(Map<String, dynamic> json) {
    return ProgressStats(
      totalClues: json['totalClues'] ?? 0,
      discoveredClues: json['discoveredClues'] ?? 0,
      progressPercentage: (json['progressPercentage'] ?? 0).toDouble(),
    );
  }
}