// lib/features/sponsor/presentation/providers/sponsor_provider.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../shared/models/sponsor_models.dart';
import '../../../../shared/models/sponsor_history_models.dart';
import '../../../../shared/services/sponsor_api_service.dart';

class SponsorProvider extends ChangeNotifier {
  // ===== ESTADO DE JUEGOS DISPONIBLES =====
  AvailableGamesResponse? _availableGamesResponse;
  bool _isLoading = false;
  String? _errorMessage;

  // ===== ESTADO ESPECÍFICO PARA PUJAS =====
  bool _isBidding = false;
  String? _bidErrorMessage;

  // ===== ESTADO DE PUJAS ACTIVAS =====
  ActiveBidsResponse? _activeBidsResponse;
  bool _isLoadingActiveBids = false;
  String? _activeBidsErrorMessage;

  // ===== ESTADO PARA ACTUALIZACIÓN DE PUJAS =====
  bool _isUpdatingBid = false;
  String? _updateBidErrorMessage;

  // ===== ESTADO PARA NOTIFICACIONES =====
  List<Map<String, dynamic>> _bidNotifications = [];
  bool _isLoadingNotifications = false;

  // ===== TIMER PARA ACTUALIZACIÓN AUTOMÁTICA =====
  Timer? _autoRefreshTimer;

  // ===== ESTADO DE HISTORIAL DE PATROCINIOS =====
  SponsorGameHistory? _sponsorHistory;
  bool _isLoadingHistory = false;
  String? _historyErrorMessage;
  SponsorshipHistoryFilter _currentHistoryFilter = SponsorshipHistoryFilter.all;
  GameStatusFilter _currentGameStatusFilter = GameStatusFilter.all;
  SponsorshipHistorySort _currentHistorySort = SponsorshipHistorySort.dateDesc;

  // ===== GETTERS PARA JUEGOS DISPONIBLES =====
  AvailableGamesResponse? get availableGamesResponse => _availableGamesResponse;
  List<AvailableGame> get availableGames => _availableGamesResponse?.availableGames ?? [];
  SponsorInfo? get sponsorInfo => _availableGamesResponse?.sponsorInfo;
  int get totalAvailable => _availableGamesResponse?.totalAvailable ?? 0;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasGames => availableGames.isNotEmpty;

  // ===== GETTERS PARA ESTADO DE PUJAS =====
  bool get isBidding => _isBidding;
  String? get bidErrorMessage => _bidErrorMessage;

  // ===== GETTERS PARA PUJAS ACTIVAS =====
  ActiveBidsResponse? get activeBidsResponse => _activeBidsResponse;
  List<ActiveBid> get activeBids => _activeBidsResponse?.activeBids ?? [];
  bool get hasActiveBids => _activeBidsResponse?.hasActiveBids ?? false;
  int get totalActiveBids => _activeBidsResponse?.totalActiveBids ?? 0;
  bool get isLoadingActiveBids => _isLoadingActiveBids;
  String? get activeBidsErrorMessage => _activeBidsErrorMessage;

  // ===== GETTERS PARA ESTADO DE ACTUALIZACIÓN =====
  bool get isUpdatingBid => _isUpdatingBid;
  String? get updateBidErrorMessage => _updateBidErrorMessage;

  // ===== GETTERS PARA ESTADÍSTICAS DE PUJAS ACTIVAS =====
  List<ActiveBid> get winningBids => _activeBidsResponse?.winningBids ?? [];
  List<ActiveBid> get losingBids => _activeBidsResponse?.losingBids ?? [];
  List<ActiveBid> get closedBids => _activeBidsResponse?.closedBids ?? [];
  List<ActiveBid> get bidsRequiringAttention => _activeBidsResponse?.bidsRequiringAttention ?? [];
  List<ActiveBid> get bidsClosingSoon => _activeBidsResponse?.bidsClosingSoon ?? [];

