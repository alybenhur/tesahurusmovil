// En lib/features/game/presentation/providers/qr_validation_provider.dart
import 'package:flutter/foundation.dart';
import '../../../../shared/models/user_models.dart';
import '../../../../shared/models/game_models.dart';
import '../../../../shared/models/clue_models.dart';
import '../../../../shared/services/game_api_service.dart';
import '../../../../shared/services/clue_api_service.dart';
import '../../../../shared/services/location_service.dart';
import '../../../auth/presentation/providers/user_provider.dart';

// Clase para el resultado del descubrimiento de pista
class ClueDiscoveryResult {
  final bool success;
  final String message;
  final Clue? clue;
  final GameProgressData? gameProgress;
  final bool isGameCompleted;

  ClueDiscoveryResult({
    required this.success,
    required this.message,
    this.clue,
    this.gameProgress,
    this.isGameCompleted = false,
  });

  factory ClueDiscoveryResult.fromJson(Map<String, dynamic> json) {
    return ClueDiscoveryResult(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      clue: json['data']?['clue'] != null
          ? Clue.fromJson(json['data']['clue'])
          : null,
      gameProgress: json['data']?['gameProgress'] != null
          ? GameProgressData.fromJson(json['data']['gameProgress'])
          : null,
      isGameCompleted: json['data']?['isGameCompleted'] ?? false,
    );
  }
}

// Clase para datos de progreso del juego
class GameProgressData {
  final int totalClues;
  final int discoveredClues;
  final double progress;
  final bool hasMoreClues;

  GameProgressData({
    required this.totalClues,
    required this.discoveredClues,
    required this.progress,
    required this.hasMoreClues,
  });

  factory GameProgressData.fromJson(Map<String, dynamic> json) {
    return GameProgressData(
      totalClues: json['totalClues'] ?? 0,
      discoveredClues: json['discoveredClues'] ?? 0,
      progress: (json['progress'] ?? 0.0).toDouble(),
      hasMoreClues: json['hasMoreClues'] ?? false,
    );
  }
}

class QrValidationProvider extends ChangeNotifier {
  // ✅ NUEVO: Inyección de UserProvider
  final UserProvider _userProvider;

  QrValidationProvider(this._userProvider);

  final GameApiService _gameApiService = GameApiService();
  final ClueApiService _clueApiService = ClueApiService();

  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  ClueDiscoveryResult? _lastDiscoveryResult;
  List<PlayerGameProgress> _playerGames = [];

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  ClueDiscoveryResult? get lastDiscoveryResult => _lastDiscoveryResult;
  List<PlayerGameProgress> get playerGames => _playerGames;

  // ✅ NUEVO: Helper para obtener token con validación
  String? get _token {
    if (!_userProvider.isAuthenticated) {
      _errorMessage = 'Usuario no autenticado. Inicia sesión nuevamente.';
      notifyListeners();
      return null;
    }
    return _userProvider.token;
  }

  // ✅ NUEVO: Verificar autenticación antes de operaciones
  bool _checkAuthentication() {
    if (!_userProvider.isAuthenticated) {
      _errorMessage = 'Usuario no autenticado. Inicia sesión nuevamente.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
    return true;
  }

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    _lastDiscoveryResult = null;
    notifyListeners();
  }

