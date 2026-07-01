import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/api_response.dart';
import '../models/clue_models.dart' hide ApiResponse;
import '../models/user_models.dart';

class QRScannerService {
  static const String baseUrl = 'http://192.168.42.90:3000';
  //static const String baseUrl = 'http://localhost:3000'; // Igual que en auth_api_service.dart

  static Map<String, String> _getAuthHeaders(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  /// Validates and processes a scanned QR code
  /// Returns the clue if valid and updates player progress
  static Future<ApiResponse<ClueValidationResult>> validateQRCode({
    required String qrData,
    required String playerId,
    required String gameId,
    required String token,
  }) async {
    try {
      // Parse QR data to extract clue ID
      final clueId = _parseQRData(qrData);
      if (clueId == null) {
        return ApiResponse.error(message: 'Código QR inválido');
      }

      final url = Uri.parse('$baseUrl/qr/validate');

      final body = json.encode({
        'clueId': clueId,
        'playerId': playerId,
        'gameId': gameId,
        'scannedAt': DateTime.now().toIso8601String(),
      });

      final response = await http.post(
        url,
        headers: _getAuthHeaders(token),
        body: body,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        if (responseData['success'] == true && responseData['data'] != null) {
          final result = ClueValidationResult.fromJson(responseData['data']);
          return ApiResponse.success(data: result);
        } else {
          return ApiResponse.error(
            message: responseData['message'] ?? 'Error al validar código QR',
          );
        }
      } else {
        throw Exception('Failed to validate QR code: ${response.body}');
      }
    } catch (e) {
      return ApiResponse.error(message: 'Network error: $e');
    }
  }

  /// ✅ MODIFICADO: Gets player's current progress for a specific game - Requiere token
  static Future<ApiResponse<PlayerProgress>> getPlayerProgress({
    required String playerId,
    required String gameId,
    required String token,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/qr/player-progress/$playerId/$gameId');

      final response = await http.get(url, headers: _getAuthHeaders(token));

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        if (responseData['success'] == true && responseData['data'] != null) {
          final progress = PlayerProgress.fromJson(responseData['data']);
          return ApiResponse.success(data: progress);
        } else {
          return ApiResponse.error(
            message: responseData['message'] ?? 'Error al obtener progreso',
          );
        }
      } else {
        throw Exception('Failed to get player progress: ${response.body}');
      }
    } catch (e) {
      return ApiResponse.error(message: 'Network error: $e');
    }
  }

  /// ✅ MODIFICADO: Gets current user's progress for a specific game - Requiere token
  static Future<ApiResponse<PlayerProgress>> getMyProgress({
    required String gameId,
    required String token,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/qr/my-progress/$gameId');

      final response = await http.get(url, headers: _getAuthHeaders(token));

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        if (responseData['success'] == true && responseData['data'] != null) {
          final progress = PlayerProgress.fromJson(responseData['data']);
          return ApiResponse.success(data: progress);
        } else {
          return ApiResponse.error(
            message: responseData['message'] ?? 'Error al obtener progreso',
          );
        }
      } else {
        throw Exception('Failed to get user progress: ${response.body}');
      }
    } catch (e) {
      return ApiResponse.error(message: 'Network error: $e');
    }
  }

  /// ✅ MODIFICADO: Gets player ranking for a specific game - Requiere token
  static Future<ApiResponse<List<PlayerRanking>>> getPlayerRanking({
    required String gameId,
    required String token,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/qr/ranking/$gameId');

      final response = await http.get(url, headers: _getAuthHeaders(token));

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        if (responseData['success'] == true && responseData['data'] != null) {
          final List<dynamic> rankingData = responseData['data'];
          final ranking = rankingData
              .map((data) => PlayerRanking.fromJson(data))
              .toList();
          return ApiResponse.success(data: ranking);
        } else {
          return ApiResponse.error(
            message: responseData['message'] ?? 'Error al obtener ranking',
          );
        }
      } else {
        throw Exception('Failed to get player ranking: ${response.body}');
      }
    } catch (e) {
      return ApiResponse.error(message: 'Network error: $e');
    }
  }

  /// ✅ MODIFICADO: Gets game statistics - Requiere token
  static Future<ApiResponse<GameStatistics>> getGameStatistics({
    required String gameId,
    required String token,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/qr/statistics/$gameId');

      final response = await http.get(url, headers: _getAuthHeaders(token));

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        if (responseData['success'] == true && responseData['data'] != null) {
          final statistics = GameStatistics.fromJson(responseData['data']);
          return ApiResponse.success(data: statistics);
        } else {
          return ApiResponse.error(
            message: responseData['message'] ?? 'Error al obtener estadísticas',
          );
        }
      } else {
        throw Exception('Failed to get game statistics: ${response.body}');
      }
    } catch (e) {
      return ApiResponse.error(message: 'Network error: $e');
    }
  }

  /// Parses QR data to extract clue ID
  /// Supports different QR formats
  static String? _parseQRData(String qrData) {
    try {
      // If QR contains JSON
      if (qrData.startsWith('{')) {
        final Map<String, dynamic> data = json.decode(qrData);
        return data['clueId'] as String?;
      }

      // If QR contains URL with clue ID
      if (qrData.contains('clue/')) {
        final uri = Uri.parse(qrData);
        return uri.pathSegments.last;
      }

      // If QR contains just the clue ID
      if (qrData.length == 24) { // MongoDB ObjectId length
        return qrData;
      }

      return null;
    } catch (e) {
      return null;
    }
  }
}