  Map<String, int> get activeBidsStatistics => _activeBidsResponse?.statistics ?? {
    'total': 0,
    'winning': 0,
    'losing': 0,
    'closed': 0,
    'closingSoon': 0,
    'requireAttention': 0,
  };

  String get formattedTotalInvested => _activeBidsResponse?.formattedTotalInvested ?? '\$0';

  // ===== GETTERS PARA HISTORIAL =====
  SponsorGameHistory? get sponsorHistoryResponse => _sponsorHistory;
  List<GameParticipation> get gameParticipations => _sponsorHistory?.gameParticipations ?? [];
  bool get isLoadingHistory => _isLoadingHistory;
  String? get historyErrorMessage => _historyErrorMessage;
  bool get hasHistory => gameParticipations.isNotEmpty;
  int get totalHistoryGames => _sponsorHistory?.totalGames ?? 0;
  String get formattedTotalSponsorshipAmount => _sponsorHistory?.formattedTotalAmount ?? '\$0';
  SponsorshipHistoryFilter get currentHistoryFilter => _currentHistoryFilter;
  GameStatusFilter get currentGameStatusFilter => _currentGameStatusFilter;
  SponsorshipHistorySort get currentHistorySort => _currentHistorySort;

  // ===== GETTERS PARA NOTIFICACIONES =====
  List<Map<String, dynamic>> get bidNotifications => _bidNotifications;
  bool get isLoadingNotifications => _isLoadingNotifications;
  int get unreadNotificationsCount => _bidNotifications.where((n) => n['read'] == false).length;

  // ===== FILTROS DE JUEGOS DISPONIBLES =====
  List<AvailableGame> get gamesWithAuction =>
      availableGames.where((game) => game.hasActiveAuction).toList();

  List<AvailableGame> get gamesWithoutAuction =>
      availableGames.where((game) => !game.hasActiveAuction).toList();

  List<AvailableGame> get gamesWithActiveBids =>
      availableGames.where((game) => game.totalActiveBids > 0).toList();

  List<AvailableGame> get gamesWithoutAnyBids =>
      availableGames.where((game) => game.totalActiveBids == 0).toList();

  // ===== ESTADÍSTICAS GENERALES =====
  int get totalCluesAvailable =>
      availableGames.fold(0, (sum, game) => sum + game.collaborativeCluesDetails.length);

  int get totalActiveBidsInGames =>
      availableGames.fold(0, (sum, game) => sum + game.totalActiveBids);

  // ===== MÉTODOS PARA CARGAR HISTORIAL =====

  /// Cargar historial de patrocinios del sponsor
  Future<void> loadSponsorHistory(String sponsorId, String token) async {
    if (_isLoadingHistory) return;

    _setLoadingHistory(true);
    _clearHistoryError();

    try {
      print('📜 Cargando historial de patrocinios para sponsor: $sponsorId');

      final responseData = await SponsorApiService.getSponsorHistory(sponsorId, token);

      if (responseData != null) {
        _sponsorHistory = SponsorGameHistory.fromJson(responseData);
        print('✅ Historial cargado: ${_sponsorHistory!.totalGames} juegos');
        print('💰 Total invertido: ${_sponsorHistory!.formattedTotalAmount}');
        _setLoadingHistory(false);
      } else {
        _setHistoryError('No se pudo cargar el historial de patrocinios');
      }
    } catch (e) {
      print('❌ Error cargando historial: $e');
      _setHistoryError('Error al cargar historial: ${e.toString()}');
    }
  }

  /// Recargar historial de patrocinios
  Future<void> refreshSponsorHistory(String sponsorId, String token) async {
    _sponsorHistory = null;
    await loadSponsorHistory(sponsorId, token);
  }

  /// Establecer filtro de historial
  void setHistoryFilter(SponsorshipHistoryFilter filter) {
    _currentHistoryFilter = filter;
    notifyListeners();
  }

