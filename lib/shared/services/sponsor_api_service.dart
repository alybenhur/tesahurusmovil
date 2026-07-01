// lib/shared/services/sponsor_api_service.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/sponsor_models.dart';

class SponsorApiService {
  static const String baseUrl = 'https://tesaurusbacked.onrender.com';

  /// Obtener juegos disponibles para un sponsor
  static Future<Map<String, dynamic>?> getAvailableGames(String sponsorId) async {
    try {
      debugPrint('🚀 Get available games - URL: $baseUrl/gamessponsors/$sponsorId/available-games');

      final response = await http.get(
        Uri.parse('$baseUrl/gamessponsors/$sponsorId/available-games'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      debugPrint('🔥 Response status: ${response.statusCode}');
      debugPrint('🔥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return responseData;
      } else {
        throw Exception('Failed to get available games: ${response.body}');
      }
    } catch (e) {
      debugPrint('❌ Error getting available games: $e');
      throw Exception('Network error: $e');
    }
  }

  /// Realizar puja en una pista
  static Future<PlaceBidResponse> placeBidOnClue(
      String gameId,
      String clueId,
      String sponsorId,
      int bidAmount,
      String token,
      ) async {
    try {
      debugPrint('🚀 Place bid on clue - URL: $baseUrl/auctions/game/$gameId/bid');

      final response = await http.post(
        Uri.parse('$baseUrl/auctions/game/$gameId/bid'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'clueId': clueId,
          'sponsorId': sponsorId,
          'bidAmount': bidAmount,
        }),
      );

      debugPrint('🔥 Response status: ${response.statusCode}');
      debugPrint('🔥 Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return PlaceBidResponse.fromJson(responseData);
      } else {
        final Map<String, dynamic> errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to place bid');
      }
    } catch (e) {
      debugPrint('❌ Error placing bid: $e');
      throw Exception('Network error: $e');
    }
  }

  /// Validar puja
  static Future<Map<String, dynamic>> validateBid(
      String gameId,
      String clueId,
      String sponsorId,
      int bidAmount,
      String token,
      ) async {
    try {
      debugPrint('🚀 Validate bid - URL: $baseUrl/auctions/game/$gameId/validate-bid');

      final response = await http.post(
        Uri.parse('$baseUrl/auctions/game/$gameId/validate-bid'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'clueId': clueId,
          'sponsorId': sponsorId,
          'bidAmount': bidAmount,
        }),
      );

      debugPrint('🔥 Response status: ${response.statusCode}');
      debugPrint('🔥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return responseData;
      } else {
        return {'valid': false, 'message': 'Validation failed'};
      }
    } catch (e) {
      debugPrint('❌ Error validating bid: $e');
      return {'valid': false, 'message': 'Network error: $e'};
    }
  }

  /// Obtener pujas activas del usuario
  static Future<Map<String, dynamic>?> getActiveBids(String userId, String token) async {
    try {
      debugPrint('🚀 Get active bids - URL: $baseUrl/user/$userId/active-bids');

      final response = await http.get(
        Uri.parse('$baseUrl/user/$userId/active-bids'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('🔥 Response status: ${response.statusCode}');
      debugPrint('🔥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        if (responseData.containsKey('activeBids') &&
            responseData.containsKey('totalActiveBids') &&
            responseData.containsKey('sponsorInfo')) {
          return responseData;
        } else {
          throw Exception('Estructura de respuesta inválida del servidor');
        }
      } else if (response.statusCode == 404) {
        return {
          'activeBids': [],
          'totalActiveBids': 0,
          'sponsorInfo': {'id': userId, 'name': 'Usuario'}
        };
      } else {
        throw Exception('Error del servidor: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error getting active bids: $e');
      throw Exception('Error al obtener pujas activas: $e');
    }
  }

  /// Actualizar una puja existente
  static Future<PlaceBidResponse> updateExistingBid(
      String gameId,
      String clueId,
      String sponsorId,
      int newAmount,
      String token,
      ) async {
    try {
      debugPrint('🚀 Update existing bid - URL: $baseUrl/auctions/game/$gameId/bid');

      final response = await http.put(
        Uri.parse('$baseUrl/auctions/game/$gameId/bid'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'clueId': clueId,
          'sponsorId': sponsorId,
          'newAmount': newAmount,
        }),
      );

      debugPrint('🔥 Response status: ${response.statusCode}');
      debugPrint('🔥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return PlaceBidResponse.fromJson(responseData);
      } else {
        final Map<String, dynamic> errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update bid');
      }
    } catch (e) {
      debugPrint('❌ Error updating bid: $e');
      throw Exception('Error al actualizar la puja: $e');
    }
  }

  /// Validar actualización de puja
  static Future<Map<String, dynamic>> validateBidUpdate(
      String gameId,
      String clueId,
      String sponsorId,
      int newAmount,
      String token,
      ) async {
    try {
      debugPrint('🚀 Validate bid update - URL: $baseUrl/auctions/game/$gameId/validate-update');

      final response = await http.post(
        Uri.parse('$baseUrl/auctions/game/$gameId/validate-update'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'clueId': clueId,
          'sponsorId': sponsorId,
          'newAmount': newAmount,
        }),
      );

      debugPrint('🔥 Response status: ${response.statusCode}');
      debugPrint('🔥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return responseData;
      } else {
        final Map<String, dynamic> errorData = jsonDecode(response.body);
        return {
          'valid': false,
          'message': errorData['message'] ?? 'Error al validar la actualización de puja'
        };
      }
    } catch (e) {
      debugPrint('❌ Error validating bid update: $e');
      return {
        'valid': false,
        'message': 'Error al validar la actualización de puja: $e'
      };
    }
  }