  // ✅ MODIFICADO: Validar y procesar QR - Con token
  Future<bool> validateAndProcessQR(
      String qrCode,
      String userId, {
        double? latitude,
        double? longitude,
      }) async {
    if (!_checkAuthentication()) return false;

    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    _lastDiscoveryResult = null;
    notifyListeners();

    try {
      print('🔍 === INICIO VALIDACIÓN QR CON UBICACIÓN ===');
      print('📱 Código QR (ID de pista): $qrCode');
      print('👤 Usuario ID: $userId');
      print('📍 Ubicación proporcionada: ${latitude != null ? '$latitude, $longitude' : 'No proporcionada'}');

      double? finalLatitude = latitude;
      double? finalLongitude = longitude;

      if (finalLatitude == null || finalLongitude == null) {
        print('🗺️ Obteniendo ubicación desde LocationService...');

        final locationResult = await LocationService.instance.getLocationForScanning();

        if (!locationResult.success) {
          print('❌ No se pudo obtener ubicación: ${locationResult.errorMessage}');
          _errorMessage = 'Ubicación requerida: ${locationResult.errorMessage}';
          return false;
        }

        finalLatitude = locationResult.latitude!;
        finalLongitude = locationResult.longitude!;
        print('✅ Ubicación obtenida: $finalLatitude, $finalLongitude (precisión: ${locationResult.accuracy?.toInt()}m)');
      }

      print('📍 Enviando ubicación al backend: $finalLatitude, $finalLongitude');

      print('🔄 Intentando descubrir pista...');
      final discoveryResult = await _discoverClueWithLocation(
          qrCode,
          userId,
          finalLatitude,
          finalLongitude
      );

      if (discoveryResult.success) {
        print('✅ Pista descubierta exitosamente!');
        print('📊 Progreso: ${discoveryResult.gameProgress?.discoveredClues}/${discoveryResult.gameProgress?.totalClues}');
        print('🎯 Juego completado: ${discoveryResult.isGameCompleted}');

        _successMessage = discoveryResult.message;
        _lastDiscoveryResult = discoveryResult;

        await _updateLocalProgress(userId);

        return true;
      } else {
        print('❌ Error descubriendo pista: ${discoveryResult.message}');
        _errorMessage = discoveryResult.message;
        return false;
      }

    } catch (e) {
      print('❌ Error general en validación: $e');
      _errorMessage = _extractErrorMessage(e.toString());
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
      print('🔍 === FIN VALIDACIÓN QR ===');
    }
  }

  // ✅ MODIFICADO: Descubrir pista con ubicación - Con token
  Future<ClueDiscoveryResult> _discoverClueWithLocation(
      String clueId,
      String userId,
      double latitude,
      double longitude
      ) async {
    try {
      print('🔄 Descubriendo pista con ubicación:');
      print('  - Pista ID: $clueId');
      print('  - Usuario ID: $userId');
      print('  - Ubicación: $latitude, $longitude');

      final response = await ClueApiService.discoverClueQr(
        clueId,
        userId,
        latitude,
        longitude,
        _token!, // ✅ NUEVO: Pasar token
      );

      print('📡 Respuesta API discoverClue:');
      print('  - Success: ${response.success}');
      print('  - Message: ${response.message}');
      print('  - Data: ${response.data}');

      if (response.success && response.data != null) {
        final result = ClueDiscoveryResult.fromJson({
          'success': true,
          'message': response.message ?? 'Pista descubierta exitosamente',
          'data': response.data,
        });

        print('✅ Resultado del descubrimiento:');
        print('  - Pista: ${result.clue?.title}');
        print('  - Progreso: ${result.gameProgress?.discoveredClues}/${result.gameProgress?.totalClues}');
        print('  - Completado: ${result.isGameCompleted}');

        return result;
      } else {
        print('❌ Error en descubrimiento: ${response.message}');
        return ClueDiscoveryResult(
          success: false,
          message: response.message ?? 'Error al descubrir la pista',
        );
      }
    } catch (e) {
      print('❌ Excepción descubriendo pista: $e');

      final errorMessage = _extractErrorMessage(e.toString());

      return ClueDiscoveryResult(
        success: false,
        message: errorMessage,
      );
    }
  }