  /// Establecer filtro de estado de juego
  void setGameStatusFilter(GameStatusFilter filter) {
    _currentGameStatusFilter = filter;
    notifyListeners();
  }

  /// Establecer ordenamiento
  void setHistorySort(SponsorshipHistorySort sort) {
    _currentHistorySort = sort;
    notifyListeners();
  }

  /// Limpiar filtros
  void clearHistoryFilters() {
    _currentHistoryFilter = SponsorshipHistoryFilter.all;
    _currentGameStatusFilter = GameStatusFilter.all;
    notifyListeners();
  }

  /// Obtener estadísticas del historial
  Map<String, dynamic> getHistoryStatistics() {
    if (_sponsorHistory == null) {
      return {
        'totalGames': 0,
        'totalAmount': 0,
        'totalUnlocks': 0,
        'averageRoi': 0.0,
      };
    }

    return {
      'totalGames': _sponsorHistory!.totalGames,
      'totalAmount': _sponsorHistory!.totalSponsorshipAmount,
      'totalUnlocks': _sponsorHistory!.totalUnlocks,
      'averageRoi': _sponsorHistory!.totalSponsorshipAmount > 0
          ? (_sponsorHistory!.totalUnlocks / _sponsorHistory!.totalSponsorshipAmount) * 100
          : 0.0,
    };
  }

  /// Calcular métricas de rendimiento
  Map<String, dynamic> calculatePerformanceMetrics() {
    final stats = getHistoryStatistics();

    return {
      'roi': stats['averageRoi'],
      'unlockRate': stats['totalGames'] > 0
          ? (stats['totalUnlocks'] / stats['totalGames']).toStringAsFixed(1)
          : '0',
      'averageInvestment': stats['totalGames'] > 0
          ? (stats['totalAmount'] / stats['totalGames']).round()
          : 0,
    };
  }

  /// Obtener estadísticas de métodos de adquisición
  Map<String, dynamic> getAcquisitionStatistics() {
    if (_sponsorHistory == null) {
      return {
        'directAssignments': {'count': 0, 'amount': 0},
        'auctionWins': {'count': 0, 'amount': 0},
        'hybrid': {'count': 0, 'amount': 0},
      };
    }

    int directCount = 0;
    int auctionCount = 0;
    int hybridCount = 0;
    int directAmount = 0;
    int auctionAmount = 0;
    int hybridAmount = 0;

    for (final participation in gameParticipations) {
      if (participation.isHybridAcquisition) {
        hybridCount++;
        hybridAmount += participation.totalSponsorshipAmount;
      } else if (participation.isDirectOnly) {
        directCount++;
        directAmount += participation.totalSponsorshipAmount;
      } else if (participation.isAuctionOnly) {
        auctionCount++;
        auctionAmount += participation.totalSponsorshipAmount;
      }
    }

    return {
      'directAssignments': {'count': directCount, 'amount': directAmount},
      'auctionWins': {'count': auctionCount, 'amount': auctionAmount},
      'hybrid': {'count': hybridCount, 'amount': hybridAmount},
    };
  }

  /// Exportar historial
  Future<Map<String, dynamic>?> exportHistory(
      String sponsorId,
      String token, {
        String format = 'csv',
      }) async {
    try {
      print('📤 Exportando historial en formato: $format');

      final exportData = await SponsorApiService.exportSponsorHistory(
        sponsorId,
        token,
        format: format,
      );

      return exportData;
    } catch (e) {
      print('❌ Error exportando historial: $e');
      return null;
    }
  }

  // ===== MÉTODOS PARA CARGAR JUEGOS DISPONIBLES =====

