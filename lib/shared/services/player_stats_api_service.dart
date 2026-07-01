// lib/shared/services/player_stats_api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import '../models/api_response.dart';
import '../models/player_stats_models.dart';

class PlayerStatsApiService {
  static const String baseUrl = 'https://tesaurusbacked.onrender.com';
  //static const String baseUrl = 'http://192.168.42.90:3000';

  // ✅ NUEVO: Headers con autenticación requerida
  static Map<String, String> _getAuthHeaders(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  /// ✅ MODIFICADO: Obtener victorias de un jugador - Requiere token
  static Future<ApiResponse<PlayerWinsResponse>> getPlayerWins(String playerId, String token) async {
    try {
      debugPrint('🏆 Obteniendo victorias para el jugador: $playerId');

      final url = Uri.parse('$baseUrl/api/games/player/$playerId/wins');

      final response = await http.get(url, headers: _getAuthHeaders(token));

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        if (responseData['success'] == true && responseData['data'] != null) {
          try {
            final data = responseData['data'] as Map<String, dynamic>;
            debugPrint('🔍 Parsing data keys: ${data.keys}');
            debugPrint('🔍 Total wins: ${data['totalWins']}');
            debugPrint('🔍 All wins count: ${(data['allWins'] as List).length}');

            final playerWinsResponse = PlayerWinsResponse.fromJson(data);
            debugPrint('✅ PlayerWinsResponse creado exitosamente - Total wins: ${playerWinsResponse.totalWins}');

            return ApiResponse<PlayerWinsResponse>.success(
              data: playerWinsResponse,
              message: responseData['message'] ?? 'Victorias obtenidas exitosamente',
            );
          } catch (parseError, stackTrace) {
            debugPrint('❌ Error parsing response data: $parseError');
            debugPrint('📍 Stack trace: $stackTrace');
            debugPrint('📄 Data structure: ${responseData['data']}');
            return ApiResponse<PlayerWinsResponse>.error(
              message: 'Error parsing player wins data: $parseError',
              statusCode: response.statusCode,
            );
          }
        } else {
          return ApiResponse<PlayerWinsResponse>.error(
            message: responseData['message'] ?? 'Respuesta inválida del servidor',
            statusCode: response.statusCode,
          );
        }
      } else {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return ApiResponse<PlayerWinsResponse>.error(
          message: responseData['message'] ?? 'Error al obtener victorias',
          statusCode: response.statusCode,
        );
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Error en getPlayerWins: $e');
      debugPrint('📍 Stack trace: $stackTrace');
      return ApiResponse<PlayerWinsResponse>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// ✅ MODIFICADO: Obtener estadísticas de achievements de un jugador - Requiere token
  static Future<ApiResponse<PlayerAchievementsStatsResponse>> getPlayerAchievementsStats(String playerId, String token) async {
    try {
      debugPrint('📊 Obteniendo estadísticas de achievements para el jugador: $playerId');

      final url = Uri.parse('$baseUrl/api/games/player/$playerId/achievements/stats');

      final response = await http.get(url, headers: _getAuthHeaders(token));

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        if (responseData['success'] == true && responseData['data'] != null) {
          try {
            final data = responseData['data'] as Map<String, dynamic>;
            debugPrint('🔍 Parsing achievement stats data keys: ${data.keys}');
            debugPrint('🔍 Full data structure: $data');

            GameParticipation? gameParticipation;
            if (data.containsKey('game_participation') && data['game_participation'] != null) {
              final gameParticipationData = data['game_participation'] as Map<String, dynamic>;
              gameParticipation = GameParticipation.fromJson(gameParticipationData);
              debugPrint('✅ GameParticipation parseado exitosamente');
            } else {
              debugPrint('⚠️ game_participation es null o no existe');
              gameParticipation = GameParticipation(
                count: 0,
                lastAchieved: DateTime.now(),
                allGames: [],
              );
            }

            GameWin? gameWin;
            if (data.containsKey('game_win') && data['game_win'] != null) {
              final gameWinData = data['game_win'] as Map<String, dynamic>;
              gameWin = GameWin.fromJson(gameWinData);
              debugPrint('✅ GameWin parseado exitosamente');
            } else {
              debugPrint('ℹ️ game_win es null (jugador no ha ganado)');
            }

            final achievementsStats = PlayerAchievementsStatsResponse(
              gameParticipation: gameParticipation,
              gameWin: gameWin,
            );

            debugPrint('✅ PlayerAchievementsStatsResponse creado exitosamente');
            debugPrint('🎮 Total juegos participados: ${gameParticipation.count}');
            debugPrint('🏆 Total juegos ganados: ${gameWin?.count ?? 0}');

            return ApiResponse<PlayerAchievementsStatsResponse>.success(
              data: achievementsStats,
              message: responseData['message'] ?? 'Estadísticas obtenidas exitosamente',
            );
          } catch (parseError, stackTrace) {
            debugPrint('❌ Error parsing achievement stats data: $parseError');
            debugPrint('📍 Stack trace: $stackTrace');
            debugPrint('📄 Data structure: ${responseData['data']}');
            return ApiResponse<PlayerAchievementsStatsResponse>.error(
              message: 'Error parsing achievement stats data: $parseError',
              statusCode: response.statusCode,
            );
          }
        } else {
          return ApiResponse<PlayerAchievementsStatsResponse>.error(
            message: responseData['message'] ?? 'Respuesta inválida del servidor',
            statusCode: response.statusCode,
          );
        }
      } else {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return ApiResponse<PlayerAchievementsStatsResponse>.error(
          message: responseData['message'] ?? 'Error al obtener estadísticas',
          statusCode: response.statusCode,
        );
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Error en getPlayerAchievementsStats: $e');
      debugPrint('📍 Stack trace: $stackTrace');
      return ApiResponse<PlayerAchievementsStatsResponse>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }
}