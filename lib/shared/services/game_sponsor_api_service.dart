// lib/shared/services/game_sponsor_api_service.dart
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import '../models/clue_models.dart';
import '../models/game_sponsor_association_models.dart';
import '../models/sponsor_models.dart';
import '../models/game_models.dart';

// âœ… Request especÃ­fico para el backend AssignSponsorToGameDto
class AssignSponsorToGameRequest {
  final String sponsorId;
  final String? sponsorshipType;
  final double? sponsorshipAmount;
  final String? sponsorshipDescription;
  final String? startDate;
  final String? endDate;

  const AssignSponsorToGameRequest({
    required this.sponsorId,
    this.sponsorshipType = 'prize',
    this.sponsorshipAmount,
    this.sponsorshipDescription,
    this.startDate,
    this.endDate,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'sponsorId': sponsorId,
    };

    if (sponsorshipType != null) json['sponsorshipType'] = sponsorshipType;
    if (sponsorshipAmount != null) json['sponsorshipAmount'] = sponsorshipAmount;
    if (sponsorshipDescription != null && sponsorshipDescription!.trim().isNotEmpty) {
      json['sponsorshipDescription'] = sponsorshipDescription!.trim();
    }
    if (startDate != null) json['startDate'] = startDate;
    if (endDate != null) json['endDate'] = endDate;

    return json;
  }

  /// Crear desde CreateGameSponsorAssociationRequest para mantener compatibilidad
  factory AssignSponsorToGameRequest.fromCreateRequest(CreateGameSponsorAssociationRequest request) {
    return AssignSponsorToGameRequest(
      sponsorId: request.sponsorId,
      sponsorshipType: request.sponsorshipType.name,
      sponsorshipAmount: request.sponsorshipAmount,
      sponsorshipDescription: request.sponsorshipDescription,
    );
  }
}

// âœ… Query parameters para GameSponsorQueryDto
class GameSponsorQueryParams {
  final String? gameId;
  final String? sponsorId;
  final String? clueId;
  final String? sponsorshipType;
  final bool? isActive;
  final bool? isGeneralSponsor;
  final bool? isClueSponsor;
  final int page;
  final int limit;

  const GameSponsorQueryParams({
    this.gameId,
    this.sponsorId,
    this.clueId,
    this.sponsorshipType,
    this.isActive,
    this.isGeneralSponsor,
    this.isClueSponsor,
    this.page = 1,
    this.limit = 10,
  });

  Map<String, String> toQueryParams() {
    final params = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };

    if (gameId != null) params['gameId'] = gameId!;
    if (sponsorId != null) params['sponsorId'] = sponsorId!;
    if (clueId != null) params['clueId'] = clueId!;
    if (sponsorshipType != null) params['sponsorshipType'] = sponsorshipType!;
    if (isActive != null) params['isActive'] = isActive.toString();
    if (isGeneralSponsor != null) params['isGeneralSponsor'] = isGeneralSponsor.toString();
    if (isClueSponsor != null) params['isClueSponsor'] = isClueSponsor.toString();

    return params;
  }
}


// âœ… Request especÃ­fico para el backend AssignSponsorToClueDto
class AssignSponsorToClueRequest {
  final String sponsorId;
  final String clueId;
  final String? sponsorshipType; // 'main', 'secondary', 'media', 'prize'
  final double? sponsorshipAmount;
  final String? sponsorshipDescription;
  final String? startDate;
  final String? endDate;

  const AssignSponsorToClueRequest({
    required this.sponsorId,
    required this.clueId,
    this.sponsorshipType = 'prize',
    this.sponsorshipAmount,
    this.sponsorshipDescription,
    this.startDate,
    this.endDate,
  });

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'sponsorId': sponsorId,
      'clueId': clueId,
    };

    if (sponsorshipType != null) json['sponsorshipType'] = sponsorshipType;
    if (sponsorshipAmount != null) json['sponsorshipAmount'] = sponsorshipAmount;
    if (sponsorshipDescription != null && sponsorshipDescription!.trim().isNotEmpty) {
      json['sponsorshipDescription'] = sponsorshipDescription!.trim();
    }
    if (startDate != null) json['startDate'] = startDate;
    if (endDate != null) json['endDate'] = endDate;

    return json;
  }

  /// Crear desde parÃ¡metros bÃ¡sicos
  factory AssignSponsorToClueRequest.basic({
    required String sponsorId,
    required String clueId,
    String sponsorshipType = 'prize',
    String? description,
  }) {
    return AssignSponsorToClueRequest(
      sponsorId: sponsorId,
      clueId: clueId,
      sponsorshipType: sponsorshipType,
      sponsorshipDescription: description,
    );
  }
}