  /// Obtener notificaciones de pujas
  static Future<List<Map<String, dynamic>>> getBidNotifications(
      String userId,
      String token, {
        bool unreadOnly = false,
      }) async {
    try {
      String url = '$baseUrl/user/$userId/bid-notifications';
      if (unreadOnly) {
        url += '?unread=true';
      }

      debugPrint('🚀 Get bid notifications - URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('🔥 Response status: ${response.statusCode}');
      debugPrint('🔥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        if (responseData['notifications'] != null) {
          return List<Map<String, dynamic>>.from(responseData['notifications']);
        } else {
          return [];
        }
      } else if (response.statusCode == 404) {
        return [];
      } else {
        throw Exception('Error del servidor: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error getting bid notifications: $e');
      throw Exception('Error al obtener notificaciones: $e');
    }
  }

  /// Obtener historial de patrocinios del sponsor
  static Future<Map<String, dynamic>?> getSponsorHistory(
      String sponsorId,
      String token,
      ) async {
    try {
      final url = Uri.parse('$baseUrl/sponsors/$sponsorId/history');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 GET $url - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data;
      } else {
        print('❌ Error obteniendo historial: ${response.body}');
        return null;
      }
    } catch (e) {
      print('❌ Error en getSponsorHistory: $e');
      return null;
    }
  }

