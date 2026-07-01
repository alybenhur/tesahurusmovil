import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../shared/models/clue_models.dart';
import '../../../../shared/models/player_progress_models.dart' hide CollaborativeClueStatus;
import '../../../../shared/services/clue_api_service.dart';
import '../../../../shared/services/collaborative_clue_api_service.dart' hide CollaborativeClueStatus;

class CollaborativeClueProvider with ChangeNotifier {
  // Estados de pistas colaborativas por clueId
  final Map<String, CollaborativeClueStatus> _collaborativeStatuses = {};

  // Timers activos para cada pista colaborativa
  final Map<String, Timer> _activeTimers = {};

  // Estado de carga
  bool _isLoading = false;
  String? _error;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;

  Map<String, CollaborativeClueStatus> get collaborativeStatuses =>
      Map.unmodifiable(_collaborativeStatuses);

  /// Obtiene el estado de una pista colaborativa específica
  CollaborativeClueStatus? getCollaborativeStatus(String clueId) {
    return _collaborativeStatuses[clueId];
  }

  /// Lee una pista colaborativa
  Future<CollaborativeClueResponse?> readCollaborativeClue({
    required String gameId,
    required String clueId,
    required String playerId,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      final response = await CollaborativeClueApiService.readCollaborativeClue(
        gameId: gameId,
        clueId: clueId,
        playerId: playerId,
      );

      if (response.isSuccess && response.data != null) {
        final collaborativeResponse = response.data!;

        // Actualizar el estado local
        _collaborativeStatuses[clueId] = collaborativeResponse.status;

        // Configurar o actualizar el timer si es necesario
        _setupTimerForClue(clueId, collaborativeResponse.status);

        notifyListeners();
        return collaborativeResponse;
      } else {
        _setError(response.message);
        return null;
      }
    } catch (e) {
      _setError('Error al leer la pista colaborativa: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Obtiene el estado actual de una pista colaborativa
  Future<void> refreshCollaborativeStatus(String gameId, String clueId) async {
    try {
      final response = await CollaborativeClueApiService.getCollaborativeClueStatus(
        gameId: gameId,
        clueId: clueId,
      );

      if (response.isSuccess && response.data != null) {
        _collaborativeStatuses[clueId] = response.data!;
        _setupTimerForClue(clueId, response.data!);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error al actualizar estado colaborativo: $e');
    }
  }

  /// Carga todas las pistas colaborativas activas de un juego
  Future<void> loadActiveCollaborativeClues(String gameId) async {
    try {
      _setLoading(true);
      _clearError();

      final response = await CollaborativeClueApiService.getActiveCollaborativeClues(
        gameId: gameId,
      );

      if (response.isSuccess && response.data != null) {
        // Limpiar estados anteriores
        _clearAllTimers();
        _collaborativeStatuses.clear();

        // Cargar nuevos estados
        for (final status in response.data!) {
          _collaborativeStatuses[status.clueId] = status;
          _setupTimerForClue(status.clueId, status);
        }

        notifyListeners();
      } else {
        _setError(response.message);
      }
    } catch (e) {
      _setError('Error al cargar pistas colaborativas: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Reinicia una pista colaborativa
  Future<bool> resetCollaborativeClue({
    required String gameId,
    required String clueId,
    String? adminId,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      final response = await CollaborativeClueApiService.resetCollaborativeClue(
        gameId: gameId,
        clueId: clueId,
        adminId: adminId,
      );

      if (response.isSuccess) {
        // Actualizar el estado local después del reinicio
        await refreshCollaborativeStatus(gameId, clueId);
        return true;
      } else {
        _setError(response.message);
        return false;
      }
    } catch (e) {
      _setError('Error al reiniciar la pista: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Configura un timer para una pista colaborativa
  void _setupTimerForClue(String clueId, CollaborativeClueStatus status) {
    // Cancelar timer existente si existe
    _activeTimers[clueId]?.cancel();

    if (status.timeRemainingMs != null && status.timeRemainingMs! > 0) {
      _activeTimers[clueId] = Timer.periodic(
        const Duration(seconds: 1),
            (timer) {
          final currentStatus = _collaborativeStatuses[clueId];
          if (currentStatus == null) {
            timer.cancel();
            return;
          }

          // Calcular tiempo restante
          final now = DateTime.now();
          final expiresAt = currentStatus.expiresAt;

          if (expiresAt == null || now.isAfter(expiresAt)) {
            // Tiempo agotado
            timer.cancel();
            _activeTimers.remove(clueId);

            // Actualizar estado a expirado
            _collaborativeStatuses[clueId] = CollaborativeClueStatus(
              clueId: currentStatus.clueId,
              currentReadings: currentStatus.currentReadings,
              requiredReadings: currentStatus.requiredReadings,
             // firstReadingAt: currentStatus.firstReadingAt,
              expiresAt: currentStatus.expiresAt,
              timeRemainingMs: 0,
              readingPlayerIds: currentStatus.readingPlayerIds,
              state: CollaborativeClueState.expired,
              canStartNewAttempt: true,
            );

            notifyListeners();
          } else {
            // Actualizar tiempo restante
            final timeRemaining = expiresAt.difference(now).inMilliseconds;
            _collaborativeStatuses[clueId] = CollaborativeClueStatus(
              clueId: currentStatus.clueId,
              currentReadings: currentStatus.currentReadings,
              requiredReadings: currentStatus.requiredReadings,
              //firstReadingAt: currentStatus.firstReadingAt,
              expiresAt: currentStatus.expiresAt,
              timeRemainingMs: timeRemaining,
              readingPlayerIds: currentStatus.readingPlayerIds,
              state: currentStatus.state,
              canStartNewAttempt: currentStatus.canStartNewAttempt,
            );

            notifyListeners();
          }
        },
      );
    }
  }

  /// Verifica si un jugador ya leyó una pista colaborativa
  bool hasPlayerReadClue(String clueId, String playerId) {
    final status = _collaborativeStatuses[clueId];
    return status?.readingPlayerIds.contains(playerId) ?? false;
  }

  /// Obtiene el tiempo restante formateado para una pista
  String getFormattedTimeRemaining(String clueId) {
    final status = _collaborativeStatuses[clueId];
    if (status?.timeRemainingMs == null || status!.timeRemainingMs! <= 0) {
      return '00:00';
    }

    final duration = Duration(milliseconds: status.timeRemainingMs!);
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Obtiene el progreso de lecturas para una pista
  double getReadingProgress(String clueId) {
    final status = _collaborativeStatuses[clueId];
    if (status == null || status.requiredReadings == 0) return 0.0;

    return (status.currentReadings / status.requiredReadings).clamp(0.0, 1.0);
  }

  /// Verifica si una pista está lista para ser completada
  bool isClueReadyToComplete(String clueId) {
    final status = _collaborativeStatuses[clueId];
    return status?.isCompleted ?? false;
  }

  /// Verifica si una pista ha expirado
  bool hasClueExpired(String clueId) {
    final status = _collaborativeStatuses[clueId];
    return status?.isExpired ?? false;
  }

  /// Obtiene todas las pistas que están esperando más jugadores
  List<String> getCluesWaitingForPlayers() {
    return _collaborativeStatuses.entries
        .where((entry) =>
    entry.value.state == CollaborativeClueState.active &&
     //   !entry.value.hasRequiredReadings &&
        entry.value.isActive)
        .map((entry) => entry.key)
        .toList();
  }

  /// Obtiene todas las pistas que están completadas
  List<String> getCompletedClues() {
    return _collaborativeStatuses.entries
        .where((entry) => entry.value.state == CollaborativeClueState.completed)
        .map((entry) => entry.key)
        .toList();
  }

  /// Limpia todos los timers activos
  void _clearAllTimers() {
    for (final timer in _activeTimers.values) {
      timer.cancel();
    }
    _activeTimers.clear();
  }

  /// Métodos de utilidad para manejo de estado
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }

  @override
  void dispose() {
    _clearAllTimers();
    super.dispose();
  }
}

/// Stream provider para actualizaciones en tiempo real
class CollaborativeClueStreamProvider {
  static Stream<CollaborativeClueStatus> getStatusStream({
    required String gameId,
    required String clueId,
    Duration interval = const Duration(seconds: 5),
  }) {
    return Stream.periodic(interval).asyncMap((_) async {
      final response = await CollaborativeClueApiService.getCollaborativeClueStatus(
        gameId: gameId,
        clueId: clueId,
      );

      if (response.isSuccess && response.data != null) {
        return response.data!;
      }

      throw Exception(response.message);
    });
  }
}