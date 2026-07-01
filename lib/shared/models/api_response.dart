// lib/shared/models/api_response.dart
import 'package:json_annotation/json_annotation.dart';
import 'clue_models.dart';

part 'api_response.g.dart';

/// Modelo genérico para respuestas de la API
@JsonSerializable(genericArgumentFactories: true)
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;
  final int? statusCode;
  final String? errors;
  final dynamic rawResponse;
  final Clue? firstClue;
  final bool isCollaborative;
  final CollaborativeStatusInfo? collaborativeStatus;
  final Map<String, dynamic>? gameProgress;

  ApiResponse({
    required this.success,
    this.data,
    this.message,
    this.statusCode,
    this.errors,
    this.rawResponse,
    this.firstClue,
    this.isCollaborative = false,
    this.collaborativeStatus,
    this.gameProgress,
  });

  factory ApiResponse.success({
    required T data,
    String? message,
    int? statusCode, // Añadido
    dynamic rawResponse,
    Clue? firstClue,
    bool isCollaborative = false,
    CollaborativeStatusInfo? collaborativeStatus,
    Map<String, dynamic>? gameProgress,
  }) => ApiResponse<T>(
    success: true,
    data: data,
    message: message,
    statusCode: statusCode,
    rawResponse: rawResponse,
    firstClue: firstClue,
    isCollaborative: isCollaborative,
    collaborativeStatus: collaborativeStatus,
    gameProgress: gameProgress,
  );

  factory ApiResponse.error({
    required String message,
    int? statusCode, // Añadido
    String? errors,
    dynamic rawResponse,
    bool isCollaborative = false,
    CollaborativeStatusInfo? collaborativeStatus,
    Map<String, dynamic>? gameProgress,
  }) => ApiResponse<T>(
    success: false,
    message: message,
    statusCode: statusCode,
    errors: errors,
    rawResponse: rawResponse,
    isCollaborative: isCollaborative,
    collaborativeStatus: collaborativeStatus,
    gameProgress: gameProgress,
  );

  factory ApiResponse.fromJson(
      Map<String, dynamic> json,
      T Function(Object? json) fromJsonT,
      ) {
    print('🔍 Parseando ApiResponse desde JSON');
    print('📋 Keys principales: ${json.keys}');

    // Parsear data principal
    final data = json['data'] != null ? fromJsonT(json['data']) : null;

    // ✅ PARSEAR gameProgress EXPLÍCITAMENTE para respuesta de descubrimiento de pistas
    Map<String, dynamic>? gameProgressMap;
    if (json['data'] != null && json['data']['gameProgress'] != null) {
      try {
        gameProgressMap = json['data']['gameProgress'] as Map<String, dynamic>;
        print('✅ gameProgress encontrado en data: $gameProgressMap');

        // Log específico para detectar ganador
        final isWinner = gameProgressMap['isWinner'] as bool? ?? false;
        final gameCompleted = gameProgressMap['gameCompleted'] as bool? ?? false;
        final statusMessage = gameProgressMap['statusMessage'] as String? ?? '';

        print('🎯 Estado del juego parseado:');
        print('  - isWinner: $isWinner');
        print('  - gameCompleted: $gameCompleted');
        print('  - statusMessage: $statusMessage');

      } catch (e) {
        print('❌ Error parseando gameProgress: $e');
      }
    }

    return ApiResponse<T>(
      success: json['success'] as bool? ?? false,
      data: data,
      message: json['message'] as String?,
      statusCode: json['statusCode'] as int?,
      errors: json['errors'] as String?,
      rawResponse: json,
      firstClue: null, // Se puede parsear si necesitas
      isCollaborative: false,
      collaborativeStatus: null,
      gameProgress: gameProgressMap, // ✅ Asignar el Map parseado
    );
  }



  Map<String, dynamic> toJson(Object? Function(T value) toJsonT) =>
      _$ApiResponseToJson(this, toJsonT);

  bool get isSuccess => success && statusCode != null && statusCode! >= 200 && statusCode! < 300;

  bool get isError => !success || statusCode == null || statusCode! >= 400;

  bool get isClientError => statusCode != null && statusCode! >= 400 && statusCode! < 500;

  bool get isServerError => statusCode != null && statusCode! >= 500;

  bool get isConnectionError => statusCode == null || statusCode == 0;

  bool get hasCollaborativeInfo => isCollaborative || collaborativeStatus != null;

  bool get isWaitingForPlayers =>
      hasCollaborativeInfo && collaborativeStatus!.isWaiting && collaborativeStatus!.timeRemainingSeconds > 0;

  bool get isCollaborativeCompleted => hasCollaborativeInfo && collaborativeStatus!.isCompleted;

  bool get isCollaborativeExpired => hasCollaborativeInfo && collaborativeStatus!.isExpired;

  String? get errorMessage {
    if (isConnectionError) {
      return 'Error de conexión. Verifica tu conexión a internet.';
    }
    if (isServerError) {
      return 'Error del servidor. Intenta más tarde.';
    }
    return message?.isNotEmpty == true ? message : 'Error desconocido';
  }

  String get statusDescription {
    if (statusCode == null) return 'Sin conexión';
    switch (statusCode!) {
      case 200:
        return 'OK';
      case 201:
        return 'Creado';
      case 400:
        return 'Solicitud incorrecta';
      case 401:
        return 'No autorizado';
      case 403:
        return 'Prohibido';
      case 404:
        return 'No encontrado';
      case 409:
        return 'Conflicto';
      case 422:
        return 'Datos inválidos';
      case 500:
        return 'Error interno del servidor';
      case 502:
        return 'Bad Gateway';
      case 503:
        return 'Servicio no disponible';
      default:
        return 'Error $statusCode';
    }
  }

  @override
  String toString() {
    return 'ApiResponse(success: $success, message: $message, statusCode: $statusCode, hasData: ${data != null}, isCollaborative: $isCollaborative, hasCollaborativeInfo: $hasCollaborativeInfo)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ApiResponse<T>) return false;
    final otherResponse = other as ApiResponse<T>;
    return otherResponse.success == success &&
        otherResponse.message == message &&
        otherResponse.data == data &&
        otherResponse.statusCode == statusCode &&
        otherResponse.errors == errors &&
        otherResponse.isCollaborative == isCollaborative &&
        otherResponse.collaborativeStatus == collaborativeStatus &&
        otherResponse.gameProgress == gameProgress;
  }

  @override
  int get hashCode {
    return success.hashCode ^
    message.hashCode ^
    data.hashCode ^
    statusCode.hashCode ^
    errors.hashCode ^
    isCollaborative.hashCode ^
    (collaborativeStatus?.hashCode ?? 0) ^
    (gameProgress?.hashCode ?? 0);
  }
}