class GameSponsorApiService {
  // âœ… URL base corregida segÃºn el controlador
  //static const String baseUrl = 'http://localhost:3000';
  static const String baseUrl = 'https://tesaurusbacked.onrender.com';

  // âœ… CORREGIDO: Base path segÃºn @Controller('gamessponsors')
  static const String basePath = 'gamessponsors';

  /// âœ… ACTUALIZADO: Obtener asociaciones de sponsors de un juego (sin query parameters)
  /// Endpoint: GET gamessponsors/:gameId/sponsors
  /// âœ… CORREGIDO: Obtener asociaciones de sponsors de un juego
  /// Endpoint: GET gamessponsors/:gameId/sponsors
  static Future<List<GameSponsorAssociation>> getGameSponsors(String gameId, String token) async {
    try {
      final uri = Uri.parse('$baseUrl/$basePath/$gameId/sponsors');

      debugPrint('ðŸš€ Get game sponsors - URL: $uri');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('ðŸ“¥ Response status: ${response.statusCode}');
      debugPrint('ðŸ“¥ Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        if (responseData is List) {
          debugPrint('ðŸ“Š Found ${responseData.length} associations in response');

          final List<GameSponsorAssociation> associations = [];

          for (final item in responseData) {
            try {
              // âœ… NUEVO: Procesar sponsorId como objeto
              if (item['sponsorId'] is Map<String, dynamic>) {
                final sponsorData = item['sponsorId'] as Map<String, dynamic>;
                item['sponsorId'] = sponsorData['_id'] ?? sponsorData['id'];
                debugPrint('ðŸ”§ Processed sponsorId object: ${item['sponsorId']}');
              }

              // âœ… NUEVO: Procesar clueId como objeto (para pistas colaborativas)
              if (item['clueId'] is Map<String, dynamic>) {
                final clueData = item['clueId'] as Map<String, dynamic>;
                final clueId = clueData['_id'] ?? clueData['id'];
                item['clueId'] = clueId;
                debugPrint('ðŸ”§ Processed clueId object: $clueId (${clueData['title']})');
              }

              final association = GameSponsorAssociation.fromJson(item);
              associations.add(association);

              debugPrint('âœ… Parsed association: ${association.sponsorId} -> ${association.clueId ?? 'GENERAL'}');

            } catch (e) {
              debugPrint('âŒ Error parsing association: $e');
              debugPrint('ðŸ” Item data: $item');
              // Continuar con el siguiente item
            }
          }

          debugPrint('âœ… Successfully parsed ${associations.length} associations');
          return associations;
        } else {
          throw Exception('Expected array response but got: ${responseData.runtimeType}');
        }
      } else {
        throw Exception('Failed to get game sponsors: ${response.body}');
      }
    } catch (e) {
      debugPrint('âŒ Error getting game sponsors: $e');
      throw Exception('Network error: $e');
    }
  }




  /// âœ… CORREGIDO: Asignar sponsor a juego
  /// Endpoint: POST gamessponsors/:gameId/sponsors
  static Future<GameSponsorAssociation> assignSponsorToGame(
      String gameId,
      AssignSponsorToGameRequest request,
      String token
      ) async {
    try {
      debugPrint('ðŸš€ Assign sponsor to game - URL: $baseUrl/$basePath/$gameId/sponsors');
      debugPrint('ðŸ“¤ Assign request: ${jsonEncode(request.toJson())}');

      final response = await http.post(
        Uri.parse('$baseUrl/$basePath/$gameId/sponsors'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(request.toJson()),
      );

      debugPrint('ðŸ“¥ Response status: ${response.statusCode}');
      debugPrint('ðŸ“¥ Response body: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return GameSponsorAssociation.fromJson(responseData['data'] ?? responseData);
      } else {
        throw Exception('Assign sponsor to game failed: ${response.body}');
      }
    } catch (e) {
      debugPrint('âŒ Error assigning sponsor to game: $e');
      throw Exception('Network error: $e');
    }
  }

  /// âœ… NUEVO: Actualizar una asociaciÃ³n de sponsor existente (Para asociar/desasociar pistas)
  /// Endpoint: PUT gamessponsors/:gameId/sponsors/:sponsorId
  /// Este mÃ©todo reutiliza el endpoint existente pero optimizado para el caso de uso de editar asociaciÃ³n
  static Future<GameSponsorAssociation> updateAssociation(
      String gameId,
      String sponsorId,
      UpdateGameSponsorAssociationRequest request, {
        String? token,
      }) async {
    try {
      debugPrint('ðŸ”„ Updating sponsor association...');
      debugPrint('  - Game ID: $gameId');
      debugPrint('  - Sponsor ID: $sponsorId');
      debugPrint('  - Request: ${jsonEncode(request.toJson())}');

      // Validar parÃ¡metros requeridos
      if (gameId.trim().isEmpty) {
        throw Exception('Game ID is required');
      }

      if (sponsorId.trim().isEmpty) {
        throw Exception('Sponsor ID is required');
      }

      if (token == null || token.trim().isEmpty) {
        throw Exception('Authentication token is required');
      }

      // Usar el mÃ©todo existente updateGameSponsor con manejo especÃ­fico de errores
      final response = await updateGameSponsor(gameId, sponsorId, request, token);

      debugPrint('âœ… Association updated successfully');
      return response;

    } catch (e) {
      debugPrint('âŒ Error in updateAssociation: $e');

      // Manejar errores especÃ­ficos segÃºn el mensaje
      final errorMessage = e.toString();

      if (errorMessage.contains('409') ||
          errorMessage.contains('already associated') ||
          errorMessage.contains('This clue is already associated with another sponsor')) {
        throw Exception('Esta pista ya estÃ¡ asociada a otro sponsor en este juego');
      } else if (errorMessage.contains('401') || errorMessage.contains('Unauthorized')) {
        throw Exception('No autorizado. Inicia sesiÃ³n nuevamente');
      } else if (errorMessage.contains('403') || errorMessage.contains('Forbidden')) {
        throw Exception('No tienes permisos para actualizar esta asociaciÃ³n');
      } else if (errorMessage.contains('404') || errorMessage.contains('Not found')) {
        throw Exception('Juego o sponsor no encontrado');
      } else if (errorMessage.contains('timeout')) {
        throw Exception('Tiempo de espera agotado. Verifica tu conexiÃ³n');
      } else if (errorMessage.contains('SocketException') || errorMessage.contains('Network error')) {
        throw Exception('Error de conexiÃ³n. Verifica tu conexiÃ³n a internet');
      } else {
        throw Exception('Error inesperado: ${e.toString()}');
      }
    }
  }


  // Endpoint: POST gamessponsors/:gameId/clues/:clueId/sponsors
  static Future<GameSponsorAssociation> assignSponsorToClue(
      String gameId,
      String clueId,
      AssignSponsorToClueRequest request,
      String token
      ) async {
    try {
      final uri = Uri.parse('$baseUrl/$basePath/$gameId/clues/$clueId/sponsors');

      debugPrint('ðŸš€ Assign sponsor to clue - URL: $uri');
      debugPrint('ðŸ“¤ Assign request: ${jsonEncode(request.toJson())}');

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(request.toJson()),
      );

      debugPrint('ðŸ“¥ Response status: ${response.statusCode}');
      debugPrint('ðŸ“¥ Response body: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return GameSponsorAssociation.fromJson(responseData['data'] ?? responseData);
      } else {
        throw Exception('Assign sponsor to clue failed: ${response.body}');
      }
    } catch (e) {
      debugPrint('âŒ Error assigning sponsor to clue: $e');
      throw Exception('Network error: $e');
    }
  }

  /// âœ… NUEVO: Obtener sponsors de una pista especÃ­fica
  /// Endpoint: GET gamessponsors/:gameId/clues/:clueId/sponsors
  static Future<List<GameSponsorAssociation>> getSponsorsByClue(String gameId, String clueId, String token) async {
    try {
      final uri = Uri.parse('$baseUrl/$basePath/$gameId/clues/$clueId/sponsors');

      debugPrint('ðŸš€ Get sponsors by clue - URL: $uri');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('ðŸ“¥ Response status: ${response.statusCode}');
      debugPrint('ðŸ“¥ Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        if (responseData is List) {
          debugPrint('ðŸ“Š Found ${responseData.length} clue sponsors in response');

          final List<GameSponsorAssociation> associations = [];

          for (final item in responseData) {
            try {
              // âœ… Procesamiento similar al mÃ©todo getGameSponsors
              if (item['sponsorId'] is Map<String, dynamic>) {
                final sponsorData = item['sponsorId'] as Map<String, dynamic>;
                item['sponsorId'] = sponsorData['_id'] ?? sponsorData['id'];
              }

              final association = GameSponsorAssociation.fromJson(item);
              associations.add(association);
            } catch (e) {
              debugPrint('âŒ Error parsing clue sponsor association: $e');
              debugPrint('ðŸ” Item data: $item');
            }
          }

          debugPrint('âœ… Successfully parsed ${associations.length} clue sponsor associations');
          return associations;
        } else {
          throw Exception('Expected array response but got: ${responseData.runtimeType}');
        }
      } else {
        throw Exception('Failed to get clue sponsors: ${response.body}');
      }
    } catch (e) {
      debugPrint('âŒ Error getting clue sponsors: $e');
      throw Exception('Network error: $e');
    }
  }

  /// âœ… NUEVO: Remover sponsor de pista especÃ­fica
  /// Endpoint: DELETE gamessponsors/:gameId/clues/:clueId/sponsors/:sponsorId
  static Future<bool> removeSponsorFromClue(String gameId, String clueId, String sponsorId, String token) async {
    try {
      final uri = Uri.parse('$baseUrl/$basePath/$gameId/clues/$clueId/sponsors/$sponsorId');

      debugPrint('ðŸš€ Remove sponsor from clue - URL: $uri');

      final response = await http.delete(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('ðŸ“¥ Response status: ${response.statusCode}');
      debugPrint('ðŸ“¥ Response body: ${response.body}');

      if (response.statusCode == 204 || response.statusCode == 200) {
        return true;
      } else {
        throw Exception('Remove sponsor from clue failed: ${response.body}');
      }
    } catch (e) {
      debugPrint('âŒ Error removing sponsor from clue: $e');
      throw Exception('Network error: $e');
    }
  }



  /// âœ… WRAPPER: Mantener compatibilidad con mÃ©todo legacy
  static Future<GameSponsorAssociation> createGameSponsorAssociation(
      String gameId,
      CreateGameSponsorAssociationRequest request,
      String token
      ) async {
    final assignRequest = AssignSponsorToGameRequest.fromCreateRequest(request);
    return assignSponsorToGame(gameId, assignRequest, token);
  }

  /// âœ… CORREGIDO: Obtener sponsor especÃ­fico en un juego
  /// Endpoint: GET gamessponsors/:gameId/sponsors/:sponsorId
  static Future<GameSponsorAssociation> getSponsorInGame(String gameId, String sponsorId, String token) async {
    try {
      debugPrint('ðŸš€ Get sponsor in game - URL: $baseUrl/$basePath/$gameId/sponsors/$sponsorId');

      final response = await http.get(
        Uri.parse('$baseUrl/$basePath/$gameId/sponsors/$sponsorId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('ðŸ“¥ Response status: ${response.statusCode}');
      debugPrint('ðŸ“¥ Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return GameSponsorAssociation.fromJson(responseData['data'] ?? responseData);
      } else {
        throw Exception('Failed to get sponsor in game: ${response.body}');
      }
    } catch (e) {
      debugPrint('âŒ Error getting sponsor in game: $e');
      throw Exception('Network error: $e');
    }
  }

  /// âœ… CORREGIDO: Actualizar sponsor en juego
  /// Endpoint: PUT gamessponsors/:gameId/sponsors/:sponsorId
  static Future<GameSponsorAssociation> updateGameSponsor(
      String gameId,
      String sponsorId,
      UpdateGameSponsorAssociationRequest request,
      String token
      ) async {
    try {
      debugPrint('ðŸš€ Update game sponsor - URL: $baseUrl/$basePath/$gameId/sponsors/$sponsorId');
      debugPrint('ðŸ“¤ Update request: ${jsonEncode(request.toJson())}');

      final response = await http.put(
        Uri.parse('$baseUrl/$basePath/$gameId/sponsors/$sponsorId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(request.toJson()),
      );

      debugPrint('ðŸ“¥ Response status: ${response.statusCode}');
      debugPrint('ðŸ“¥ Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return GameSponsorAssociation.fromJson(responseData['data'] ?? responseData);
      } else {
        throw Exception('Update game sponsor failed: ${response.body}');
      }
    } catch (e) {
      debugPrint('âŒ Error updating game sponsor: $e');
      throw Exception('Network error: $e');
    }
  }

  /// âœ… CORREGIDO: Eliminar sponsor de juego
  /// Endpoint: DELETE gamessponsors/:gameId/sponsors/:sponsorId
  static Future<bool> removeSponsorFromGame(String gameId, String sponsorId, String token) async {
    try {
      debugPrint('ðŸš€ Remove sponsor from game - URL: $baseUrl/$basePath/$gameId/sponsors/$sponsorId');

      final response = await http.delete(
        Uri.parse('$baseUrl/$basePath/$gameId/sponsors/$sponsorId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('ðŸ“¥ Response status: ${response.statusCode}');
      debugPrint('ðŸ“¥ Response body: ${response.body}');

      if (response.statusCode == 204 || response.statusCode == 200) {
        return true;
      } else {
        throw Exception('Remove sponsor from game failed: ${response.body}');
      }
    } catch (e) {
      debugPrint('âŒ Error removing sponsor from game: $e');
      throw Exception('Network error: $e');
    }
  }

  /// âœ… WRAPPER: MÃ©todo legacy que mapea al nuevo endpoint
  static Future<bool> deleteGameSponsorAssociation(String associationId, String token) async {
    // NOTA: Este mÃ©todo necesita gameId y sponsorId
    // Por ahora lanza excepciÃ³n indicando que se use el mÃ©todo correcto
    throw Exception('Use removeSponsorFromGame(gameId, sponsorId, token) instead');
  }

  /// âœ… NUEVO: Obtener estadÃ­sticas de sponsors de un juego
  /// Endpoint: GET gamessponsors/:gameId/sponsors/stats
  static Future<Map<String, dynamic>> getGameSponsorStats(String gameId, String token) async {
    try {
      debugPrint('ðŸš€ Get game sponsor stats - URL: $baseUrl/$basePath/$gameId/sponsors/stats');

      final response = await http.get(
        Uri.parse('$baseUrl/$basePath/$gameId/sponsors/stats'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('ðŸ“¥ Response status: ${response.statusCode}');
      debugPrint('ðŸ“¥ Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return responseData['data'] ?? responseData;
      } else {
        throw Exception('Failed to get game sponsor stats: ${response.body}');
      }
    } catch (e) {
      debugPrint('âŒ Error getting game sponsor stats: $e');
      throw Exception('Network error: $e');
    }
  }

  /// âœ… NUEVO: Desbloquear pista usando sponsor
  /// Endpoint: POST gamessponsors/:gameId/sponsors/:sponsorId/unlock
  static Future<bool> unlockClueUsingSponsor(String gameId, String sponsorId, String playerId, String token) async {
    try {
      debugPrint('ðŸš€ Unlock clue using sponsor - URL: $baseUrl/$basePath/$gameId/sponsors/$sponsorId/unlock');

      final response = await http.post(
        Uri.parse('$baseUrl/$basePath/$gameId/sponsors/$sponsorId/unlock'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'playerId': playerId,
          'sponsorId': sponsorId,
          'gameId': gameId,
        }),
      );

      debugPrint('ðŸ“¥ Response status: ${response.statusCode}');
      debugPrint('ðŸ“¥ Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        throw Exception('Failed to unlock clue using sponsor: ${response.body}');
      }
    } catch (e) {
      debugPrint('âŒ Error unlocking clue using sponsor: $e');
      throw Exception('Network error: $e');
    }
  }

  /// âœ… NUEVO: Verificar disponibilidad de sponsor
  /// Endpoint: GET gamessponsors/:gameId/sponsors/:sponsorId/availability
  static Future<Map<String, dynamic>> checkSponsorAvailability(String gameId, String sponsorId, String token, {String? clueId}) async {
    try {
      final uri = Uri.parse('$baseUrl/$basePath/$gameId/sponsors/$sponsorId/availability')
          .replace(queryParameters: clueId != null ? {'clueId': clueId} : null);

      debugPrint('ðŸš€ Check sponsor availability - URL: $uri');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('ðŸ“¥ Response status: ${response.statusCode}');
      debugPrint('ðŸ“¥ Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return responseData['data'] ?? responseData;
      } else {
        throw Exception('Failed to check sponsor availability: ${response.body}');
      }
    } catch (e) {
      debugPrint('âŒ Error checking sponsor availability: $e');
      throw Exception('Network error: $e');
    }
  }

  /// âœ… NUEVO: Obtener historial de sponsors de un jugador
  /// Endpoint: GET gamessponsors/players/:playerId/sponsor-history
  static Future<List<Map<String, dynamic>>> getPlayerSponsorHistory(String playerId, String token) async {
    try {
      debugPrint('ðŸš€ Get player sponsor history - URL: $baseUrl/$basePath/players/$playerId/sponsor-history');

      final response = await http.get(
        Uri.parse('$baseUrl/$basePath/players/$playerId/sponsor-history'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('ðŸ“¥ Response status: ${response.statusCode}');
      debugPrint('ðŸ“¥ Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> historyData = responseData['data'] ?? [];
        return historyData.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to get player sponsor history: ${response.body}');
      }
    } catch (e) {
      debugPrint('âŒ Error getting player sponsor history: $e');
      throw Exception('Network error: $e');
    }
  }

  /// âœ… NUEVO: Obtener juegos de un sponsor
  /// Endpoint: GET gamessponsors/sponsors/:sponsorId/games
  static Future<List<Map<String, dynamic>>> getSponsorGames(String sponsorId, String token) async {
    try {
      debugPrint('ðŸš€ Get sponsor games - URL: $baseUrl/$basePath/sponsors/$sponsorId/games');

      final response = await http.get(
        Uri.parse('$baseUrl/$basePath/sponsors/$sponsorId/games'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('ðŸ“¥ Response status: ${response.statusCode}');
      debugPrint('ðŸ“¥ Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> gamesData = responseData['data'] ?? [];
        return gamesData.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to get sponsor games: ${response.body}');
      }
    } catch (e) {
      debugPrint('âŒ Error getting sponsor games: $e');
      throw Exception('Network error: $e');
    }
  }

  /// âœ… NUEVO: Activar sponsor
  /// Endpoint: PUT gamessponsors/:gameId/sponsors/:sponsorId/activate
  static Future<GameSponsorAssociation> activateSponsor(String gameId, String sponsorId, String token) async {
    try {
      debugPrint('ðŸš€ Activate sponsor - URL: $baseUrl/$basePath/$gameId/sponsors/$sponsorId/activate');

      final response = await http.put(
        Uri.parse('$baseUrl/$basePath/$gameId/sponsors/$sponsorId/activate'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('ðŸ“¥ Response status: ${response.statusCode}');
      debugPrint('ðŸ“¥ Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return GameSponsorAssociation.fromJson(responseData['data'] ?? responseData);
      } else {
        throw Exception('Failed to activate sponsor: ${response.body}');
      }
    } catch (e) {
      debugPrint('âŒ Error activating sponsor: $e');
      throw Exception('Network error: $e');
    }
  }

  /// âœ… NUEVO: Desactivar sponsor
  /// Endpoint: PUT gamessponsors/:gameId/sponsors/:sponsorId/deactivate
  static Future<GameSponsorAssociation> deactivateSponsor(String gameId, String sponsorId, String token) async {
    try {
      debugPrint('ðŸš€ Deactivate sponsor - URL: $baseUrl/$basePath/$gameId/sponsors/$sponsorId/deactivate');

      final response = await http.put(
        Uri.parse('$baseUrl/$basePath/$gameId/sponsors/$sponsorId/deactivate'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('ðŸ“¥ Response status: ${response.statusCode}');
      debugPrint('ðŸ“¥ Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return GameSponsorAssociation.fromJson(responseData['data'] ?? responseData);
      } else {
        throw Exception('Failed to deactivate sponsor: ${response.body}');
      }
    } catch (e) {
      debugPrint('âŒ Error deactivating sponsor: $e');
      throw Exception('Network error: $e');
    }
  }

  // ===============================
  // MÃ‰TODOS ADICIONALES DE SPONSORS
  // ===============================

  /// âœ… NUEVO: Obtener todos los sponsors (para uso general)
  /// Endpoint: GET /sponsors
  static Future<Map<String, dynamic>> getAllSponsors(String token, {
    int page = 1,
    int limit = 10,
    String? search,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final uri = Uri.parse('$baseUrl/sponsors').replace(queryParameters: queryParams);

      debugPrint('ðŸš€ Get all sponsors - URL: $uri');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('ðŸ“¥ Response status: ${response.statusCode}');
      debugPrint('ðŸ“¥ Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        // âœ… Si hay sponsors en la respuesta, manejar logos nulos
        if (responseData.containsKey('data') && responseData['data'] is Map) {
          final dataMap = responseData['data'] as Map<String, dynamic>;
          if (dataMap.containsKey('sponsors')) {
            final List<dynamic> sponsorsData = dataMap['sponsors'];
            final List<Sponsor> sponsors = sponsorsData.map((json) {
              if (json['logo'] == null) {
                json['logo'] = '';
              }
              return Sponsor.fromJson(json);
            }).toList();

            // Actualizar la estructura con sponsors procesados
            dataMap['sponsors'] = sponsors.map((s) => s.toJson()).toList();
          }
        }

        return responseData['data'] ?? {};
      } else {
        throw Exception('Failed to get sponsors: ${response.body}');
      }
    } catch (e) {
      debugPrint('âŒ Error getting sponsors: $e');
      throw Exception('Network error: $e');
    }
  }

  /// âœ… NUEVO: Obtener sponsor por ID
  /// Endpoint: GET /sponsors/:id
  static Future<Sponsor> getSponsorById(String sponsorId, String token) async {
    try {
      debugPrint('ðŸš€ Get sponsor by ID - URL: $baseUrl/sponsors/$sponsorId');

      final response = await http.get(
        Uri.parse('$baseUrl/sponsors/$sponsorId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('ðŸ“¥ Response status: ${response.statusCode}');
      debugPrint('ðŸ“¥ Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final sponsorData = responseData['sponsor'];

        // âœ… Manejar logo nulo
        if (sponsorData['logo'] == null) {
          sponsorData['logo'] = '';
        }

        return Sponsor.fromJson(sponsorData);
      } else {
        throw Exception('Failed to get sponsor: ${response.body}');
      }
    } catch (e) {
      debugPrint('âŒ Error getting sponsor: $e');
      throw Exception('Network error: $e');
    }
  }

  /// âœ… NUEVO: Buscar sponsor por NIT
  /// Endpoint: GET /sponsors/nit/:nit
  static Future<Sponsor?> getSponsorByNit(String nit, String token) async {
    try {
      debugPrint('ðŸš€ Get sponsor by NIT - URL: $baseUrl/sponsors/nit/$nit');

      final response = await http.get(
        Uri.parse('$baseUrl/sponsors/nit/$nit'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('ðŸ“¥ Response status: ${response.statusCode}');
      debugPrint('ðŸ“¥ Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final sponsorData = responseData['sponsor'];

        if (sponsorData != null) {
          // âœ… Manejar logo nulo
          if (sponsorData['logo'] == null) {
            sponsorData['logo'] = '';
          }
          return Sponsor.fromJson(sponsorData);
        }

        return null;
      } else {
        throw Exception('Failed to get sponsor by NIT: ${response.body}');
      }
    } catch (e) {
      debugPrint('âŒ Error getting sponsor by NIT: $e');
      throw Exception('Network error: $e');
    }
  }

  /// âœ… NUEVO: Obtener conteo de sponsors
  /// Endpoint: GET /sponsors/count
  static Future<int> getSponsorsCount(String token) async {
    try {
      debugPrint('ðŸš€ Get sponsors count - URL: $baseUrl/sponsors/count');

      final response = await http.get(
        Uri.parse('$baseUrl/sponsors/count'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('ðŸ“¥ Response status: ${response.statusCode}');
      debugPrint('ðŸ“¥ Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return responseData['count'] ?? 0;
      } else {
        throw Exception('Failed to get sponsors count: ${response.body}');
      }
    } catch (e) {
      debugPrint('âŒ Error getting sponsors count: $e');
      throw Exception('Network error: $e');
    }
  }

  /// âœ… WRAPPER: Para mantener compatibilidad
  static Future<bool> recordSponsorUnlock(String associationId, String playerId, String token) async {
    throw Exception('Use unlockClueUsingSponsor(gameId, sponsorId, playerId, token) instead');
  }

  /// âœ… ACTUALIZADO: Obtener sponsors disponibles para un juego
  /// Endpoint: GET /sponsors (con filtros opcionales)
  static Future<List<Sponsor>> getAvailableSponsorsForGame(String gameId, String token, {
    int page = 1,
    int limit = 50,
    String? search,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final uri = Uri.parse('$baseUrl/sponsors').replace(queryParameters: queryParams);

      debugPrint('ðŸš€ Get available sponsors - URL: $uri');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('ðŸ“¥ Response status: ${response.statusCode}');
      debugPrint('ðŸ“¥ Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        // âœ… Manejar estructura especÃ­fica del backend de sponsors
        if (responseData.containsKey('data') && responseData['data'] is Map) {
          final dataMap = responseData['data'] as Map<String, dynamic>;
          final List<dynamic> sponsorsData = dataMap['sponsors'] ?? [];

          // âœ… Manejar logos nulos (tu modelo requiere logo pero backend puede enviarlo como null)
          final List<Sponsor> sponsors = sponsorsData.map((json) {
            // Si logo es null, asignar string vacÃ­o para evitar errores
            if (json['logo'] == null) {
              json['logo'] = '';
            }
            return Sponsor.fromJson(json);
          }).toList();

          return sponsors;
        } else {
          throw Exception('Estructura de respuesta inesperada');
        }
      } else {
        throw Exception('Failed to get available sponsors: ${response.body}');
      }
    } catch (e) {
      debugPrint('âŒ Error getting available sponsors: $e');
      throw Exception('Network error: $e');
    }
  }

  /// âœ… WRAPPER: Para pistas colaborativas (necesita endpoint especÃ­fico)
  /// âœ… IMPLEMENTADO: Obtener pistas colaborativas de un juego
  /// Endpoint: GET /games/:id/collaborative-clues
  static Future<List<Clue>> getCollaborativeClues(String gameId, String token) async {
    try {
      // âœ… Endpoint correcto para obtener pistas colaborativas
      final uri = Uri.parse('$baseUrl/api/games/$gameId/collaborative-clues');

      debugPrint('ðŸš€ Get collaborative clues - URL: $uri');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('ðŸ“¥ Response status: ${response.statusCode}');
      debugPrint('ðŸ“¥ Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        // âœ… Verificar estructura de respuesta exitosa
        if (responseData['success'] == true && responseData.containsKey('data')) {
          final Map<String, dynamic> data = responseData['data'];
          final List<dynamic> collaborativeCluesData = data['collaborativeClues'] ?? [];

          debugPrint('ðŸ“Š Found ${collaborativeCluesData.length} collaborative clues in response');

          // âœ… Convertir cada pista colaborativa a modelo Clue
          final List<Clue> collaborativeClues = [];

          for (final clueData in collaborativeCluesData) {
            try {
              // âœ… Agregar campos requeridos que pueden faltar en la respuesta del backend
              final Map<String, dynamic> processedClueData = Map<String, dynamic>.from(clueData);

              // Asegurar que la pista se marque como colaborativa
              processedClueData['isCollaborative'] = true;

              // Asegurar gameId si no viene en la respuesta
              if (!processedClueData.containsKey('gameId')) {
                processedClueData['gameId'] = gameId;
              }

              // Asegurar type si no viene (las colaborativas suelen ser location)
              if (!processedClueData.containsKey('type')) {
                processedClueData['type'] = 'location';
              }

              // Manejar el campo location si viene como objeto
              if (processedClueData.containsKey('location') && processedClueData['location'] != null) {
                final locationData = processedClueData['location'] as Map<String, dynamic>;
                // Extraer lat/lng para compatibilidad con modelo Clue
                if (locationData.containsKey('latitude')) {
                  processedClueData['latitude'] = locationData['latitude'];
                }
                if (locationData.containsKey('longitude')) {
                  processedClueData['longitude'] = locationData['longitude'];
                }
              }

              // Asegurar idPista si no viene
              if (!processedClueData.containsKey('idPista')) {
                processedClueData['idPista'] = processedClueData['_id'] ?? processedClueData['id'] ?? 'UNKNOWN';
              }

              final clue = Clue.fromJson(processedClueData);
              collaborativeClues.add(clue);

            } catch (e) {
              debugPrint('âŒ Error parsing collaborative clue: $e');
              debugPrint('ðŸ” Clue data: $clueData');
              // Continuar con la siguiente pista en caso de error
            }
          }

          debugPrint('âœ… Successfully parsed ${collaborativeClues.length} collaborative clues');
          return collaborativeClues;

        } else {
          throw Exception('Respuesta del servidor sin estructura de Ã©xito esperada');
        }
      } else {
        // âœ… Manejar respuestas de error del backend
        final Map<String, dynamic> errorData = jsonDecode(response.body);
        final String errorMessage = errorData['message'] ?? 'Error desconocido';
        throw Exception('Failed to get collaborative clues: $errorMessage');
      }
    } catch (e) {
      debugPrint('âŒ Error getting collaborative clues: $e');
      throw Exception('Network error: $e');
    }
  }

  /// âœ… WRAPPER: Para validaciones (usando checkSponsorAvailability)
  static Future<bool> canAssignSponsorToClue(String gameId, String sponsorId, String clueId, String token) async {
    try {
      final availability = await checkSponsorAvailability(gameId, sponsorId, token, clueId: clueId);
      return availability['available'] ?? false;
    } catch (e) {
      return false;
    }
  }

  /// âœ… WRAPPER: Para verificar asociaciÃ³n (usando getSponsorInGame)
  static Future<bool> isSponsorAssociatedToGame(String gameId, String sponsorId, String token) async {
    try {
      await getSponsorInGame(gameId, sponsorId, token);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// âœ… WRAPPER: Para obtener asociaciones por sponsor
  static Future<List<GameSponsorAssociation>> getAssociationsBySponsor(String sponsorId, String token) async {
    try {
      final games = await getSponsorGames(sponsorId, token);
      // TODO: Convertir a GameSponsorAssociation o usar endpoint especÃ­fico
      return [];
    } catch (e) {
      return [];
    }
  }

/// âœ… WRAPPER: Para obtener todas las asociaciones (usando query params)
/*static Future<List<GameSponsorAssociation>> getAllAssociations(String token, {
    int page = 1,
    int limit = 10,
    String? gameId,
    String? sponsorId,
    SponsorshipType? sponsorshipType,
  }) async {
    if (gameId != null) {
      final queryParams = GameSponsorQueryParams(
        page: page,
        limit: limit,
        sponsorId: sponsorId,
        sponsorshipType: sponsorshipType?.name,
      );
      return getGameSponsors(gameId, token, queryParams: queryParams);
    } else {
      // NecesitarÃ­a un endpoint global para todas las asociaciones
      debugPrint('âš ï¸ getAllAssociations needs global endpoint');
      return [];
    }
  }*/
}