  /// Exportar historial de patrocinios
  static Future<Map<String, dynamic>?> exportSponsorHistory(
      String sponsorId,
      String token, {
        String format = 'csv',
      }) async {
    try {
      final url = Uri.parse('$baseUrl/sponsors/$sponsorId/history/export?format=$format');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 GET $url - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data;
      } else {
        print('❌ Error exportando historial: ${response.body}');
        return null;
      }
    } catch (e) {
      print('❌ Error en exportSponsorHistory: $e');
      return null;
    }
  }

  /// Marcar notificaciones como leídas
  static Future<bool> markNotificationsAsRead(
      String userId,
      List<String> notificationIds,
      String token,
      ) async {
    try {
      debugPrint('🚀 Mark notifications as read - URL: $baseUrl/user/$userId/notifications/mark-read');

      final response = await http.put(
        Uri.parse('$baseUrl/user/$userId/notifications/mark-read'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'notificationIds': notificationIds,
        }),
      );

      debugPrint('🔥 Response status: ${response.statusCode}');
      debugPrint('🔥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        return true;
      } else {
        throw Exception('Error del servidor: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error marking notifications as read: $e');
      return false;
    }
  }

  /// Obtener todos los sponsors
  static Future<List<Sponsor>> getSponsors(String token) async {
    try {
      debugPrint('🚀 Get sponsors - URL: $baseUrl/sponsors');

      final response = await http.get(
        Uri.parse('$baseUrl/sponsors'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        // Manejar diferentes estructuras de respuesta
        List<dynamic> sponsorsData;
        if (responseData.containsKey('data') && responseData['data'] is Map) {
          final dataMap = responseData['data'] as Map<String, dynamic>;
          sponsorsData = dataMap['sponsors'] ?? [];
        } else if (responseData.containsKey('sponsors')) {
          sponsorsData = responseData['sponsors'];
        } else {
          sponsorsData = [];
        }

        final List<Sponsor> sponsors = sponsorsData.map((json) {
          // Manejar logo nulo
          if (json['logo'] == null) {
            json['logo'] = '';
          }
          return Sponsor.fromJson(json);
        }).toList();

        debugPrint('✅ Sponsors cargados: ${sponsors.length}');
        return sponsors;
      } else {
        throw Exception('Failed to get sponsors: ${response.body}');
      }
    } catch (e) {
      debugPrint('❌ Error getting sponsors: $e');
      throw Exception('Network error: $e');
    }
  }

  /// Crear un nuevo sponsor
  static Future<Sponsor> createSponsor(CreateSponsorRequest request, String token) async {
    try {
      debugPrint('🚀 Create sponsor - URL: $baseUrl/sponsors');

      final response = await http.post(
        Uri.parse('$baseUrl/sponsors'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(request.toJson()),
      );

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final sponsorData = responseData['sponsor'] ?? responseData['data'] ?? responseData;

        if (sponsorData['logo'] == null) {
          sponsorData['logo'] = '';
        }

        return Sponsor.fromJson(sponsorData);
      } else {
        final Map<String, dynamic> errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to create sponsor');
      }
    } catch (e) {
      debugPrint('❌ Error creating sponsor: $e');
      throw Exception('Network error: $e');
    }
  }

  /// Actualizar un sponsor
  static Future<Sponsor> updateSponsor(String sponsorId, UpdateSponsorRequest request, String token) async {
    try {
      debugPrint('🚀 Update sponsor - URL: $baseUrl/sponsors/$sponsorId');

      final response = await http.put(
        Uri.parse('$baseUrl/sponsors/$sponsorId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(request.toJson()),
      );

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final sponsorData = responseData['sponsor'] ?? responseData['data'] ?? responseData;

        if (sponsorData['logo'] == null) {
          sponsorData['logo'] = '';
        }

        return Sponsor.fromJson(sponsorData);
      } else {
        final Map<String, dynamic> errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update sponsor');
      }
    } catch (e) {
      debugPrint('❌ Error updating sponsor: $e');
      throw Exception('Network error: $e');
    }
  }

  /// Eliminar un sponsor
  static Future<bool> deleteSponsor(String sponsorId, String token) async {
    try {
      debugPrint('🚀 Delete sponsor - URL: $baseUrl/sponsors/$sponsorId');

      final response = await http.delete(
        Uri.parse('$baseUrl/sponsors/$sponsorId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      debugPrint('❌ Error deleting sponsor: $e');
      throw Exception('Network error: $e');
    }
  }

  /// Verificar si un NIT existe
  static Future<bool> checkNitExists(String nit, String token, {String? excludeId}) async {
    try {
      String url = '$baseUrl/sponsors/check-nit/$nit';
      if (excludeId != null) {
        url += '?excludeId=$excludeId';
      }

      debugPrint('🚀 Check NIT exists - URL: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('📥 Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return responseData['exists'] ?? false;
      } else {
        return false;
      }
    } catch (e) {
      debugPrint('❌ Error checking NIT: $e');
      return false;
    }
  }

  /// Subir logo de sponsor
  static Future<String> uploadSponsorLogo(String filePath, String token) async {
    try {
      debugPrint('🚀 Upload sponsor logo - URL: $baseUrl/sponsors/upload-logo');

      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/sponsors/upload-logo'));
      request.headers['Authorization'] = 'Bearer $token';
      request.files.add(await http.MultipartFile.fromPath('logo', filePath));

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return responseData['logoUrl'] ?? responseData['url'] ?? '';
      } else {
        throw Exception('Failed to upload logo');
      }
    } catch (e) {
      debugPrint('❌ Error uploading logo: $e');
      throw Exception('Network error: $e');
    }
  }

  /// Obtener estadísticas de sponsors
  static Future<Map<String, dynamic>> getSponsorsStats(String token) async {
    try {
      debugPrint('🚀 Get sponsors stats - URL: $baseUrl/sponsors/stats');

      final response = await http.get(
        Uri.parse('$baseUrl/sponsors/stats'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return responseData['stats'] ?? responseData['data'] ?? responseData;
      } else {
        throw Exception('Failed to get stats');
      }
    } catch (e) {
      debugPrint('❌ Error getting stats: $e');
      throw Exception('Network error: $e');
    }
  }
}