  /// Cargar juegos disponibles para un sponsor
  Future<void> loadAvailableGames(String sponsorId) async {
    if (_isLoading) return;

    _setLoading(true);
    _clearError();

    try {
      print('📄 Cargando juegos disponibles para sponsor: $sponsorId');

      final responseData = await SponsorApiService.getAvailableGames(sponsorId);

      if (responseData != null) {
        _availableGamesResponse = AvailableGamesResponse.fromJson(responseData);
        print('✅ Juegos cargados: ${_availableGamesResponse!.totalAvailable}');
        print('🎯 Total pistas disponibles: $totalCluesAvailable');
        print('💰 Total pujas activas: $totalActiveBidsInGames');
        _setLoading(false);
      } else {
        _setError('No se pudo cargar la información de juegos disponibles');
      }
    } catch (e) {
      print('❌ Error cargando juegos disponibles: $e');
      _setError('Error al cargar juegos disponibles: ${e.toString()}');
    }
  }

  /// Recargar juegos disponibles
  Future<void> refreshAvailableGames(String sponsorId) async {
    _availableGamesResponse = null;
    await loadAvailableGames(sponsorId);
  }

  // ===== MÉTODOS PARA PUJAS EN JUEGOS DISPONIBLES =====

  /// Realizar puja en una pista colaborativa específica
  Future<bool> placeBidOnClue({
    required String sponsorId,
    required String gameId,
    required String clueId,
    required int bidAmount,
    required String token,
  }) async {
    if (_isBidding) {
      print('⚠️ Ya hay una puja en progreso');
      return false;
    }

    _setBidding(true);
    _clearBidError();

    try {
      print('💰 Realizando puja: gameId=$gameId, clueId=$clueId, amount=$bidAmount');

      final response = await SponsorApiService.placeBidOnClue(
        gameId,
        clueId,
        sponsorId,
        bidAmount,
        token,
      );

      if (response.success) {
        print('✅ Puja realizada exitosamente: ${response.message}');
        print('🏆 Subasta ID: ${response.id}');
        print('🎮 Juego: ${response.gameName}');
        print('📊 Estado: ${response.status}');

        final updatedClue = response.getClueById(clueId);
        if (updatedClue != null) {
          print('🎯 Pista actualizada: ${updatedClue.clueTitle}');
          print('💰 Nueva puja: ${updatedClue.formattedCurrentBid}');
          if (updatedClue.hasBidder) {
            print('👤 Pujador actual: ${updatedClue.currentBidderName}');
          }
        }

        await _removeGameFromList(gameId);
        _updateStatisticsAfterBid();

        _setBidding(false);
        return true;
      } else {
        print('❌ Error en la puja: ${response.message}');
        _setBidError(response.message);
        return false;
      }
    } catch (e) {
      print('❌ Error realizando puja: $e');
      _setBidError('Error al realizar la puja: ${e.toString()}');
      return false;
    }
  }

  /// Validar puja antes de realizarla
  Future<bool> validateBid({
    required String sponsorId,
    required String gameId,
    required String clueId,
    required int bidAmount,
    required String token,
  }) async {
    try {
      final validation = await SponsorApiService.validateBid(
        gameId,
        clueId,
        sponsorId,
        bidAmount,
        token,
      );

      return validation['valid'] ?? false;
    } catch (e) {
      print('❌ Error validando puja: $e');
      return false;
    }
  }

  /// Calcular incremento sugerido basado en las reglas de subasta
  int calculateSuggestedBid(String gameId, String clueId) {
    final clue = getClueDetail(gameId, clueId);
    final game = getGameById(gameId);

    if (clue == null || game?.auctionInfo == null) {
      return 0;
    }

    final minimumNext = clue.bidInfo.minimumNextBid;
    final increment = game!.auctionInfo!.incrementValue;

    return minimumNext + increment;
  }

  // ===== MÉTODOS PARA PUJAS ACTIVAS =====

