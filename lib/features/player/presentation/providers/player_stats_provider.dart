import 'package:flutter/foundation.dart';
import '../../../../shared/models/player_stats_models.dart';
import '../../../../shared/services/player_stats_api_service.dart';
import '../../../auth/presentation/providers/user_provider.dart';

enum PlayerStatsStatus { initial, loading, loaded, error }

class PlayerStatsProvider with ChangeNotifier {
  final UserProvider _userProvider;

  PlayerStatsProvider(this._userProvider);

  // Estado privado
  PlayerWinsResponse? _playerWins;
  PlayerStatsStatus _status = PlayerStatsStatus.initial;
  String? _errorMessage;

  PlayerAchievementsStatsResponse? _achievementsStats;

  // Nuevos getters públicos
  PlayerAchievementsStatsResponse? get achievementsStats => _achievementsStats;

  // Getters de conveniencia para historial de juegos
  List<GameParticipationItem> get gameHistory => _achievementsStats?.gameParticipation?.allGames ?? [];
  int get totalGamesPlayed => _achievementsStats?.gameParticipation?.count ?? 0;
  int get totalGamesWon => _achievementsStats?.gameWin?.count ?? 0;
  bool get hasGameHistory => gameHistory.isNotEmpty;

  GameParticipationItem? get mostRecentGame {
    if (gameHistory.isEmpty) return null;
    final sortedGames = List<GameParticipationItem>.from(gameHistory);
    sortedGames.sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return sortedGames.first;
  }

  // Getters públicos
  PlayerWinsResponse? get playerWins => _playerWins;
  PlayerStatsStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == PlayerStatsStatus.loading;
  bool get hasError => _status == PlayerStatsStatus.error;
  bool get hasData => _status == PlayerStatsStatus.loaded;

  // Getters de conveniencia
  int get totalWins => _playerWins?.totalWins ?? 0;
  List<PlayerWin> get allWins => _playerWins?.allWins ?? [];
  bool get hasWins => totalWins > 0;

  // ✅ NUEVO: Verificar si hay token disponible
  bool get _hasValidToken => _userProvider.token != null && _userProvider.isAuthenticated;

  /// ✅ MODIFICADO: Cargar estadísticas completas del jugador - Con token
  Future<void> loadPlayerAchievementsStats(String playerId) async {
    if (!_hasValidToken) {
      _setError('No hay token de autenticación disponible');
      debugPrint('❌ Error: No hay token disponible para cargar estadísticas');
      return;
    }

    _setLoading();
    try {
      debugPrint('📊 Cargando estadísticas completas para el jugador: $playerId');
      debugPrint('🔑 Token disponible: ${_userProvider.token?.substring(0, 20)}...');

      final response = await PlayerStatsApiService.getPlayerAchievementsStats(
        playerId,
        _userProvider.token!,
      );

      if (response.success && response.data != null) {
        _achievementsStats = response.data;
        _setLoaded();
        debugPrint('✅ Estadísticas cargadas exitosamente');
        debugPrint('🎮 Total juegos participados: $totalGamesPlayed');
        debugPrint('🏆 Total juegos ganados: $totalGamesWon');
      } else {
        _setError(response.message ?? 'Error al cargar estadísticas');
        debugPrint('❌ Error: ${response.message}');
      }
    } catch (e) {
      _setError('Error al cargar estadísticas: ${e.toString()}');
      debugPrint('❌ Excepción: $e');
    }
  }

  /// ✅ MODIFICADO: Cargar tanto victorias como estadísticas completas - Con token
  Future<void> loadAllPlayerStats(String playerId) async {
    if (!_hasValidToken) {
      _setError('No hay token de autenticación disponible');
      debugPrint('❌ Error: No hay token disponible para cargar datos completos');
      return;
    }

    _setLoading();
    try {
      debugPrint('📈 Cargando todos los datos del jugador: $playerId');

      // Cargar estadísticas completas (incluye historial)
      await loadPlayerAchievementsStats(playerId);

      // Opcionalmente también cargar victorias detalladas si se necesitan
      // await loadPlayerWins(playerId);
    } catch (e) {
      _setError('Error al cargar datos del jugador: ${e.toString()}');
      debugPrint('❌ Error cargando datos completos: $e');
    }
  }

  /// ✅ MODIFICADO: Cargar victorias del jugador - Con token
  Future<void> loadPlayerWins(String playerId) async {
    if (!_hasValidToken) {
      _setError('No hay token de autenticación disponible');
      debugPrint('❌ Error: No hay token disponible para cargar victorias');
      return;
    }

    _setLoading();
    try {
      debugPrint('🏆 Cargando victorias para el jugador: $playerId');
      debugPrint('🔑 Usando token: ${_userProvider.token?.substring(0, 20)}...');

      final response = await PlayerStatsApiService.getPlayerWins(
        playerId,
        _userProvider.token!,
      );

      if (response.success && response.data != null) {
        _playerWins = response.data;
        _setLoaded();
        debugPrint('✅ ${_playerWins!.totalWins} victorias cargadas exitosamente');
        debugPrint('🎮 Detalles: ${_playerWins!.allWins.map((win) => win.gameDetails.name).join(", ")}');
      } else {
        _setError(response.message ?? 'Error al cargar victorias');
        debugPrint('❌ Error: ${response.message}');
      }
    } catch (e) {
      _setError('Error al cargar victorias: ${e.toString()}');
      debugPrint('❌ Excepción: $e');
    }
  }