enum LoadingState {
  idle,
  loading,
  success,
  error,
}

class LoadingResult<T> {
  final LoadingState state;
  final T? data;
  final String? message;
  final String? error;

  const LoadingResult._({
    required this.state,
    this.data,
    this.message,
    this.error,
  });

  factory LoadingResult.idle() => const LoadingResult._(state: LoadingState.idle);

  factory LoadingResult.loading([String? message]) =>
      LoadingResult._(state: LoadingState.loading, message: message);

  factory LoadingResult.success(T data, [String? message]) =>
      LoadingResult._(state: LoadingState.success, data: data, message: message);

  factory LoadingResult.error(String error) =>
      LoadingResult._(state: LoadingState.error, error: error);

  factory LoadingResult.fromApiResponse(ApiResponse<T> response) {
    if (response.isSuccess) {
      return LoadingResult.success(response.data as T, response.message);
    } else {
      return LoadingResult.error(response.errorMessage ?? 'Error desconocido');
    }
  }

  bool get isIdle => state == LoadingState.idle;
  bool get isLoading => state == LoadingState.loading;
  bool get isSuccess => state == LoadingState.success;
  bool get isError => state == LoadingState.error;

  @override
  String toString() {
    return 'LoadingResult(state: $state, hasData: ${data != null}, message: $message, error: $error)';
  }
}

extension ApiResponseGameProgress<T> on ApiResponse<T> {

  /// Convierte el gameProgress Map a GameProgress tipado
  GameProgress? get gameProgressTyped {
    if (gameProgress == null) return null;
    try {
      return GameProgress.fromMap(gameProgress!);
    } catch (e) {
      print('❌ Error convirtiendo gameProgress a GameProgress: $e');
      return null;
    }
  }

  /// Verifica si tiene información de progreso del juego
  bool get hasGameProgress => gameProgress != null && gameProgress!.isNotEmpty;

  /// Obtiene si el juego está completado
  bool get gameCompleted {
    return gameProgressTyped?.gameCompleted ??
        gameProgress?['gameCompleted'] as bool? ??
        false;
  }

  /// Obtiene si el jugador es ganador
  bool get isWinner {
    return gameProgressTyped?.isWinner ??
        gameProgress?['isWinner'] as bool? ??
        false;
  }

  /// Obtiene el porcentaje de progreso
  double get gameProgressPercentage {
    return gameProgressTyped?.progress ??
        (gameProgress?['progress'] as num?)?.toDouble() ??
        0.0;
  }

  /// Obtiene el mensaje de estado del juego
  String get gameStatusMessage {
    return gameProgressTyped?.statusMessage ??
        gameProgress?['statusMessage'] as String? ??
        '';
  }

  /// Obtiene el texto de progreso formateado
  String get gameProgressText {
    final typed = gameProgressTyped;
    if (typed != null) {
      return typed.progressText;
    }

    final total = gameProgress?['totalClues'] as int? ?? 0;
    final discovered = gameProgress?['discoveredClues'] as int? ?? 0;
    return '$discovered de $total pistas completadas';
  }

  /// Obtiene si hay más pistas disponibles
  bool get hasMoreClues {
    return gameProgressTyped?.hasMoreClues ??
        gameProgress?['hasMoreClues'] as bool? ??
        true;
  }

  /// Obtiene el total de pistas
  int get totalClues {
    return gameProgressTyped?.totalClues ??
        gameProgress?['totalClues'] as int? ??
        0;
  }

  /// Obtiene las pistas descubiertas
  int get discoveredClues {
    return gameProgressTyped?.discoveredClues ??
        gameProgress?['discoveredClues'] as int? ??
        0;
  }
}