  /// Cargar pujas activas del usuario
  Future<void> loadActiveBids(String userId, String token) async {
    if (_isLoadingActiveBids) return;

    _setLoadingActiveBids(true);
    _clearActiveBidsError();

    try {
      print('📄 Cargando pujas activas para usuario: $userId');

      final responseData = await SponsorApiService.getActiveBids(userId, token);

      if (responseData != null) {
        _activeBidsResponse = ActiveBidsResponse.fromJson(responseData);
        print('✅ Pujas activas cargadas: ${_activeBidsResponse!.totalActiveBids}');
        print('🏆 Pujas ganando: ${winningBids.length}');
        print('📉 Pujas perdiendo: ${losingBids.length}');
        print('⚠️ Pujas requieren atención: ${bidsRequiringAttention.length}');
        _setLoadingActiveBids(false);
      } else {
        _setActiveBidsError('No se pudo cargar la información de pujas activas');
      }
    } catch (e) {
      print('❌ Error cargando pujas activas: $e');
      _setActiveBidsError('Error al cargar pujas activas: ${e.toString()}');
    }
  }

  /// Recargar pujas activas
  Future<void> refreshActiveBids(String userId, String token) async {
    _activeBidsResponse = null;
    await loadActiveBids(userId, token);
  }

  /// Actualizar una puja existente
  Future<bool> updateActiveBid({
    required String gameId,
    required String clueId,
    required String sponsorId,
    required int newAmount,
    required String token,
    required String userId,
  }) async {
    if (_isUpdatingBid) {
      print('⚠️ Ya hay una actualización de puja en progreso');
      return false;
    }

    _setUpdatingBid(true);
    _clearUpdateBidError();

    try {
      print('💰 Actualizando puja: gameId=$gameId, clueId=$clueId, newAmount=$newAmount');

      final validation = await SponsorApiService.validateBidUpdate(
        gameId,
        clueId,
        sponsorId,
        newAmount,
        token,
      );

      if (validation['valid'] != true) {
        _setUpdateBidError(validation['message'] ?? 'La actualización no es válida');
        return false;
      }

      final response = await SponsorApiService.updateExistingBid(
        gameId,
        clueId,
        sponsorId,
        newAmount,
        token,
      );

      if (response.success) {
        print('✅ Puja actualizada exitosamente: ${response.message}');
        print('🏆 Subasta ID: ${response.id}');
        print('🎮 Juego: ${response.gameName}');

        await refreshActiveBids(userId, token);

        _setUpdatingBid(false);
        return true;
      } else {
        print('❌ Error en la actualización: ${response.message}');
        _setUpdateBidError(response.message);
        return false;
      }
    } catch (e) {
      print('❌ Error actualizando puja: $e');
      _setUpdateBidError('Error al actualizar la puja: ${e.toString()}');
      return false;
    }
  }

  /// Obtener pujas filtradas
  List<ActiveBid> getFilteredActiveBids(ActiveBidFilter filter) {
    if (_activeBidsResponse == null) return [];

    switch (filter) {
      case ActiveBidFilter.all:
        return activeBids;
      case ActiveBidFilter.winning:
        return winningBids;
      case ActiveBidFilter.losing:
        return losingBids;
      case ActiveBidFilter.closingSoon:
        return bidsClosingSoon;
      case ActiveBidFilter.closed:
        return closedBids;
      case ActiveBidFilter.requireAttention:
        return bidsRequiringAttention;
    }
  }

  /// Obtener pujas ordenadas por prioridad
  List<ActiveBid> get activeBidsOrderedByPriority =>
      _activeBidsResponse?.bidsOrderedByPriority ?? [];

  /// Buscar una puja activa por ID
  ActiveBid? getActiveBidById(String bidId) {
    return _activeBidsResponse?.getBidById(bidId);
  }

  /// Verificar si se puede actualizar una puja específica
  bool canUpdateActiveBid(String bidId) {
    final bid = getActiveBidById(bidId);
    return bid?.canUpdateBid ?? false;
  }

  /// Obtener siguiente puja mínima para una puja específica
  int? getNextMinimumBidForActiveBid(String bidId) {
    final bid = getActiveBidById(bidId);
    return bid?.auctionStatus.nextMinimumBid;
  }