  /// ✅ NUEVO: Cargar estadísticas del usuario actual
  Future<void> loadCurrentUserStats() async {
    final currentUserId = _userProvider.currentUserId;

    if (currentUserId == null) {
      _setError('No hay usuario logueado');
      debugPrint('❌ Error: No hay usuario logueado');
      return;
    }

    debugPrint('👤 Cargando estadísticas del usuario actual: $currentUserId');
    await loadAllPlayerStats(currentUserId);
  }

  /// ✅ NUEVO: Refrescar datos del usuario actual
  Future<void> refreshCurrentUserStats() async {
    debugPrint('🔄 Refrescando estadísticas del usuario actual');
    await loadCurrentUserStats();
  }

  /// ✅ NUEVO: Recargar datos cuando cambie el token
  void onTokenChanged() {
    debugPrint('🔑 Token cambió, limpiando datos cacheados');
    clearStats();

    // Si hay un usuario logueado, recargar sus datos
    if (_userProvider.isAuthenticated && _userProvider.currentUserId != null) {
      loadCurrentUserStats();
    }
  }

  /// Obtener la victoria más reciente
  PlayerWin? get mostRecentWin {
    if (allWins.isEmpty) return null;

    // Ordenar por fecha de completado descendente y tomar la primera
    final sortedWins = List<PlayerWin>.from(allWins);
    sortedWins.sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return sortedWins.first;
  }

  /// Obtener tiempo promedio de completado
  double get averageCompletionTime {
    if (allWins.isEmpty) return 0.0;

    final totalMinutes = allWins
        .map((win) => win.gameDetails.completionTimeMinutes)
        .reduce((a, b) => a + b);

    return totalMinutes / allWins.length;
  }

  /// ✅ MEJORADO: Limpiar datos con logging
  void clearStats() {
    debugPrint('🧹 Limpiando estadísticas del jugador');
    _playerWins = null;
    _achievementsStats = null;
    _status = PlayerStatsStatus.initial;
    _errorMessage = null;
    notifyListeners();
  }

  /// ✅ NUEVO: Verificar si necesita autenticación y mostrar error apropiado
  bool _checkAuthentication() {
    if (!_userProvider.isAuthenticated) {
      _setError('Necesitas iniciar sesión para ver estas estadísticas');
      return false;
    }

    if (_userProvider.token == null) {
      _setError('Token de autenticación no disponible');
      return false;
    }

    return true;
  }

  /// ✅ NUEVO: Manejar errores de autenticación
  void _handleAuthError(String operation) {
    debugPrint('🔐 Error de autenticación en $operation');
    _setError('Sesión expirada. Por favor, inicia sesión nuevamente.');

    // Opcionalmente, disparar logout automático
    // _userProvider.logout();
  }

  /// ✅ NUEVO: Obtener estadísticas específicas con manejo de errores
  Future<T?> _executeWithAuth<T>(
      Future<T> Function(String token) operation,
      String operationName,
      ) async {
    if (!_checkAuthentication()) return null;

    try {
      debugPrint('🔧 Ejecutando $operationName con autenticación');
      return await operation(_userProvider.token!);
    } catch (e) {
      if (e.toString().contains('401') || e.toString().contains('Unauthorized')) {
        _handleAuthError(operationName);
      } else {
        _setError('Error en $operationName: ${e.toString()}');
      }
      return null;
    }
  }

  /// Métodos privados para cambiar estado
  void _setLoading() {
    _status = PlayerStatsStatus.loading;
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoaded() {
    _status = PlayerStatsStatus.loaded;
    _errorMessage = null;
    notifyListeners();
  }

  void _setError(String message) {
    _status = PlayerStatsStatus.error;
    _errorMessage = message;
    notifyListeners();
  }

  void clearError() {
    if (_status == PlayerStatsStatus.error) {
      _errorMessage = null;
      _status = PlayerStatsStatus.initial;
      notifyListeners();
    }
  }

  /// ✅ NUEVO: Información de debugging
  String get debugInfo {
    return '''
PlayerStatsProvider Debug Info:
- Status: $_status
- Has Token: $_hasValidToken
- Current User: ${_userProvider.currentUserId}
- Total Games: $totalGamesPlayed
- Total Wins: $totalGamesWon
- Error: $_errorMessage
''';
  }
}