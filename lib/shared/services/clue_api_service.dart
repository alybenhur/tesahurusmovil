// lib/shared/services/clue_api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import '../models/api_response.dart';
import '../models/clue_models.dart' hide ApiResponse;

class ClueApiService {
  // static const String baseUrl = 'http://localhost:3000';
  //static const String baseUrl = 'http://192.168.42.90:3000';
  static const String baseUrl = 'https://tesaurusbacked.onrender.com';
  static const String cluesEndpoint = '/api/games';

  // ✅ UNIFICADO: Headers con autenticación requerida
  static Map<String, String> _getAuthHeaders(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static Map<String, String> _headersWithAuth(String? token) {
    final headers = Map<String, String>.from(_headers);
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }


  Future<ApiResponse> getClueById(String clueId, String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/clues/$clueId'),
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
          message: responseData['message'] ?? 'Error al obtener la pista',
        );
      }
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Error de conexión: ${e.toString()}',
      );
    }
  }

  static Future<bool> isClueCollaborative(String clueId, String token) async {
    try {
      print('🔍 Verificando si pista es colaborativa: $clueId');

      final response = await http.get(
        Uri.parse('$baseUrl/clues/$clueId'),
        headers: _getAuthHeaders(token),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final clueData = responseData['data'] as Map<String, dynamic>?;
        final isCollaborative = clueData?['isCollaborative'] as bool? ?? false;

        print('📋 Resultado verificación colaborativa: $isCollaborative');
        return isCollaborative;
      }

      return false;
    } catch (e) {
      print('❌ Error verificando si pista es colaborativa: $e');
      return false;
    }
  }


  Future<ApiResponse> getClueByQRCode(String qrCode, String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/clues/qr/$qrCode'),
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
          message: responseData['message'] ?? 'Error al buscar la pista',
        );
      }
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Error de conexión: ${e.toString()}',
      );
    }
  }

  /// Crear una nueva pista
  static Future<ApiResponse<Clue>> createClue(CreateClueRequest request, String token) async {
    try {
      final url = Uri.parse('$baseUrl$cluesEndpoint');

      final response = await http.post(
        url,
        headers: _getAuthHeaders(token),
        body: jsonEncode(request.toJson()),
      );

      debugPrint('Create Clue Response Status: ${response.statusCode}');
      debugPrint('Create Clue Response Body: ${response.body}');

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return ApiResponse<Clue>.success(
          data: Clue.fromJson(responseData['data']),
          message: responseData['message'] ?? 'Pista creada exitosamente',
        );
      } else {
        return ApiResponse<Clue>.error(
          message: responseData['message'] ?? 'Error al crear la pista',
          statusCode: response.statusCode,
          errors: responseData['error']?.toString(),
        );
      }
    } catch (e) {
      debugPrint('Error in createClue: $e');
      return ApiResponse<Clue>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }



  // REEMPLAZAR el método discoverClueQr en clue_api_service.dart