/// Result of QR code validation
class ClueValidationResult {
  final bool isValid;
  final Clue? clue;
  final String message;
  final bool progressUpdated;
  final int? newPoints;
  final ClueStatus status;
  final int currentOrder;
  final int totalClues;
  final int completedClues;

  ClueValidationResult({
    required this.isValid,
    this.clue,
    required this.message,
    required this.progressUpdated,
    this.newPoints,
    required this.status,
    required this.currentOrder,
    required this.totalClues,
    required this.completedClues,
  });

  factory ClueValidationResult.fromJson(Map<String, dynamic> json) {
    return ClueValidationResult(
      isValid: json['isValid'] ?? false,
      clue: json['clue'] != null ? Clue.fromJson(json['clue']) : null,
      message: json['message'] ?? '',
      progressUpdated: json['progressUpdated'] ?? false,
      newPoints: json['newPoints'],
      status: ClueStatus.values.firstWhere(
            (e) => e.toString().split('.').last == json['status'],
        orElse: () => ClueStatus.hidden,
      ),
      currentOrder: json['currentOrder'] ?? 0,
      totalClues: json['totalClues'] ?? 0,
      completedClues: json['completedClues'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isValid': isValid,
      'clue': clue?.toJson(),
      'message': message,
      'progressUpdated': progressUpdated,
      'newPoints': newPoints,
      'status': status.toString().split('.').last,
      'currentOrder': currentOrder,
      'totalClues': totalClues,
      'completedClues': completedClues,
    };
  }
}

/// Extended player progress model
class PlayerProgress {
  final String id;
  final String gameId;
  final String playerId;
  final List<ClueProgress> clues;
  final int totalPoints;
  final DateTime lastActivity;
  final int currentOrder;
  final bool isCompleted;
  final DateTime? completedAt;
  final int totalTimeSpent;

  PlayerProgress({
    required this.id,
    required this.gameId,
    required this.playerId,
    required this.clues,
    required this.totalPoints,
    required this.lastActivity,
    required this.currentOrder,
    required this.isCompleted,
    this.completedAt,
    required this.totalTimeSpent,
  });

