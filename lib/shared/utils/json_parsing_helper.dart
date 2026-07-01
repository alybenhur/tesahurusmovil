// lib/shared/utils/json_parsing_helper.dart

import 'dart:convert';

import '../models/clue_models.dart';
import '../models/game_models.dart';

class JsonParsingHelper {
  /// Convierte una respuesta de API a lista de Clues de forma segura
  static List<Clue> parseCluesList(dynamic response) {
    try {
      if (response == null) {
        print('⚠️ Response is null');
        return [];
      }

      List<dynamic> cluesJson;

      // Si la respuesta es un String, intentar parsearlo como JSON
      if (response is String) {
        print('🔄 Parsing string response as JSON');
        final parsed = json.decode(response);
        if (parsed is List) {
          cluesJson = parsed;
        } else if (parsed is Map && parsed['clues'] is List) {
          cluesJson = parsed['clues'];
        } else {
          throw Exception('Formato de respuesta inesperado');
        }
      }
      // Si la respuesta ya es una lista
      else if (response is List) {
        cluesJson = response;
      }
      // Si la respuesta es un Map con una propiedad 'clues'
      else if (response is Map && response['clues'] is List) {
        cluesJson = response['clues'];
      }
      // Si la respuesta es un Map con una propiedad 'data'
      else if (response is Map && response['data'] is List) {
        cluesJson = response['data'];
      }
      else {
        throw Exception('Formato de respuesta no soportado: ${response.runtimeType}');
      }

      print('📝 Parsing ${cluesJson.length} clues from response');

      return cluesJson.map((clueJson) {
        try {
          // Si el elemento es un String, parsearlo como JSON
          if (clueJson is String) {
            clueJson = json.decode(clueJson);
          }

          // Verificar que sea un Map
          if (clueJson is! Map<String, dynamic>) {
            throw Exception('Clue JSON debe ser un Map');
          }

          return Clue.fromJson(clueJson);
        } catch (e) {
          print('❌ Error parsing individual clue: $e');
          print('📄 Clue JSON: $clueJson');
          rethrow;
        }
      }).toList();
    } catch (e) {
      print('❌ Error in parseCluesList: $e');
      print('📄 Full response: $response');
      rethrow;
    }
  }

  /// Convierte una respuesta de API a un Game de forma segura
  static Game parseGame(dynamic response) {
    try {
      if (response == null) {
        throw Exception('Game response is null');
      }

      Map<String, dynamic> gameJson;

      // Si la respuesta es un String, intentar parsearlo como JSON
      if (response is String) {
        print('🔄 Parsing game string response as JSON');
        gameJson = json.decode(response);
      }
      // Si la respuesta ya es un Map
      else if (response is Map<String, dynamic>) {
        gameJson = response;
      }
      // Si la respuesta es un Map genérico
      else if (response is Map) {
        gameJson = Map<String, dynamic>.from(response);
      }
      else {
        throw Exception('Formato de respuesta de juego no soportado: ${response.runtimeType}');
      }

      print('🎮 Parsing game: ${gameJson['name'] ?? 'Unknown'}');

      return Game.fromJson(gameJson);
    } catch (e) {
      print('❌ Error in parseGame: $e');
      print('📄 Game response: $response');
      rethrow;
    }
  }

  /// Método genérico para parsing seguro
  static T safeParse<T>(
      dynamic response,
      T Function(Map<String, dynamic>) fromJson,
      {String? debugName}
      ) {
    try {
      if (response == null) {
        throw Exception('${debugName ?? T.toString()} response is null');
      }

      Map<String, dynamic> json;

      if (response is String) {
        json = jsonDecode(response);
      } else if (response is Map<String, dynamic>) {
        json = response;
      } else if (response is Map) {
        json = Map<String, dynamic>.from(response);
      } else {
        throw Exception('Unsupported response type: ${response.runtimeType}');
      }

      return fromJson(json);
    } catch (e) {
      print('❌ Error parsing ${debugName ?? T.toString()}: $e');
      rethrow;
    }
  }

  /// Método para parsing de listas genéricas
  static List<T> safeParseList<T>(
      dynamic response,
      T Function(Map<String, dynamic>) fromJson,
      {String? debugName, String? listKey}
      ) {
    try {
      if (response == null) {
        return [];
      }

      List<dynamic> itemsJson;

      if (response is String) {
        final parsed = jsonDecode(response);
        if (parsed is List) {
          itemsJson = parsed;
        } else if (parsed is Map && listKey != null && parsed[listKey] is List) {
          itemsJson = parsed[listKey];
        } else {
          throw Exception('Invalid string response format');
        }
      } else if (response is List) {
        itemsJson = response;
      } else if (response is Map && listKey != null && response[listKey] is List) {
        itemsJson = response[listKey];
      } else {
        throw Exception('Unsupported response type: ${response.runtimeType}');
      }

      return itemsJson.map((itemJson) {
        if (itemJson is String) {
          itemJson = jsonDecode(itemJson);
        }
        if (itemJson is! Map<String, dynamic>) {
          throw Exception('Item must be a Map');
        }
        return fromJson(itemJson);
      }).toList();
    } catch (e) {
      print('❌ Error parsing ${debugName ?? T.toString()} list: $e');
      rethrow;
    }
  }
}