// REEMPLAZAR el método discoverClueQr en clue_api_service.dart


  static Future<ApiResponse> discoverClueQr(
      String clueId,
      String userId,
      double latitude,
      double longitude,
      String token,
      ) async {
    try {
      print('🔄 ClueApiService.discoverClue iniciado');
      print('  - Clue ID: $clueId');
      print('  - User ID: $userId');
      print('  - Ubicación: $latitude, $longitude');

      final url = Uri.parse('$baseUrl$cluesEndpoint/clues/discover');

      final body = {
        'clueId': clueId.toString().trim(),
        'playerId': userId.toString().trim(),
        'latitude': latitude,
        'longitude': longitude,
      };

      print('📡 Enviando POST a: $url');
      print('📦 Body: $body');

      final response = await http.post(
        url,
        headers: _getAuthHeaders(token),
        body: jsonEncode(body),
      );

      print('📡 Respuesta HTTP:');
      print('  - Status Code: ${response.statusCode}');
      print('  - Headers: ${response.headers}');
      print('  - Body: ${response.body}');

      if (response.body.isEmpty) {
        print('❌ Respuesta vacía del servidor');
        return ApiResponse(
          success: false,
          message: 'Respuesta vacía del servidor',
          data: null,
          statusCode: response.statusCode,
        );
      }

      Map<String, dynamic> jsonResponse;
      try {
        jsonResponse = jsonDecode(response.body);
      } catch (e) {
        print('❌ Error parseando JSON: $e');
        print('❌ Raw response: ${response.body}');
        return ApiResponse(
          success: false,
          message: 'Error en el formato de respuesta del servidor',
          data: null,
          statusCode: response.statusCode,
        );
      }

      if (response.statusCode == 200) {
        print('✅ Pista descubierta exitosamente');
        bool? isCollaborative;
        CollaborativeStatusInfo? collaborativeStatus;
        Map<String, dynamic>? gameProgress;
        Map<String, dynamic>? clueData;

        if (jsonResponse.containsKey('success') &&
            jsonResponse['success'] == true &&
            jsonResponse.containsKey('data')) {
          final data = jsonResponse['data'] as Map<String, dynamic>;

          clueData = data['clue'] as Map<String, dynamic>? ?? {};
          isCollaborative = data['isCollaborative'] as bool? ?? clueData['isCollaborative'] as bool? ?? false;

          if (isCollaborative == true && data.containsKey('collaborativeStatus')) {
            try {
              collaborativeStatus = CollaborativeStatusInfo.fromJson(
                data['collaborativeStatus'] as Map<String, dynamic>,
              );
              print('🤝 Pista colaborativa detectada: ${collaborativeStatus.currentParticipants}/${collaborativeStatus.requiredParticipants} jugadores');
            } catch (e) {
              print('⚠️ Error parseando collaborativeStatus: $e');
            }
          }

          if (data.containsKey('gameProgress')) {
            gameProgress = data['gameProgress'] as Map<String, dynamic>?;
          }

          return ApiResponse(
            success: true,
            message: _extractMessage(jsonResponse),
            data: clueData,
            statusCode: response.statusCode,
            isCollaborative: isCollaborative,
            collaborativeStatus: collaborativeStatus,
            gameProgress: gameProgress,
          );
        } else {
          print('⚠️ Respuesta 200 pero estructura inesperada');
          return ApiResponse(
            success: true,
            message: _extractMessage(jsonResponse),
            data: jsonResponse,
            statusCode: response.statusCode,
            isCollaborative: false,
          );
        }
      } else if (response.statusCode == 400) {
        print('⚠️ Error de validación: ${_extractMessage(jsonResponse)}');
        return ApiResponse(
          success: false,
          message: _extractMessage(jsonResponse),
          data: null,
          statusCode: response.statusCode,
        );
      } else if (response.statusCode == 404) {
        print('❌ Pista no encontrada');
        return ApiResponse(
          success: false,
          message: _extractMessage(jsonResponse, 'Pista no encontrada'),
          data: null,
          statusCode: response.statusCode,
        );
      } else {
        print('❌ Error HTTP ${response.statusCode}: ${_extractMessage(jsonResponse)}');
        return ApiResponse(
          success: false,
          message: _extractMessage(jsonResponse, 'Error del servidor'),
          data: null,
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      print('❌ Excepción en ClueApiService.discoverClue: $e');
      return ApiResponse(
        success: false,
        message: 'Error de conexión: ${e.toString()}',
        data: null,
        statusCode: 0,
      );
    }
  }


/*  static Future<ApiResponse> discoverClueQr(String clueId, String userId) async {
    try {
      print('🔄 ClueApiService.discoverClue iniciado');
      print('  - Clue ID: $clueId');
      print('  - User ID: $userId');
      final url = Uri.parse('$baseUrl$cluesEndpoint/clues/discover');

      // ASEGURAR que los parámetros sean strings
      final body = {
        'clueId': clueId.toString().trim(),
        'playerId': userId.toString().trim(),
      };

      print('📡 Enviando POST a: $url');
      print('📦 Body: $body');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      );

      print('📡 Respuesta HTTP:');
      print('  - Status Code: ${response.statusCode}');
      print('  - Headers: ${response.headers}');
      print('  - Body: ${response.body}');

      // Validar que la respuesta no esté vacía
      if (response.body.isEmpty) {
        print('❌ Respuesta vacía del servidor');
        return ApiResponse(
          success: false,
          message: 'Respuesta vacía del servidor',
          data: null,
        );
      }

      // Parsear respuesta JSON con manejo de errores
      Map<String, dynamic> jsonResponse;
      try {
        final decoded = jsonDecode(response.body);

        if (decoded is List) {
          print('⚠️ Respuesta es una lista, pero se esperaba un objeto');
          return ApiResponse(
            success: false,
            message: 'Formato de respuesta inesperado (lista en lugar de objeto)',
            data: null,
          );
        } else if (decoded is Map<String, dynamic>) {
          jsonResponse = decoded;
        } else {
          print('❌ Tipo de respuesta no válido: ${decoded.runtimeType}');
          return ApiResponse(
            success: false,
            message: 'Formato de respuesta no válido',
            data: null,
          );
        }
      } catch (e) {
        print('❌ Error parseando JSON: $e');
        print('❌ Raw response: ${response.body}');
        return ApiResponse(
          success: false,
          message: 'Error en el formato de respuesta del servidor',
          data: null,
        );
      }

      // Manejar respuestas según código HTTP
      if (response.statusCode == 200) {
        print('✅ Pista descubierta exitosamente');

        // ✅ NUEVO: Parsear datos colaborativos
        bool? isCollaborative;
        CollaborativeStatusInfo? collaborativeStatus;
        Map<String, dynamic>? gameProgress;

        // Verificar estructura de respuesta exitosa
        if (jsonResponse.containsKey('success') &&
            jsonResponse['success'] == true &&
            jsonResponse.containsKey('data')) {

          final data = jsonResponse['data'] as Map<String, dynamic>;

          // ✅ NUEVO: Extraer información colaborativa
          isCollaborative = data['isCollaborative'] as bool?;

          if (isCollaborative == true && data.containsKey('collaborativeStatus')) {
            try {
              collaborativeStatus = CollaborativeStatusInfo.fromJson(
                  data['collaborativeStatus'] as Map<String, dynamic>
              );
              print('🤝 Pista colaborativa detectada: ${collaborativeStatus.currentParticipants}/${collaborativeStatus.requiredParticipants} jugadores');
            } catch (e) {
              print('⚠️ Error parseando collaborativeStatus: $e');
            }
          }

          // ✅ NUEVO: Extraer progreso del juego
          if (data.containsKey('gameProgress')) {
            gameProgress = data['gameProgress'] as Map<String, dynamic>?;
          }

          return ApiResponse(
            success: true,
            message: _extractMessage(jsonResponse),
            data: data,
            // ✅ NUEVO: Incluir datos colaborativos
            isCollaborative: isCollaborative,
            collaborativeStatus: collaborativeStatus,
            gameProgress: gameProgress,
          );
        } else {
          // Respuesta 200 pero sin estructura esperada
          print('⚠️ Respuesta 200 pero estructura inesperada');

          // ✅ NUEVO: Intentar extraer datos colaborativos de la respuesta directa
          isCollaborative = jsonResponse['isCollaborative'] as bool?;

          if (isCollaborative == true && jsonResponse.containsKey('collaborativeStatus')) {
            try {
              collaborativeStatus = CollaborativeStatusInfo.fromJson(
                  jsonResponse['collaborativeStatus'] as Map<String, dynamic>
              );
            } catch (e) {
              print('⚠️ Error parseando collaborativeStatus directo: $e');
            }
          }

          if (jsonResponse.containsKey('gameProgress')) {
            gameProgress = jsonResponse['gameProgress'] as Map<String, dynamic>?;
          }

          return ApiResponse(
            success: true,
            message: _extractMessage(jsonResponse),
            data: jsonResponse,
            // ✅ NUEVO: Incluir datos colaborativos
            isCollaborative: isCollaborative,
            collaborativeStatus: collaborativeStatus,
            gameProgress: gameProgress,
          );
        }
      } else if (response.statusCode == 400) {
        // Error de validación (pista no es la siguiente, etc.)
        print('⚠️ Error de validación: ${_extractMessage(jsonResponse)}');
        return ApiResponse(
          success: false,
          message: _extractMessage(jsonResponse),
          data: null,
        );
      } else if (response.statusCode == 404) {
        // Pista no encontrada
        print('❌ Pista no encontrada');
        return ApiResponse(
          success: false,
          message: _extractMessage(jsonResponse, 'Pista no encontrada'),
          data: null,
        );
      } else {
        // Otros errores HTTP
        print('❌ Error HTTP ${response.statusCode}: ${_extractMessage(jsonResponse)}');
        return ApiResponse(
          success: false,
          message: _extractMessage(jsonResponse, 'Error del servidor'),
          data: null,
        );
      }
    } catch (e) {
      print('❌ Excepción en ClueApiService.discoverClue: $e');
      return ApiResponse(
        success: false,
        message: 'Error de conexión: ${e.toString()}',
        data: null,
      );
    }
  }*/

  /// ✅ NUEVO: Obtener estado actual de una pista colaborativa
  static Future<ApiResponse<CollaborativeStatusInfo>> getCollaborativeStatus(
      String gameId,
      String clueId,
      String token,
      ) async {
    try {
      print('🔄 Obteniendo estado colaborativo para clue: $clueId en juego: $gameId');

      final url = Uri.parse('$baseUrl$cluesEndpoint/$gameId/clues/$clueId/collaborative-status');

      print('📡 Enviando GET a: $url');

      final response = await http.get(url, headers: _getAuthHeaders(token));

      print('📡 Respuesta estado colaborativo:');
      print('  - Status Code: ${response.statusCode}');
      print('  - Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        if (responseData['success'] == true && responseData.containsKey('data')) {
          final collaborativeStatus = CollaborativeStatusInfo.fromJson(
              responseData['data'] as Map<String, dynamic>
          );

          print('✅ Estado colaborativo obtenido exitosamente');
          print('  - Participantes: ${collaborativeStatus.currentParticipants}/${collaborativeStatus.requiredParticipants}');

          return ApiResponse<CollaborativeStatusInfo>.success(
            data: collaborativeStatus,
            message: responseData['message'] ?? 'Estado colaborativo obtenido exitosamente',
            statusCode: response.statusCode,
          );
        }
      }

      print('❌ No se pudo obtener estado colaborativo');
      return ApiResponse<CollaborativeStatusInfo>.error(
        message: 'No se pudo obtener el estado colaborativo',
        statusCode: response.statusCode,
      );
    } catch (e) {
      print('💥 Error obteniendo estado colaborativo: $e');
      return ApiResponse<CollaborativeStatusInfo>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 500,
      );
    }
  }


  static Future<ApiResponse<Map<String, dynamic>>> getClueByIdStatic(String clueId, String token) async {
    try {
      print('🔍 Obteniendo pista por ID (static): $clueId');

      final response = await http.get(
        Uri.parse('$baseUrl/clues/$clueId'),
        headers: _getAuthHeaders(token),
      );

      print('📋 Respuesta getClueByIdStatic:');
      print('  - statusCode: ${response.statusCode}');

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        print('✅ Pista obtenida exitosamente');
        return ApiResponse<Map<String, dynamic>>.success(
          data: responseData['data'] as Map<String, dynamic>,
          message: responseData['message'] ?? 'Pista obtenida exitosamente',
          statusCode: response.statusCode,
        );
      } else {
        print('❌ Error obteniendo pista: ${responseData['message']}');
        return ApiResponse<Map<String, dynamic>>.error(
          message: responseData['message'] ?? 'Error al obtener la pista',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      print('💥 Error en getClueByIdStatic: $e');
      return ApiResponse<Map<String, dynamic>>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 500,
      );
    }
  }


  static String _extractMessage(Map<String, dynamic> response, [String defaultMessage = 'Sin mensaje']) {
    if (response.containsKey('message') && response['message'] is String) {
      return response['message'];
    } else if (response.containsKey('error') && response['error'] is String) {
      return response['error'];
    } else if (response.containsKey('msg') && response['msg'] is String) {
      return response['msg'];
    } else {
      return defaultMessage;
    }
  }

  /// Obtener todas las pistas con filtros
  static Future<ApiResponse<List<Clue>>> getClues({
    ClueFilters? filters,
    required String token,
  }) async {
    try {
      var uri = Uri.parse('$baseUrl$cluesEndpoint');

      if (filters != null) {
        final queryParams = filters.toQueryParameters();
        if (queryParams.isNotEmpty) {
          uri = uri.replace(queryParameters: queryParams);
        }
      }

      final response = await http.get(uri, headers: _getAuthHeaders(token));
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final List<dynamic> cluesJson = responseData['data'] ?? [];
        final List<Clue> clues = cluesJson.map((json) => Clue.fromJson(json)).toList();

        return ApiResponse<List<Clue>>.success(
          data: clues,
          message: responseData['message'] ?? 'Pistas obtenidas exitosamente',
        );
      } else {
        return ApiResponse<List<Clue>>.error(
          message: responseData['message'] ?? 'Error al obtener pistas',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<List<Clue>>.error(
        message: 'Error de conexión 2: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// Obtener pistas de un juego específico
  ///
  /// Obtener pistas de un juego específico
  static Future<ApiResponse<List<Clue>>> getGameClues(
      String gameId, {
        required String token,
      }) async {
    try {
      final uri = Uri.parse('$baseUrl/api/games/$gameId/clues');

      print('🎯 DEBUG ClueApiService.getGameClues:');
      print('  URL: $uri');
      print('  Game ID: $gameId');
      print('  Token presente: Sí');

      final response = await http.get(uri, headers: _getAuthHeaders(token));

      print('📥 getGameClues response:');
      print('  Status Code: ${response.statusCode}');
      print('  Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        print('  Response structure: ${responseData.keys.toList()}');

        dynamic rawData = responseData['data'];
        print('  📋 Raw data type: ${rawData.runtimeType}');
        print('  📋 Raw data value: $rawData');

        List<dynamic> cluesJson = [];

        if (rawData == null) {
          print('  ⚠️ No data in response, assuming empty list');
          cluesJson = [];
        } else if (rawData is List) {
          print('  ✅ Data is already a List with ${rawData.length} items');
          cluesJson = rawData;
        } else if (rawData is Map<String, dynamic>) {
          print('  🔄 Data is a Map, checking for clues array inside...');
          print('  📋 Map keys: ${rawData.keys.toList()}');

          if (rawData.containsKey('clues') && rawData['clues'] is List) {
            print('  ✅ Found clues array inside map with ${(rawData['clues'] as List).length} items');
            cluesJson = rawData['clues'] as List;
          } else if (rawData.containsKey('data') && rawData['data'] is List) {
            print('  ✅ Found data array inside map with ${(rawData['data'] as List).length} items');
            cluesJson = rawData['data'] as List;
          } else {
            if (rawData.containsKey('title') || rawData.containsKey('_id')) {
              print('  🔄 Map looks like a single clue, wrapping in array');
              cluesJson = [rawData];
            } else {
              print('  ❌ Map structure not recognized, trying to convert all values to list');
              final values = rawData.values.where((v) => v is Map<String, dynamic>).toList();
              if (values.isNotEmpty) {
                print('  🔄 Found ${values.length} potential clue objects in map values');
                cluesJson = values;
              } else {
                print('  ❌ No recognizable clue data found in map');
                cluesJson = [];
              }
            }
          }
        } else {
          print('  ❌ Unexpected data type: ${rawData.runtimeType}');
          cluesJson = [];
        }

        print('  📊 Final cluesJson list has ${cluesJson.length} items');

        if (cluesJson.isNotEmpty) {
          print('  📝 Sample clue data:');
          for (int i = 0; i < cluesJson.length && i < 3; i++) {
            final clueData = cluesJson[i];
            if (clueData is Map<String, dynamic>) {
              print('    Clue $i:');
              print('      Keys: ${clueData.keys.toList()}');
              print('      Title: ${clueData['title']}');
              print('      Order: ${clueData['order']}');
              print('      Game ID: ${clueData['gameId']}');
              print('      Type: ${clueData['type']}');
              print('      Has location: ${clueData.containsKey('latitude') && clueData.containsKey('longitude')}');
              if (clueData.containsKey('latitude')) {
                print('      Location: ${clueData['latitude']}, ${clueData['longitude']}');
              }
            } else {
              print('    Clue $i: Invalid format (${clueData.runtimeType}): $clueData');
            }
          }
        }

        final List<Clue> clues = [];

        for (int i = 0; i < cluesJson.length; i++) {
          final clueJson = cluesJson[i];
          try {
            if (clueJson is Map<String, dynamic>) {
              print('  🔄 Processing clue $i: ${clueJson['title']}');
              final clue = Clue.fromJson(clueJson);
              print('    ✅ Successfully parsed: ${clue.title} (Order: ${clue.order})');
              clues.add(clue);
            } else {
              print('    ❌ Clue $i is not a Map: ${clueJson.runtimeType}');
            }
          } catch (e) {
            print('    ❌ Error parsing clue $i: $e');
            print('    📋 Problematic JSON: $clueJson');
          }
        }

        clues.sort((a, b) => a.order.compareTo(b.order));
        print('  📊 Final result: ${clues.length} clues successfully parsed and sorted');

        for (int i = 0; i < clues.length; i++) {
          final clue = clues[i];
          print('    Final clue $i: ${clue.title} (Order: ${clue.order}, Status: ${clue.status})');
        }

        return ApiResponse<List<Clue>>.success(
          data: clues,
          message: responseData['message'] ?? 'Pistas del juego obtenidas exitosamente',
        );
      } else {
        print('  ❌ Error response:');
        print('    Status: ${response.statusCode}');

        try {
          final Map<String, dynamic> responseData = jsonDecode(response.body);
          print('    Message: ${responseData['message']}');
          return ApiResponse<List<Clue>>.error(
            message: responseData['message'] ?? 'Error al obtener pistas del juego',
            statusCode: response.statusCode,
          );
        } catch (e) {
          print('    Failed to parse error response: $e');
          return ApiResponse<List<Clue>>.error(
            message: 'Error del servidor (${response.statusCode})',
            statusCode: response.statusCode,
          );
        }
      }
    } catch (e) {
      print('❌ Exception in getGameClues: $e');
      return ApiResponse<List<Clue>>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /*
  static Future<ApiResponse<List<Clue>>> getGameClues(
      String gameId, {
        String? token,
      }) async {
    try {
      final uri = Uri.parse('$baseUrl/api/games/$gameId/clues');

      final response = await http.get(uri, headers: _headersWithAuth(token));
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final List<dynamic> cluesJson = responseData['data'] ?? [];
        final List<Clue> clues = cluesJson.map((json) => Clue.fromJson(json)).toList();

        return ApiResponse<List<Clue>>.success(
          data: clues,
          message: responseData['message'] ?? 'Pistas del juego obtenidas exitosamente',
        );
      } else {
        return ApiResponse<List<Clue>>.error(
          message: responseData['message'] ?? 'Error al obtener pistas del juego',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<List<Clue>>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// Obtener una pista específica
  static Future<ApiResponse<Clue>> getClue(String clueId, {String? token}) async {
    try {
      final url = Uri.parse('$baseUrl$cluesEndpoint/$clueId');

      final response = await http.get(url, headers: _headersWithAuth(token));
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse<Clue>.success(
          data: Clue.fromJson(responseData['data']),
          message: responseData['message'] ?? 'Pista obtenida exitosamente',
        );
      } else {
        return ApiResponse<Clue>.error(
          message: responseData['message'] ?? 'Error al obtener la pista',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<Clue>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// Actualizar una pista
  static Future<ApiResponse<Clue>> updateClue(
      String clueId,
      UpdateClueRequest request, {
        String? token,
      }) async {
    try {
      final url = Uri.parse('$baseUrl$cluesEndpoint/$clueId');

      final response = await http.patch(
        url,
        headers: _headersWithAuth(token),
        body: jsonEncode(request.toJson()),
      );

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse<Clue>.success(
          data: Clue.fromJson(responseData['data']),
          message: responseData['message'] ?? 'Pista actualizada exitosamente',
        );
      } else {
        return ApiResponse<Clue>.error(
          message: responseData['message'] ?? 'Error al actualizar la pista',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<Clue>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }
*/
  /// Eliminar una pista específica de un juego
  static Future<ApiResponse<void>> deleteGameClue(
      String gameId,
      String clueId, {
        String? adminId,
        required String token,
      }) async {
    try {
      var uri = Uri.parse('$baseUrl/api/games/$gameId/clues/$clueId');

      if (adminId != null) {
        uri = uri.replace(queryParameters: {'adminId': adminId});
      }

      debugPrint('Delete Game Clue Request:');
      debugPrint('  URL: $uri');
      debugPrint('  Game ID: $gameId');
      debugPrint('  Clue ID: $clueId');
      debugPrint('  Admin ID: ${adminId ?? 'Not provided'}');
      debugPrint('  Token presente: Sí');

      final response = await http.delete(uri, headers: _getAuthHeaders(token));

      debugPrint('Delete Game Clue Response:');
      debugPrint('  Status Code: ${response.statusCode}');
      debugPrint('  Response Body: ${response.body}');

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse<void>.success(
          data: null,
          message: responseData['message'] ?? 'Pista eliminada del juego exitosamente',
        );
      } else {
        return ApiResponse<void>.error(
          message: responseData['message'] ?? 'Error al eliminar la pista del juego',
          statusCode: response.statusCode,
          errors: responseData['error']?.toString(),
        );
      }
    } catch (e) {
      debugPrint('Error in deleteGameClue: $e');
      return ApiResponse<void>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }


  /// Eliminar una pista
  static Future<ApiResponse<void>> deleteClue(
      String clueId, {
        String? adminId,
        required String token,
      }) async {
    try {
      var uri = Uri.parse('$baseUrl$cluesEndpoint/$clueId');

      if (adminId != null) {
        uri = uri.replace(queryParameters: {'adminId': adminId});
      }

      final response = await http.delete(uri, headers: _getAuthHeaders(token));
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse<void>.success(
          data: null,
          message: responseData['message'] ?? 'Pista eliminada exitosamente',
        );
      } else {
        return ApiResponse<void>.error(
          message: responseData['message'] ?? 'Error al eliminar la pista',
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

  /// Completar una pista
  static Future<ApiResponse<ClueCompletionResult>> completeClue(
      String clueId,
      CompleteClueRequest request, {
        String? token,
      }) async {
    try {
      final url = Uri.parse('$baseUrl$cluesEndpoint/$clueId/complete');

      final response = await http.post(
        url,
        headers: _headersWithAuth(token),
        body: jsonEncode(request.toJson()),
      );

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse<ClueCompletionResult>.success(
          data: ClueCompletionResult.fromJson(responseData['data']),
          message: responseData['message'] ?? 'Pista completada exitosamente',
        );
      } else {
        return ApiResponse<ClueCompletionResult>.error(
          message: responseData['message'] ?? 'Error al completar la pista',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<ClueCompletionResult>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// Verificar respuesta de una pista
  static Future<ApiResponse<bool>> verifyClueAnswer(
      String clueId,
      String answer, {
        String? playerId,
        String? token,
      }) async {
    try {
      final url = Uri.parse('$baseUrl$cluesEndpoint/$clueId/verify');

      final requestBody = {
        'answer': answer,
        if (playerId != null) 'playerId': playerId,
      };

      final response = await http.post(
        url,
        headers: _headersWithAuth(token),
        body: jsonEncode(requestBody),
      );

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse<bool>.success(
          data: responseData['data']['isCorrect'] ?? false,
          message: responseData['message'] ?? 'Respuesta verificada',
        );
      } else {
        return ApiResponse<bool>.error(
          message: responseData['message'] ?? 'Error al verificar respuesta',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<bool>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// Obtener progreso del jugador en las pistas
  static Future<ApiResponse<ClueProgress>> getPlayerProgress(
      String gameId,
      String playerId, {
        String? token,
      }) async {
    try {
      final url = Uri.parse('$baseUrl/api/games/$gameId/players/$playerId/progress');

      final response = await http.get(url, headers: _headersWithAuth(token));
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse<ClueProgress>.success(
          data: ClueProgress.fromJson(responseData['data']),
          message: responseData['message'] ?? 'Progreso obtenido exitosamente',
        );
      } else {
        return ApiResponse<ClueProgress>.error(
          message: responseData['message'] ?? 'Error al obtener progreso',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<ClueProgress>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// Obtener estadísticas de una pista
  /*static Future<ApiResponse<ClueStats>> getClueStats(
      String clueId, {
        String? token,
      }) async {
    try {
      final url = Uri.parse('$baseUrl$cluesEndpoint/$clueId/stats');

      final response = await http.get(url, headers: _headersWithAuth(token));
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse<ClueStats>.success(
          data: ClueStats.fromJson(responseData['data']),
          message: responseData['message'] ?? 'Estadísticas obtenidas exitosamente',
        );
      } else {
        return ApiResponse<ClueStats>.error(
          message: responseData['message'] ?? 'Error al obtener estadísticas',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<ClueStats>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }
*/
  /// Obtener pistas cercanas a una ubicación
  static Future<ApiResponse<List<Clue>>> getNearbyClues(
      double latitude,
      double longitude, {
        double radiusKm = 1.0,
        String? gameId,
        String? token,
      }) async {
    try {
      final queryParams = {
        'nearLatitude': latitude.toString(),
        'nearLongitude': longitude.toString(),
        'radiusKm': radiusKm.toString(),
        if (gameId != null) 'gameId': gameId,
      };

      final uri = Uri.parse('$baseUrl$cluesEndpoint/nearby')
          .replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: _headersWithAuth(token));
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final List<dynamic> cluesJson = responseData['data'] ?? [];
        final List<Clue> clues = cluesJson.map((json) => Clue.fromJson(json)).toList();

        return ApiResponse<List<Clue>>.success(
          data: clues,
          message: responseData['message'] ?? 'Pistas cercanas obtenidas exitosamente',
        );
      } else {
        return ApiResponse<List<Clue>>.error(
          message: responseData['message'] ?? 'Error al obtener pistas cercanas',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<List<Clue>>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// Generar código QR para una pista
  static Future<ApiResponse<String>> generateClueQR(
      String clueId, {
        String? token,
      }) async {
    try {
      final url = Uri.parse('$baseUrl$cluesEndpoint/$clueId/qr');

      final response = await http.post(url, headers: _headersWithAuth(token));
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse<String>.success(
          data: responseData['data']['qrCode'] ?? '',
          message: responseData['message'] ?? 'Código QR generado exitosamente',
        );
      } else {
        return ApiResponse<String>.error(
          message: responseData['message'] ?? 'Error al generar código QR',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<String>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }


  /// Obtener URL de imagen de una pista
  static Future<ApiResponse<String>> getClueImageUrl(
      String clueId, {
        String? token,
      }) async {
    try {
      final url = Uri.parse('$baseUrl$cluesEndpoint/$clueId/image');

      final response = await http.get(url, headers: _headersWithAuth(token));
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse<String>.success(
          data: responseData['data']['imageUrl'] ?? '',
          message: responseData['message'] ?? 'URL de imagen obtenida exitosamente',
        );
      } else {
        return ApiResponse<String>.error(
          message: responseData['message'] ?? 'Error al obtener URL de imagen',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<String>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }


  static Future<ApiResponse<Clue>> discoverClue(DiscoverClueRequest request, {String? token}) async {
    try {
      final url = Uri.parse('$baseUrl$cluesEndpoint/discover');

      final response = await http.post(
        url,
        headers: _headersWithAuth(token),
        body: jsonEncode(request.toJson()),
      );

      debugPrint('Discover Clue Response Status: ${response.statusCode}');
      debugPrint('Discover Clue Response Body: ${response.body}');

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse<Clue>.success(
          data: Clue.fromJson(responseData['data']),
          message: responseData['message'] ?? 'Pista descubierta exitosamente',
        );
      } else {
        return ApiResponse<Clue>.error(
          message: responseData['message'] ?? 'Error al descubrir la pista',
          statusCode: response.statusCode,
          errors: responseData['error']?.toString(),
        );
      }
    } catch (e) {
      debugPrint('Error in discoverClue: $e');
      return ApiResponse<Clue>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  static Future<ApiResponse<Clue>> validateQR(String qrCode, {String? token}) async {
    try {
      final url = Uri.parse('$baseUrl$cluesEndpoint/validate-qr');

      final requestBody = {
        'qrCode': qrCode,
      };

      final response = await http.post(
        url,
        headers: _headersWithAuth(token),
        body: jsonEncode(requestBody),
      );

      debugPrint('Validate QR Response Status: ${response.statusCode}');
      debugPrint('Validate QR Response Body: ${response.body}');

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse<Clue>.success(
          data: Clue.fromJson(responseData['data']),
          message: responseData['message'] ?? 'QR validado exitosamente',
        );
      } else {
        return ApiResponse<Clue>.error(
          message: responseData['message'] ?? 'Código QR inválido',
          statusCode: response.statusCode,
          errors: responseData['error']?.toString(),
        );
      }
    } catch (e) {
      debugPrint('Error in validateQR: $e');
      return ApiResponse<Clue>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  static Future<ApiResponse<Clue>> markClueDiscovered(
      String clueId,
      String playerId, {
        String? token,
      }) async {
    try {
      final url = Uri.parse('$baseUrl$cluesEndpoint/$clueId/discovered');

      final requestBody = {
        'playerId': playerId,
        'discoveredAt': DateTime.now().toIso8601String(),
      };

      final response = await http.patch(
        url,
        headers: _headersWithAuth(token),
        body: jsonEncode(requestBody),
      );

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse<Clue>.success(
          data: Clue.fromJson(responseData['data']),
          message: responseData['message'] ?? 'Pista marcada como descubierta',
        );
      } else {
        return ApiResponse<Clue>.error(
          message: responseData['message'] ?? 'Error al marcar pista como descubierta',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<Clue>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }
  /// Subir imagen para una pista
  static Future<ApiResponse<String>> uploadClueImage(
      String clueId,
      String imagePath, {
        String? token,
      }) async {
    try {
      final url = Uri.parse('$baseUrl$cluesEndpoint/$clueId/image');

      var request = http.MultipartRequest('POST', url);
      request.headers.addAll(_headersWithAuth(token));

      request.files.add(
        await http.MultipartFile.fromPath('image', imagePath),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse<String>.success(
          data: responseData['data']['imageUrl'] ?? '',
          message: responseData['message'] ?? 'Imagen subida exitosamente',
        );
      } else {
        return ApiResponse<String>.error(
          message: responseData['message'] ?? 'Error al subir imagen',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<String>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// Activar/Desactivar una pista
  static Future<ApiResponse<Clue>> toggleClueStatus(
      String clueId,
      ClueStatus newStatus, {
        String? token,
      }) async {
    try {
      final url = Uri.parse('$baseUrl$cluesEndpoint/$clueId/status');

      final requestBody = {
        'status': newStatus.toString().split('.').last,
      };

      final response = await http.patch(
        url,
        headers: _headersWithAuth(token),
        body: jsonEncode(requestBody),
      );

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ApiResponse<Clue>.success(
          data: Clue.fromJson(responseData['data']),
          message: responseData['message'] ?? 'Estado de pista actualizado exitosamente',
        );
      } else {
        return ApiResponse<Clue>.error(
          message: responseData['message'] ?? 'Error al actualizar estado de pista',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<Clue>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// Reordenar pistas de un juego
  static Future<ApiResponse<List<Clue>>> reorderGameClues(
      String gameId,
      List<String> clueIds, {
        String? token,
      }) async {
    try {
      final url = Uri.parse('$baseUrl/api/games/$gameId/clues/reorder');

      final requestBody = {
        'clueIds': clueIds,
      };

      final response = await http.patch(
        url,
        headers: _headersWithAuth(token),
        body: jsonEncode(requestBody),
      );

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final List<dynamic> cluesJson = responseData['data'] ?? [];
        final List<Clue> clues = cluesJson.map((json) => Clue.fromJson(json)).toList();

        return ApiResponse<List<Clue>>.success(
          data: clues,
          message: responseData['message'] ?? 'Pistas reordenadas exitosamente',
        );
      } else {
        return ApiResponse<List<Clue>>.error(
          message: responseData['message'] ?? 'Error al reordenar pistas',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<List<Clue>>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// Duplicar una pista
  static Future<ApiResponse<Clue>> duplicateClue(
      String clueId, {
        String? newGameId,
        String? token,
      }) async {
    try {
      final url = Uri.parse('$baseUrl$cluesEndpoint/$clueId/duplicate');

      final requestBody = <String, dynamic>{};
      if (newGameId != null) {
        requestBody['gameId'] = newGameId;
      }

      final response = await http.post(
        url,
        headers: _headersWithAuth(token),
        body: jsonEncode(requestBody),
      );

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return ApiResponse<Clue>.success(
          data: Clue.fromJson(responseData['data']),
          message: responseData['message'] ?? 'Pista duplicada exitosamente',
        );
      } else {
        return ApiResponse<Clue>.error(
          message: responseData['message'] ?? 'Error al duplicar pista',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<Clue>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// Buscar pistas por texto
  static Future<ApiResponse<List<Clue>>> searchClues(
      String query, {
        String? gameId,
        int limit = 20,
        String? token,
      }) async {
    try {
      final queryParams = {
        'q': query,
        'limit': limit.toString(),
        if (gameId != null) 'gameId': gameId,
      };

      final uri = Uri.parse('$baseUrl$cluesEndpoint/search')
          .replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: _headersWithAuth(token));
      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final List<dynamic> cluesJson = responseData['data'] ?? [];
        final List<Clue> clues = cluesJson.map((json) => Clue.fromJson(json)).toList();

        return ApiResponse<List<Clue>>.success(
          data: clues,
          message: responseData['message'] ?? 'Búsqueda completada exitosamente',
        );
      } else {
        return ApiResponse<List<Clue>>.error(
          message: responseData['message'] ?? 'Error en la búsqueda',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResponse<List<Clue>>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// ✅ NUEVO: Actualizar una pista específica - Requiere token
  static Future<ApiResponse<UpdateClueResponse>> updateClue(
      String gameId,
      String clueId,
      UpdateClueRequest request,
      String token,
      ) async {
    try {
      print('🔄 ClueApiService.updateClue iniciado');
      print('  - Game ID: $gameId');
      print('  - Clue ID: $clueId');
      print('  - Token presente: Sí');


      final url = Uri.parse('$baseUrl/api/games/$gameId/clues/$clueId');

      // Construir el body solo con campos no nulos
      final Map<String, dynamic> body = {};

      if (request.title != null) body['title'] = request.title;
      if (request.description != null) body['description'] = request.description;
      if (request.imageUrl != null) body['imageUrl'] = request.imageUrl;

      // Manejar ubicación si se proporciona
      if (request.latitude != null && request.longitude != null) {
        body['location'] = {
          'latitude': request.latitude,
          'longitude': request.longitude,
        };
      }

      print('📡 Enviando PUT a: $url');
      print('📦 Body: $body');

      final response = await http.put(
        url,
        headers: _getAuthHeaders(token),
        body: jsonEncode(body),
      );

      print('📡 Respuesta HTTP:');
      print('  - Status Code: ${response.statusCode}');
      print('  - Body: ${response.body}');

      if (response.body.isEmpty) {
        print('❌ Respuesta vacía del servidor');
        return ApiResponse<UpdateClueResponse>.error(
          message: 'Respuesta vacía del servidor',
          statusCode: response.statusCode,
        );
      }

      Map<String, dynamic> jsonResponse;
      try {
        jsonResponse = jsonDecode(response.body);
      } catch (e) {
        print('❌ Error parseando JSON: $e');
        print('❌ Raw response: ${response.body}');
        return ApiResponse<UpdateClueResponse>.error(
          message: 'Error en el formato de respuesta del servidor',
          statusCode: response.statusCode,
        );
      }

      if (response.statusCode == 200) {
        print('✅ Pista actualizada exitosamente');

        if (jsonResponse['success'] == true && jsonResponse.containsKey('data')) {
          final data = jsonResponse['data'] as Map<String, dynamic>;

          // Extraer la pista actualizada
          final clueData = data['clue'] as Map<String, dynamic>;
          final gameId = data['gameId'] as String;
          final updatedFields = (data['updatedFields'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ?? [];

          print('🔄 Campos actualizados: $updatedFields');

          // Parsear la pista actualizada
          final updatedClue = Clue.fromJson(clueData);

          final updateResponse = UpdateClueResponse(
            clue: updatedClue,
            gameId: gameId,
            updatedFields: updatedFields,
          );

          return ApiResponse<UpdateClueResponse>.success(
            data: updateResponse,
            message: _extractMessage(jsonResponse, 'Pista actualizada exitosamente'),
            statusCode: response.statusCode,
          );
        } else {
          print('⚠️ Respuesta 200 pero estructura inesperada');
          return ApiResponse<UpdateClueResponse>.error(
            message: _extractMessage(jsonResponse, 'Estructura de respuesta inesperada'),
            statusCode: response.statusCode,
          );
        }
      } else if (response.statusCode == 400) {
        print('⚠️ Error de validación: ${_extractMessage(jsonResponse)}');
        return ApiResponse<UpdateClueResponse>.error(
          message: _extractMessage(jsonResponse, 'Error de validación'),
          statusCode: response.statusCode,
          errors: jsonResponse['errors']?.toString(),
        );
      } else if (response.statusCode == 403) {
        print('❌ Sin permisos para actualizar la pista');
        return ApiResponse<UpdateClueResponse>.error(
          message: _extractMessage(jsonResponse, 'Sin permisos para actualizar la pista. Solo se puede editar cuando el juego está en estado "waiting".'),
          statusCode: response.statusCode,
        );
      } else if (response.statusCode == 404) {
        print('❌ Pista o juego no encontrado');
        return ApiResponse<UpdateClueResponse>.error(
          message: _extractMessage(jsonResponse, 'Pista o juego no encontrado'),
          statusCode: response.statusCode,
        );
      } else {
        print('❌ Error HTTP ${response.statusCode}: ${_extractMessage(jsonResponse)}');
        return ApiResponse<UpdateClueResponse>.error(
          message: _extractMessage(jsonResponse, 'Error del servidor'),
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      print('❌ Excepción en ClueApiService.updateClue: $e');
      return ApiResponse<UpdateClueResponse>.error(
        message: 'Error de conexión: ${e.toString()}',
        statusCode: 0,
      );
    }
  }
}