  /// Calcular puja sugerida para una puja específica
  int? getSuggestedBidForActiveBid(String bidId) {
    final bid = getActiveBidById(bidId);
    return bid?.suggestedBid;
  }

  /// Obtener tiempo restante para una puja específica
  Duration? getTimeRemainingForActiveBid(String bidId) {
    final bid = getActiveBidById(bidId);
    return bid?.auctionStatus.timeRemaining;
  }

  /// Verificar si una puja requiere atención urgente
  bool doesActiveBidRequireAttention(String bidId) {
    final bid = getActiveBidById(bidId);
    return bid?.requiresAttention ?? false;
  }

  // ===== MÉTODOS PARA NOTIFICACIONES =====

  /// Cargar notificaciones de pujas
  Future<void> loadBidNotifications(String userId, String token, {bool unreadOnly = false}) async {
    if (_isLoadingNotifications) return;

    _setLoadingNotifications(true);

    try {
      print('🔔 Cargando notificaciones de pujas para usuario: $userId');

      final notifications = await SponsorApiService.getBidNotifications(
        userId,
        token,
        unreadOnly: unreadOnly,
      );

      _bidNotifications = notifications;
      print('✅ Notificaciones cargadas: ${notifications.length}');
      print('🔔 No leídas: $unreadNotificationsCount');

      _setLoadingNotifications(false);
    } catch (e) {
      print('❌ Error cargando notificaciones: $e');
      _setLoadingNotifications(false);
    }
  }

  /// Marcar notificaciones como leídas
  Future<void> markNotificationsAsRead(List<String> notificationIds, String userId, String token) async {
    try {
      final success = await SponsorApiService.markNotificationsAsRead(userId, notificationIds, token);

      if (success) {
        for (final notification in _bidNotifications) {
          if (notificationIds.contains(notification['id'])) {
            notification['read'] = true;
          }
        }
        notifyListeners();
      }
    } catch (e) {
      print('❌ Error marcando notificaciones como leídas: $e');
    }
  }

  // ===== MÉTODOS PARA AUTO-REFRESH =====

  /// Iniciar actualización automática de pujas activas
  void startAutoRefresh(String userId, String token, {Duration interval = const Duration(minutes: 2)}) {
    stopAutoRefresh();

    _autoRefreshTimer = Timer.periodic(interval, (timer) {
      if (_activeBidsResponse != null && !_isLoadingActiveBids) {
        print('🔄 Actualización automática de pujas activas');
        loadActiveBids(userId, token);
      }
    });

    print('⏰ Actualización automática iniciada cada ${interval.inMinutes} minutos');
  }

  /// Detener actualización automática
  void stopAutoRefresh() {
    if (_autoRefreshTimer != null) {
      _autoRefreshTimer!.cancel();
      _autoRefreshTimer = null;
      print('⏹️ Actualización automática detenida');
    }
  }

  // ===== MÉTODOS DE UTILIDAD =====

  /// Buscar un juego específico por ID
  AvailableGame? getGameById(String gameId) {
    try {
      return availableGames.firstWhere((game) => game.id == gameId);
    } catch (e) {
      print('⚠️ Juego con ID $gameId no encontrado');
      return null;
    }
  }

  /// Obtener información de una pista específica
  CollaborativeClueDetail? getClueDetail(String gameId, String clueId) {
    final game = getGameById(gameId);
    return game?.getClueById(clueId);
  }

  /// Verificar si el usuario puede pujar en una pista
  bool canUserBidOnClue(String gameId, String clueId) {
    final clue = getClueDetail(gameId, clueId);
    return clue?.canUserBid ?? false;
  }

  /// Obtener el monto mínimo siguiente para una pista
  int? getMinimumNextBid(String gameId, String clueId) {
    final clue = getClueDetail(gameId, clueId);
    return clue?.bidInfo.minimumNextBid;
  }