  // ✅ SIMPLIFICADO: Validar QR con ubicación automática - Con token
  Future<bool> validateAndProcessQRWithAutoLocation(String qrCode, String userId) async {
    if (!_checkAuthentication()) return false;

    print('🗺️ Iniciando validación con ubicación automática...');

    try {
      final locationResult = await LocationService.instance.getLocationForScanning();

      if (!locationResult.success) {
        print('❌ No se puede procesar sin ubicación: ${locationResult.errorMessage}');
        _errorMessage = 'Ubicación requerida: ${locationResult.errorMessage}';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      print('✅ Ubicación obtenida, procesando QR...');
      return await validateAndProcessQR(
          qrCode,
          userId,
          latitude: locationResult.latitude,
          longitude: locationResult.longitude
      );

    } catch (e) {
      print('❌ Error en validación con ubicación automática: $e');
      _errorMessage = 'Error obteniendo ubicación: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ✅ MÉTODO HELPER: Obtener información de ubicación actual
  Future<Map<String, dynamic>> getCurrentLocationInfo() async {
    try {
      final locationResult = await LocationService.instance.getCurrentLocation();

      return {
        'hasLocation': locationResult.success,
        'latitude': locationResult.latitude,
        'longitude': locationResult.longitude,
        'accuracy': locationResult.accuracy,
        'error': locationResult.success ? null : locationResult.errorMessage,
        'timestamp': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      return {
        'hasLocation': false,
        'error': 'Error obteniendo ubicación: $e',
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  // ✅ MODIFICADO: Buscar pista por código QR - Con token
  Future<Clue?> _findClueByQRCode(String clueId) async {
    if (!_checkAuthentication()) return null;

    try {
      print('🔄 Buscando pista por ID: $clueId');

      final response = await _clueApiService.getClueById(clueId, _token!);

      print('📡 Respuesta API getClueById:');
      print('  - Success: ${response.success}');
      print('  - Message: ${response.message}');

      if (response.success && response.data != null) {
        final clue = Clue.fromJson(response.data);
        print('✅ Pista encontrada: ${clue.title} (Juego: ${clue.gameId})');
        return clue;
      }

      print('❌ Pista no encontrada');
      return null;
    } catch (e) {
      print('❌ Error buscando pista por ID: $e');
      return null;
    }
  }

  // ✅ MODIFICADO: Descubrir pista usando el endpoint optimizado - Con token
  Future<ClueDiscoveryResult> _discoverClue(String clueId, String userId, double latitude,
      double longitude) async {
    if (!_checkAuthentication()) {
      return ClueDiscoveryResult(
        success: false,
        message: 'Usuario no autenticado',
      );
    }

    try {
      print('🔄 Descubriendo pista:');
      print('  - Pista ID: $clueId');
      print('  - Usuario ID: $userId');

      final response = await ClueApiService.discoverClueQr(clueId, userId, latitude,
          longitude, _token!); // ✅ NUEVO: Pasar token

      print('📡 Respuesta API discoverClue:');
      print('  - Success: ${response.success}');
      print('  - Message: ${response.message}');
      print('  - Data: ${response.data}');

      if (response.success && response.data != null) {
        final result = ClueDiscoveryResult.fromJson({
          'success': true,
          'message': response.message ?? 'Pista descubierta exitosamente',
          'data': response.data,
        });

        print('✅ Resultado del descubrimiento:');
        print('  - Pista: ${result.clue?.title}');
        print('  - Progreso: ${result.gameProgress?.discoveredClues}/${result.gameProgress?.totalClues}');
        print('  - Completado: ${result.isGameCompleted}');

        return result;
      } else {
        print('❌ Error en descubrimiento: ${response.message}');
        return ClueDiscoveryResult(
          success: false,
          message: response.message ?? 'Error al descubrir la pista',
        );
      }
    } catch (e) {
      print('❌ Excepción descubriendo pista: $e');

      final errorMessage = _extractErrorMessage(e.toString());

      return ClueDiscoveryResult(
        success: false,
        message: errorMessage,
      );
    }
  }

  String _extractErrorMessage(String error) {
    String cleanError = error.replaceAll('Exception: ', '');

    if (cleanError.contains('Esta no es la pista que sigue en el orden')) {
      return 'Esta no es la pista que sigue en el orden. Busca la pista anterior.';
    }

    if (cleanError.contains('Bad Request')) {
      return 'Solicitud inválida. Verifica el código QR.';
    }

    if (cleanError.contains('No tienes acceso')) {
      return 'No tienes acceso a este juego.';
    }

    if (cleanError.contains('ya fue descubierta')) {
      return 'Esta pista ya fue descubierta anteriormente.';
    }

    if (cleanError.contains('No tienes juegos activos')) {
      return 'No tienes juegos activos en este momento.';
    }

    return cleanError.isNotEmpty ? cleanError : 'Error desconocido';
  }

  // ✅ MODIFICADO: Obtener juegos activos del jugador - Con token
  Future<List<PlayerGameProgress>> _getPlayerActiveGames(String userId) async {
    if (!_checkAuthentication()) return [];

    try {
      print('🔄 Obteniendo juegos del jugador: $userId');
      final response = await _gameApiService.getPlayerGames(userId, _token!);

      print('📡 Respuesta API getPlayerGames:');
      print('  - Success: ${response.success}');
      print('  - Message: ${response.message}');
      print('  - Data type: ${response.data?.runtimeType}');

      if (response.success && response.data != null) {
        List<PlayerGameProgress> allGames = [];

        if (response.data is List) {
          allGames = (response.data as List)
              .map((json) {
            print('  - Procesando juego JSON: $json');
            return PlayerGameProgress.fromJson(json);
          })
              .toList();
        }

        print('🎮 Total juegos obtenidos: ${allGames.length}');

        final activeGames = allGames.where((game) {
          print('  - Juego ${game.gameId}: status = ${game.status}');
          final isActive = game.status == PlayerGameStatus.active;
          print('    ¿Es activo? $isActive');
          return isActive;
        }).toList();

        _playerGames = activeGames;
        print('✅ Juegos activos filtrados: ${activeGames.length}');
        return activeGames;
      }

      print('❌ Respuesta de API no exitosa o sin datos');
      return [];
    } catch (e) {
      print('❌ Error obteniendo juegos del jugador: $e');
      return [];
    }
  }

  // ✅ MODIFICADO: Actualizar progreso local - Con token
  Future<void> _updateLocalProgress(String userId) async {
    if (!_checkAuthentication()) return;

    print('🔄 Actualizando progreso local...');
    await _getPlayerActiveGames(userId);
  }

  // ✅ MODIFICADO: Obtener información detallada de una pista - Con token
  Future<Clue?> getClueDetails(String clueId) async {
    if (!_checkAuthentication()) return null;

    try {
      final response = await _clueApiService.getClueById(clueId, _token!);
      if (response.success && response.data != null) {
        return Clue.fromJson(response.data);
      }
      return null;
    } catch (e) {
      debugPrint('Error obteniendo detalles de pista: $e');
      return null;
    }
  }

  PlayerGameProgress? getGameProgress(String gameId) {
    try {
      return _playerGames.firstWhere((game) => game.gameId == gameId);
    } catch (e) {
      return null;
    }
  }

  int getDiscoveredCluesCount(String gameId) {
    final progress = getGameProgress(gameId);
    return progress?.discoveredClues.length ?? 0;
  }

  int getNextClueOrder(String gameId) {
    return getDiscoveredCluesCount(gameId) + 1;
  }

  GameProgressData? getCurrentGameProgress() {
    return _lastDiscoveryResult?.gameProgress;
  }

  bool isCurrentGameCompleted() {
    return _lastDiscoveryResult?.isGameCompleted ?? false;
  }

  Clue? getLastDiscoveredClue() {
    return _lastDiscoveryResult?.clue;
  }

  // ✅ MODIFICADO: MÉTODO TEMPORAL PARA DEBUG - Con token
  Future<List<PlayerGameProgress>> getAllPlayerGames(String userId) async {
    if (!_checkAuthentication()) return [];

    try {
      print('🔄 Obteniendo TODOS los juegos del jugador: $userId');
      final response = await _gameApiService.getPlayerGames(userId, _token!);

      if (response.success && response.data != null) {
        List<PlayerGameProgress> allGames = [];

        if (response.data is List) {
          allGames = (response.data as List)
              .map((json) {
            print('  - Juego completo: $json');
            return PlayerGameProgress.fromJson(json);
          })
              .toList();
        }

        print('🎮 TODOS los juegos: ${allGames.length}');
        for (var game in allGames) {
          print('  - ID: ${game.gameId}, Status: ${game.status}, Activo: ${game.isActive}');
        }

        return allGames;
      }

      return [];
    } catch (e) {
      print('❌ Error obteniendo todos los juegos: $e');
      return [];
    }
  }
}