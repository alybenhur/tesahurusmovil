// lib/shared/services/game_api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import '../models/api_response.dart';
import '../models/auction_models.dart';
import '../models/clue_models.dart' hide ApiResponse;
import '../models/game_models.dart';

class GameApiService {
  //static const String baseUrl = 'http://192.168.42.90:3000';
  static const String baseUrl = 'https://tesaurusbacked.onrender.com';
  static const String gamesEndpoint = '/api/games';

  // ✅ NUEVO: Headers con autenticación requerida
  static Map<String, String> _getAuthHeaders(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  // ✅ MODIFICADO: Requiere token
  Future<ApiResponse> getPlayerGames(String userId, String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/players/$userId/games'),
        headers: _getAuthHeaders(token),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse(
          success: true,
          data: responseData['data'],
          message: responseData['message'],
        );
      } else {
        return ApiResponse(
          success: false,
          message: responseData['message'] ?? 'Error al obtener los juegos',
        );
      }
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Error de conexión: ${e.toString()}',
      );
    }
  }

  // ✅ MODIFICADO: Requiere token
  Future<ApiResponse> updatePlayerProgress({
    required String userId,
    required String gameId,
    required String clueId,
    required String token,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/games/$gameId/progress'),
        headers: _getAuthHeaders(token),
        body: json.encode({
          'userId': userId,
          'clueId': clueId,
          'timestamp': DateTime.now().toIso8601String(),
        }),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse(
          success: true,
          data: responseData['data'],
          message: responseData['message'] ?? 'Progreso actualizado exitosamente',
        );
      } else {
        return ApiResponse(
          success: false,
          message: responseData['message'] ?? 'Error al actualizar el progreso',
        );
      }
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Error de conexión: ${e.toString()}',
      );
    }
  }

  // ✅ MODIFICADO: Requiere token
  Future<ApiResponse> getPlayerGameProgress(String userId, String gameId, String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/games/$gameId/players/$userId/progress'),
        headers: _getAuthHeaders(token),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse(
          success: true,
          data: responseData['data'],
          message: responseData['message'],
        );
      } else {
        return ApiResponse(
          success: false,
          message: responseData['message'] ?? 'Error al obtener el progreso',
        );
      }
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Error de conexión: ${e.toString()}',
      );
    }
  }

  // ✅ MODIFICADO: Requiere token
  static Future<ApiResponse<List<Game>>> getGamesByPlayerId(String playerId, String token) async {
    try {
      print('🎯 Solicitando juegos para el jugador: $playerId');

      final response = await http.get(
        Uri.parse('$baseUrl$gamesEndpoint/player/$playerId'),
        headers: _getAuthHeaders(token),
      );

      print('📡 Respuesta: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        if (jsonData['success'] == true && jsonData['data'] is List) {
          final List<dynamic> gamesJson = jsonData['data'];
          final games = gamesJson.map((json) => Game.fromJson(json as Map<String, dynamic>)).toList();
          return ApiResponse<List<Game>>.success(
            data: games,
            message: jsonData['message'] ?? 'Juegos obtenidos exitosamente',
          );
        } else {
          return ApiResponse<List<Game>>.error(
            message: jsonData['message'] ?? 'Formato de respuesta inválido',
            statusCode: response.statusCode,
          );
        }
      } else {
        return ApiResponse<List<Game>>.error(
          message: 'Error ${response.statusCode}: ${response.reasonPhrase}',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      print('❌ Excepción en getGamesByPlayerId: $e');
      return ApiResponse<List<Game>>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  // ✅ MODIFICADO: Requiere token
  static Future<ApiResponse<List<Game>>> getActiveGames(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl$gamesEndpoint/active'),
        headers: _getAuthHeaders(token),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        final activeGames = data.map((json) => Game.fromJson(json)).toList();

        return ApiResponse<List<Game>>(
          success: true,
          data: activeGames,
          message: 'Juegos activos obtenidos exitosamente',
        );
      } else {
        return ApiResponse<List<Game>>(
          success: false,
          message: 'Error al obtener juegos activos: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ApiResponse<List<Game>>(
        success: false,
        message: 'Error de conexión: $e',
      );
    }
  }

  // ✅ MODIFICADO: Requiere token
  static Future<ApiResponse<List<Game>>> getGamesByStatus(String status, String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/games?status=$status'),
        headers: _getAuthHeaders(token),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        final games = data.map((json) => Game.fromJson(json)).toList();

        return ApiResponse<List<Game>>(
          success: true,
          data: games,
          message: 'Juegos filtrados obtenidos exitosamente',
        );
      } else {
        return ApiResponse<List<Game>>(
          success: false,
          message: 'Error al obtener juegos por estado: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ApiResponse<List<Game>>(
        success: false,
        message: 'Error de conexión: $e',
      );
    }
  }

  /// ✅ MODIFICADO: Crear un nuevo juego - Requiere token
  static Future<ApiResponse<Game>> createGame(CreateGameRequest request, String token) async {
    try {
      final url = Uri.parse('$baseUrl$gamesEndpoint');

      final response = await http.post(
        url,
        headers: _getAuthHeaders(token),
        body: jsonEncode(request.toJson()),
      );

      debugPrint('Create Game Response Status: ${response.statusCode}');
      debugPrint('Create Game Response Body: ${response.body}');

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return ApiResponse<Game>.success(
          data: Game.fromJson(responseData['data']),
          message: responseData['message'] ?? 'Juego creado exitosamente',
        );
      } else {
        return ApiResponse<Game>.error(
          message: responseData['message'] ?? 'Error al crear el juego',
          statusCode: response.statusCode,
          errors: responseData['error']?.toString(),
        );
      }
    } catch (e) {
      debugPrint('Error in createGame: $e');
      return ApiResponse<Game>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// ✅ MODIFICADO: Obtener todos los juegos - Requiere token
  static Future<ApiResponse<List<Game>>> getAllGames({
    String? status,
    String? adminId,
    required String token,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$gamesEndpoint');
      final queryParams = <String, String>{};

      if (status != null) queryParams['status'] = status;
      if (adminId != null) queryParams['admin'] = adminId;

      final url = uri.replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final response = await http.get(url, headers: _getAuthHeaders(token));

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final List<dynamic> gamesJson = responseData['data'] ?? [];
        final List<Game> games = gamesJson.map((json) => Game.fromJson(json)).toList();

        return ApiResponse<List<Game>>.success(
          data: games,
          message: responseData['message'] ?? 'Juegos obtenidos exitosamente',
        );
      } else {
        return ApiResponse<List<Game>>.error(
          message: responseData['message'] ?? 'Error al obtener juegos',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<List<Game>>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// ✅ MODIFICADO: Obtener juegos disponibles - Requiere token
  static Future<ApiResponse<List<Game>>> getAvailableGames(String token) async {
    try {
      final url = Uri.parse('$baseUrl$gamesEndpoint/available');

      final response = await http.get(url, headers: _getAuthHeaders(token));
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final List<dynamic> gamesJson = responseData['data'] ?? [];
        final List<Game> games = gamesJson.map((json) => Game.fromJson(json)).toList();

        return ApiResponse<List<Game>>.success(
          data: games,
          message: responseData['message'] ?? 'Juegos disponibles obtenidos',
        );
      } else {
        return ApiResponse<List<Game>>.error(
          message: responseData['message'] ?? 'Error al obtener juegos disponibles',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<List<Game>>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// ✅ MODIFICADO: Obtener un juego específico - Requiere token
  static Future<ApiResponse<Game>> getGame(String gameId, String token) async {
    try {
      final url = Uri.parse('$baseUrl$gamesEndpoint/$gameId');

      final response = await http.get(url, headers: _getAuthHeaders(token));
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse<Game>.success(
          data: Game.fromJson(responseData['data']),
          message: responseData['message'] ?? 'Juego obtenido exitosamente',
        );
      } else {
        return ApiResponse<Game>.error(
          message: responseData['message'] ?? 'Error al obtener el juego',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<Game>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// ✅ MODIFICADO: Actualizar un juego - Requiere token
  static Future<ApiResponse<Game>> updateGame(String gameId, UpdateGameRequest request, String token) async {
    try {
      final url = Uri.parse('$baseUrl$gamesEndpoint/$gameId');

      final response = await http.patch(
        url,
        headers: _getAuthHeaders(token),
        body: jsonEncode(request.toJson()),
      );

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse<Game>.success(
          data: Game.fromJson(responseData['data']),
          message: responseData['message'] ?? 'Juego actualizado exitosamente',
        );
      } else {
        return ApiResponse<Game>.error(
          message: responseData['message'] ?? 'Error al actualizar el juego',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<Game>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// ✅ MODIFICADO: Iniciar un juego - Requiere token
  static Future<ApiResponse<Game>> startGame(String gameId, String adminId, String token) async {
    try {
      final url = Uri.parse('$baseUrl$gamesEndpoint/$gameId/start');

      final response = await http.post(
        url,
        headers: _getAuthHeaders(token),
        body: jsonEncode({'adminId': adminId}),
      );

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse<Game>.success(
          data: Game.fromJson(responseData['data']),
          message: responseData['message'] ?? 'Juego iniciado exitosamente',
        );
      } else {
        return ApiResponse<Game>.error(
          message: responseData['message'] ?? 'Error al iniciar el juego',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<Game>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// ✅ MODIFICADO: Unirse a un juego - Requiere token
  static Future<ApiResponse<Game>> joinGame(String gameId, JoinGameRequest request, String token) async {
    try {
      final url = Uri.parse('$baseUrl$gamesEndpoint/$gameId/join');

      final response = await http.post(
        url,
        headers: _getAuthHeaders(token),
        body: jsonEncode(request.toJson()),
      );

      debugPrint('Join Game Response Status: ${response.statusCode}');
      debugPrint('Join Game Response Body: ${response.body}');

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Parsear el objeto game dentro de data
        final gameJson = responseData['data']['game'] as Map<String, dynamic>;
        final game = Game.fromJson(gameJson);

        // Parsear el objeto firstClue si está presente
        Clue? firstClue;
        if (responseData['data']['firstClue'] != null) {
          firstClue = Clue.fromJson(responseData['data']['firstClue'] as Map<String, dynamic>);
        }

        return ApiResponse<Game>.success(
          data: game,
          message: responseData['message'] ?? 'Te has unido al juego exitosamente',
          rawResponse: responseData,
          firstClue: firstClue,
        );
      } else {
        return ApiResponse<Game>.error(
          message: responseData['message'] ?? 'Error al unirse al juego',
          statusCode: response.statusCode,
          rawResponse: responseData,
        );
      }
    } catch (e) {
      debugPrint('Error in joinGame: $e');
      return ApiResponse<Game>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// ✅ MODIFICADO: Abandonar un juego - Requiere token
  static Future<ApiResponse<Game>> leaveGame(String gameId, String playerId, String token) async {
    try {
      final url = Uri.parse('$baseUrl$gamesEndpoint/$gameId/leave');

      final response = await http.post(
        url,
        headers: _getAuthHeaders(token),
        body: jsonEncode({'playerId': playerId}),
      );

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse<Game>.success(
          data: Game.fromJson(responseData['data']),
          message: responseData['message'] ?? 'Has abandonado el juego exitosamente',
        );
      } else {
        return ApiResponse<Game>.error(
          message: responseData['message'] ?? 'Error al abandonar el juego',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<Game>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// ✅ MODIFICADO: Eliminar un juego - Requiere token
  static Future<ApiResponse<void>> deleteGame(String gameId, String adminId, String token) async {
    try {
      final url = Uri.parse('$baseUrl$gamesEndpoint/$gameId?adminId=$adminId');

      final response = await http.delete(url, headers: _getAuthHeaders(token));
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse<void>.success(
          data: null,
          message: responseData['message'] ?? 'Juego eliminado exitosamente',
        );
      } else {
        return ApiResponse<void>.error(
          message: responseData['message'] ?? 'Error al eliminar el juego',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<void>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// ✅ MODIFICADO: Obtener estadísticas del juego - Requiere token
  static Future<ApiResponse<GameStats>> getGameStats(String gameId, String token) async {
    try {
      final url = Uri.parse('$baseUrl$gamesEndpoint/$gameId/stats');

      final response = await http.get(url, headers: _getAuthHeaders(token));
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse<GameStats>.success(
          data: GameStats.fromJson(responseData['data']),
          message: responseData['message'] ?? 'Estadísticas obtenidas exitosamente',
        );
      } else {
        return ApiResponse<GameStats>.error(
          message: responseData['message'] ?? 'Error al obtener estadísticas',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<GameStats>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  // ✅ NUEVO: Crear una subasta para un juego - Requiere token
  static Future<ApiResponse<AuctionResponse>> createAuction({
    required String gameId,
    required CreateAuctionDto auctionData,
    required String token,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/auctions/game/$gameId');

      final response = await http.post(
        url,
        headers: _getAuthHeaders(token),
        body: jsonEncode(auctionData.toJson()),
      );

      debugPrint('Create Auction Response Status: ${response.statusCode}');
      debugPrint('Create Auction Response Body: ${response.body}');

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return ApiResponse<AuctionResponse>.success(
          data: AuctionResponse.fromJson(responseData),
          message: 'Subasta creada exitosamente',
        );
      } else if (response.statusCode == 409) {
        // Error específico: Ya existe una subasta para este juego
        return ApiResponse<AuctionResponse>.error(
          message: responseData['message'] ?? 'Ya existe una subasta para este juego',
          statusCode: response.statusCode,
          errors: responseData['error']?.toString(),
        );
      } else {
        return ApiResponse<AuctionResponse>.error(
          message: responseData['message'] ?? 'Error al crear la subasta',
          statusCode: response.statusCode,
          errors: responseData['error']?.toString(),
        );
      }
    } catch (e) {
      debugPrint('Error in createAuction: $e');
      return ApiResponse<AuctionResponse>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }
}