  factory PlayerProgress.fromJson(Map<String, dynamic> json) {
    return PlayerProgress(
      id: json['_id'] ?? json['id'] ?? '',
      gameId: json['gameId'] ?? '',
      playerId: json['playerId'] ?? '',
      clues: (json['clues'] as List<dynamic>?)
          ?.map((clue) => ClueProgress.fromJson(clue))
          .toList() ?? [],
      totalPoints: json['totalPoints'] ?? 0,
      lastActivity: DateTime.parse(
          json['lastActivity'] ?? DateTime.now().toIso8601String()
      ),
      currentOrder: json['currentOrder'] ?? 0,
      isCompleted: json['isCompleted'] ?? false,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : null,
      totalTimeSpent: json['totalTimeSpent'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'gameId': gameId,
      'playerId': playerId,
      'clues': clues.map((clue) => clue.toJson()).toList(),
      'totalPoints': totalPoints,
      'lastActivity': lastActivity.toIso8601String(),
      'currentOrder': currentOrder,
      'isCompleted': isCompleted,
      'completedAt': completedAt?.toIso8601String(),
      'totalTimeSpent': totalTimeSpent,
    };
  }

  /// Gets completion percentage
  double getCompletionPercentage() {
    if (clues.isEmpty) return 0.0;
    final completed = clues.where((c) => c.status == ClueStatus.discovered).length;
    return (completed / clues.length) * 100;
  }

  /// Gets completed clues count
  int getCompletedCluesCount() {
    return clues.where((c) => c.status == ClueStatus.discovered).length;
  }

  /// Gets next clue order that should be discovered
  int getNextClueOrder() {
    final completedOrders = clues
        .where((c) => c.status == ClueStatus.discovered)
        .map((c) => c.order)
        .toList()..sort();

    if (completedOrders.isEmpty) return 1;

    // Find the next order in sequence
    for (int i = 1; i <= clues.length; i++) {
      if (!completedOrders.contains(i)) {
        return i;
      }
    }

    return completedOrders.length + 1;
  }

  /// Checks if a clue can be discovered based on order
  bool canDiscoverClue(int clueOrder) {
    return clueOrder == getNextClueOrder();
  }
}

/// Individual clue progress
class ClueProgress {
  final String clueId;
  final ClueStatus status;
  final DateTime? discoveredAt;
  final int points;
  final int order;

  ClueProgress({
    required this.clueId,
    required this.status,
    this.discoveredAt,
    required this.points,
    required this.order,
  });

  factory ClueProgress.fromJson(Map<String, dynamic> json) {
    return ClueProgress(
      clueId: json['clueId'] ?? '',
      status: ClueStatus.values.firstWhere(
            (e) => e.toString().split('.').last == json['status'],
        orElse: () => ClueStatus.hidden            ,
      ),
      discoveredAt: json['discoveredAt'] != null
          ? DateTime.parse(json['discoveredAt'])
          : null,
      points: json['points'] ?? 0,
      order: json['order'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'clueId': clueId,
      'status': status.toString().split('.').last,
      'discoveredAt': discoveredAt?.toIso8601String(),
      'points': points,
      'order': order,
    };
  }
}

/// Player ranking information
class PlayerRanking {
  final int rank;
  final String playerId;
  final int totalPoints;
  final int completedClues;
  final int totalClues;
  final double completionPercentage;
  final DateTime lastActivity;
  final bool isCompleted;

  PlayerRanking({
    required this.rank,
    required this.playerId,
    required this.totalPoints,
    required this.completedClues,
    required this.totalClues,
    required this.completionPercentage,
    required this.lastActivity,
    required this.isCompleted,
  });

  factory PlayerRanking.fromJson(Map<String, dynamic> json) {
    return PlayerRanking(
      rank: json['rank'] ?? 0,
      playerId: json['playerId'] ?? '',
      totalPoints: json['totalPoints'] ?? 0,
      completedClues: json['completedClues'] ?? 0,
      totalClues: json['totalClues'] ?? 0,
      completionPercentage: (json['completionPercentage'] ?? 0.0).toDouble(),
      lastActivity: DateTime.parse(
          json['lastActivity'] ?? DateTime.now().toIso8601String()
      ),
      isCompleted: json['isCompleted'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rank': rank,
      'playerId': playerId,
      'totalPoints': totalPoints,
      'completedClues': completedClues,
      'totalClues': totalClues,
      'completionPercentage': completionPercentage,
      'lastActivity': lastActivity.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }
}

/// Game statistics
class GameStatistics {
  final String gameId;
  final String gameName;
  final int totalPlayers;
  final int completedPlayers;
  final double completionRate;
  final int averagePoints;

  GameStatistics({
    required this.gameId,
    required this.gameName,
    required this.totalPlayers,
    required this.completedPlayers,
    required this.completionRate,
    required this.averagePoints,
  });

  factory GameStatistics.fromJson(Map<String, dynamic> json) {
    return GameStatistics(
      gameId: json['gameId'] ?? '',
      gameName: json['gameName'] ?? '',
      totalPlayers: json['totalPlayers'] ?? 0,
      completedPlayers: json['completedPlayers'] ?? 0,
      completionRate: (json['completionRate'] ?? 0.0).toDouble(),
      averagePoints: json['averagePoints'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gameId': gameId,
      'gameName': gameName,
      'totalPlayers': totalPlayers,
      'completedPlayers': completedPlayers,
      'completionRate': completionRate,
      'averagePoints': averagePoints,
    };
  }
}