  /// Verificar si el usuario está pujando en alguna pista del juego
  bool isUserBiddingOnGame(String gameId) {
    final game = getGameById(gameId);
    return game?.isUserBiddingOnAnyClue ?? false;
  }

  /// Verificar si un juego tiene subasta activa
  bool isGameAuctionActive(String gameId) {
    final game = getGameById(gameId);
    return game?.hasActiveAuction ?? false;
  }

  /// Obtener información de subasta de un juego
  AuctionInfo? getGameAuctionInfo(String gameId) {
    final game = getGameById(gameId);
    return game?.auctionInfo;
  }

  /// Verificar si una subasta está por cerrar (menos de 24 horas)
  bool isAuctionClosingSoon(String gameId) {
    final auctionInfo = getGameAuctionInfo(gameId);
    if (auctionInfo == null) return false;
    return auctionInfo.isClosingSoon;
  }

  /// Verificar si una subasta ya cerró
  bool isAuctionClosed(String gameId) {
    final auctionInfo = getGameAuctionInfo(gameId);
    if (auctionInfo == null) return false;
    return auctionInfo.isClosed;
  }

  /// Formatear fecha de cierre de subasta
  String formatAuctionClosingDate(String gameId) {
    final auctionInfo = getGameAuctionInfo(gameId);
    if (auctionInfo == null) return 'No disponible';
    return auctionInfo.formattedClosingDate;
  }

  /// Formatear monto inicial de subasta
  String formatStartingAmount(String gameId) {
    final auctionInfo = getGameAuctionInfo(gameId);
    if (auctionInfo == null) return '\$0';
    return auctionInfo.formattedStartingAmount;
  }

  /// Formatear valor de incremento
  String formatIncrementValue(String gameId) {
    final auctionInfo = getGameAuctionInfo(gameId);
    if (auctionInfo == null) return '\$0';
    return auctionInfo.formattedIncrementValue;
  }

  /// Obtener estado de subasta como texto
  String getAuctionStatusText(String gameId) {
    if (!isGameAuctionActive(gameId)) {
      return 'Sin subasta';
    }

    if (isAuctionClosed(gameId)) {
      return 'Subasta cerrada';
    }

    if (isAuctionClosingSoon(gameId)) {
      return 'Cerrando pronto';
    }

    return 'Subasta activa';
  }

  /// Obtener color del estado de subasta
  Color getAuctionStatusColor(String gameId) {
    if (!isGameAuctionActive(gameId)) {
      return Colors.grey;
    }

    if (isAuctionClosed(gameId)) {
      return Colors.red;
    }

    if (isAuctionClosingSoon(gameId)) {
      return Colors.orange;
    }

    return Colors.green;
  }

  /// Obtener días restantes para cierre de subasta
  int getDaysUntilAuctionClose(String gameId) {
    final auctionInfo = getGameAuctionInfo(gameId);
    if (auctionInfo == null) return 0;
    return auctionInfo.daysRemaining;
  }

  /// Obtener horas restantes para cierre de subasta
  int getHoursUntilAuctionClose(String gameId) {
    final auctionInfo = getGameAuctionInfo(gameId);
    if (auctionInfo == null) return 0;
    return auctionInfo.hoursRemaining;
  }

  /// Verificar si se puede participar en la subasta
  bool canParticipateInAuction(String gameId) {
    return isGameAuctionActive(gameId) && !isAuctionClosed(gameId);
  }

  /// Formatear montos de moneda
  String formatCurrency(int amount) {
    return '\$${amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    )}';
  }




/// Obtener estadísticas resumidas para la UI
Map<String, dynamic> getGameStatistics() {
  return {
    'totalGames': this.totalAvailable,
    'gamesWithAuction': this.gamesWithAuction.length,
    'gamesWithoutAuction': this.gamesWithoutAuction.length,
    'gamesWithBids': this.gamesWithActiveBids.length,
    'gamesWithoutBids': this.gamesWithoutAnyBids.length,
    'totalClues': this.totalCluesAvailable,
    'totalActiveBids': this.totalActiveBidsInGames,
  };
}

/// Limpiar datos del provider
void clearData() {
  _availableGamesResponse = null;
  _clearError();
  _clearBidError();
  clearActiveBidsData();
  clearHistoryData();
  notifyListeners();
}

/// Limpiar datos de pujas activas
void clearActiveBidsData() {
  _activeBidsResponse = null;
  _clearActiveBidsError();
  _clearUpdateBidError();
  _bidNotifications.clear();
  stopAutoRefresh();
  notifyListeners();
}

// ===== MÉTODOS PRIVADOS PARA MANEJO DE ESTADO =====

// Para juegos disponibles
void _setLoading(bool loading) {
  _isLoading = loading;
  notifyListeners();
}

void _setError(String error) {
  _errorMessage = error;
  _isLoading = false;
  notifyListeners();
}

void _clearError() {
  _errorMessage = null;
  notifyListeners();
}

// Para pujas
void _setBidding(bool bidding) {
  _isBidding = bidding;
  notifyListeners();
}

void _setBidError(String error) {
  _bidErrorMessage = error;
  _isBidding = false;
  notifyListeners();
}

void _clearBidError() {
  _bidErrorMessage = null;
  notifyListeners();
}

// Para pujas activas
void _setLoadingActiveBids(bool loading) {
  _isLoadingActiveBids = loading;
  notifyListeners();
}

void _setActiveBidsError(String error) {
  _activeBidsErrorMessage = error;
  _isLoadingActiveBids = false;
  notifyListeners();
}

void _clearActiveBidsError() {
  _activeBidsErrorMessage = null;
  notifyListeners();
}

// Para actualización de pujas
void _setUpdatingBid(bool updating) {
  _isUpdatingBid = updating;
  notifyListeners();
}

void _setUpdateBidError(String error) {
  _updateBidErrorMessage = error;
  _isUpdatingBid = false;
  notifyListeners();
}

void _clearUpdateBidError() {
  _updateBidErrorMessage = null;
  notifyListeners();
}

// Para historial
void _setLoadingHistory(bool loading) {
  _isLoadingHistory = loading;
  notifyListeners();
}

void _setHistoryError(String error) {
  _historyErrorMessage = error;
  _isLoadingHistory = false;
  notifyListeners();
}

void _clearHistoryError() {
  _historyErrorMessage = null;
  notifyListeners();
}

/// Limpiar datos del historial
void clearHistoryData() {
  _sponsorHistory = null;
  _clearHistoryError();
  _currentHistoryFilter = SponsorshipHistoryFilter.all;
  _currentGameStatusFilter = GameStatusFilter.all;
  _currentHistorySort = SponsorshipHistorySort.dateDesc;
  notifyListeners();
}

// Para notificaciones
void _setLoadingNotifications(bool loading) {
  _isLoadingNotifications = loading;
  notifyListeners();
}

// Métodos auxiliares privados
Future<void> _removeGameFromList(String gameId) async {
  if (_availableGamesResponse == null) return;

  final updatedGames = _availableGamesResponse!.availableGames
      .where((game) => game.id != gameId)
      .toList();

  _availableGamesResponse = AvailableGamesResponse(
    availableGames: updatedGames,
    totalAvailable: updatedGames.length,
    sponsorInfo: _availableGamesResponse!.sponsorInfo,
  );

  print('🗑️ Juego $gameId removido de la lista. Juegos restantes: ${updatedGames.length}');
  notifyListeners();
}

void _updateStatisticsAfterBid() {
  print('📊 Estadísticas actualizadas:');
  print('  - Total juegos disponibles: $totalAvailable');
  print('  - Total pistas disponibles: $totalCluesAvailable');
  print('  - Total pujas activas: $totalActiveBidsInGames');
}

@override
void dispose() {
  stopAutoRefresh();
  super.dispose();
}
}