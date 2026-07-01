// lib/features/admin/presentation/providers/game_sponsor_provider.dart
import 'package:flutter/foundation.dart';
import '../../../../shared/models/clue_models.dart';
import '../../../../shared/models/game_sponsor_association_models.dart';
import '../../../../shared/models/sponsor_models.dart';
import '../../../../shared/models/game_models.dart';
import '../../../../shared/services/game_sponsor_api_service.dart';
import '../../../../shared/services/sponsor_api_service.dart'; // ðŸ†• AGREGAR ESTE IMPORT
import '../../../auth/presentation/providers/user_provider.dart';

class GameSponsorProvider extends ChangeNotifier {
  // Referencia al UserProvider para obtener token automÃ¡ticamente
  UserProvider? _userProvider;

  // Estados principales
  Map<String, List<GameSponsorAssociation>> _gameAssociations = {}; // gameId -> asociaciones
  bool _isLoading = false;
  String? _errorMessage;

  // Estados para operaciones especÃ­ficas
  bool _isCreating = false;
  bool _isUpdating = false;
  bool _isDeleting = false;
  bool _isValidating = false;

  // Estados para datos relacionados
  Map<String, List<Sponsor>> _availableSponsorsCache = {}; // gameId -> sponsors disponibles
  Map<String, List<Clue>> _collaborativeCluesCache = {}; // gameId -> pistas colaborativas
  List<GameSponsorAssociation> _allAssociations = []; // Para dashboard admin

  // ðŸ†• NUEVO: Cache de sponsors individuales para mejor rendimiento
  Map<String, Sponsor> _sponsorCache = {}; // sponsorId -> sponsor

  // Estados para estadÃ­sticas
  Map<String, Map<String, dynamic>> _gameStatsCache = {}; // gameId -> stats

  // Getters principales
  bool get isLoading => _isLoading;
  bool get isCreating => _isCreating;
  bool get isUpdating => _isUpdating;
  bool get isDeleting => _isDeleting;
  bool get isValidating => _isValidating;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;

  // Getter para obtener el token del UserProvider
  String? get _token => _userProvider?.token;

  // Getter para verificar permisos de admin
  bool get _hasAdminPermissions => _userProvider?.isAdmin ?? false;

  /// Inicializar con referencia al UserProvider
  void initialize(UserProvider userProvider) {
    _userProvider = userProvider;
    debugPrint('ðŸ”— GameSponsorProvider: Conectado con UserProvider');
  }

  /// Limpiar estado de error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Limpiar todos los datos
  void clear() {
    _gameAssociations.clear();
    _availableSponsorsCache.clear();
    _collaborativeCluesCache.clear();
    _allAssociations.clear();
    _gameStatsCache.clear();
    _sponsorCache.clear(); // ðŸ†• NUEVO: Limpiar cache de sponsors
    _errorMessage = null;
    _isLoading = false;
    _isCreating = false;
    _isUpdating = false;
    _isDeleting = false;
    _isValidating = false;
    notifyListeners();
    debugPrint('ðŸ§¹ GameSponsorProvider: Estado limpiado');
  }

  /// Verificar token y permisos antes de operaciones
  bool _checkAuthAndPermissions({bool requireAdmin = true}) {
    if (_token == null) {
      _errorMessage = 'Token de autenticaciÃ³n no disponible';
      notifyListeners();
      return false;
    }

    if (requireAdmin && !_hasAdminPermissions) {
      _errorMessage = 'No tienes permisos de administrador';
      notifyListeners();
      return false;
    }

    return true;
  }

  /// Obtener asociaciones de un juego especÃ­fico
  List<GameSponsorAssociation> getGameAssociations(String gameId) {
    return _gameAssociations[gameId] ?? [];
  }

  /// Cargar asociaciones de un juego (ðŸ†• MEJORADO con pre-carga de sponsors)
  Future<bool> loadGameAssociations(String gameId) async {
    if (!_checkAuthAndPermissions()) {
      return false;
    }

    try {
      debugPrint('ðŸ“¥ GameSponsorProvider: Cargando asociaciones del juego $gameId...');
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final associations = await GameSponsorApiService.getGameSponsors(gameId, _token!);

      _gameAssociations[gameId] = associations;

      // ðŸ†• NUEVO: Pre-cargar datos de sponsors en segundo plano
      _preloadSponsorsData(associations);

      debugPrint('âœ… GameSponsorProvider: ${associations.length} asociaciones cargadas para juego $gameId');
      return true;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('âŒ GameSponsorProvider Error loading game associations: $_errorMessage');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ðŸ†• NUEVOS MÃ‰TODOS PARA MOSTRAR NOMBRES DE SPONSORS

  /// ðŸ†• Pre-cargar datos de sponsors en segundo plano
  void _preloadSponsorsData(List<GameSponsorAssociation> associations) {
    Future.microtask(() async {
      final sponsorIds = associations.map((a) => a.sponsorId).toSet().toList();
      debugPrint('ðŸš€ Pre-cargando datos de ${sponsorIds.length} sponsors en segundo plano');

      await getSponsorsByIds(sponsorIds);

      if (hasListeners) {
        notifyListeners();
      }

      debugPrint('âœ… Pre-carga de sponsors completada');
    });
  }

  /// ðŸ†• Obtener mÃºltiples sponsors por sus IDs (optimizado)
  Future<Map<String, Sponsor>> getSponsorsByIds(List<String> sponsorIds) async {
    if (!_checkAuthAndPermissions(requireAdmin: false)) {
      return {};
    }

    final Map<String, Sponsor> result = {};
    final List<String> needToLoad = [];

    // Separar IDs que ya estÃ¡n en cache de los que necesitan ser cargados
    for (final sponsorId in sponsorIds) {
      if (_sponsorCache.containsKey(sponsorId)) {
        result[sponsorId] = _sponsorCache[sponsorId]!;
        debugPrint('ðŸ“¦ Sponsor $sponsorId obtenido desde cache: ${_sponsorCache[sponsorId]!.nombreEmpresa}');
      } else {
        needToLoad.add(sponsorId);
      }
    }

    // Cargar sponsors que no estÃ¡n en cache
 /*   if (needToLoad.isNotEmpty) {
      try {
        debugPrint('ðŸ”„ Cargando ${needToLoad.length} sponsors desde API: ${needToLoad.join(", ")}');

        // Usar el mÃ©todo batch si existe, sino usar individual
        final loadedSponsors = await SponsorApiService.getSponsorsByIds(needToLoad, _token!);

        debugPrint('âœ… Obtenidos ${loadedSponsors.length} sponsors del API');

        // Cachear todos los sponsors obtenidos
        for (final sponsor in loadedSponsors) {
          if (sponsor.id != null) {
            _sponsorCache[sponsor.id!] = sponsor;
            result[sponsor.id!] = sponsor;
            debugPrint('ðŸ“¦ Sponsor ${sponsor.nombreEmpresa} cacheado exitosamente');
          }
        }
      } catch (e) {
        debugPrint('âŒ Error cargando sponsors batch: $e');
        // Fallback: usar el mÃ©todo individual existente
        for (final sponsorId in needToLoad) {
          final sponsor = await getSponsorById(sponsorId);
          if (sponsor != null && sponsor.id != null) {
            result[sponsor.id!] = sponsor;
          }
        }
      }
    }*/

    debugPrint('âœ… Total sponsors obtenidos: ${result.length}/${sponsorIds.length}');
    return result;
  }

  /// ðŸ†• Obtener asociaciones enriquecidas con datos del sponsor (MÃ‰TODO PRINCIPAL)
  Future<List<GameSponsorAssociationInfo>> getEnrichedGameAssociations(String gameId) async {
    debugPrint('ðŸ”„ Obteniendo asociaciones enriquecidas para juego $gameId');

    // Primero obtener las asociaciones bÃ¡sicas
    final associations = getGameAssociations(gameId);

    if (associations.isEmpty) {
      debugPrint('ðŸ“­ No hay asociaciones para el juego $gameId');
      return [];
    }

    // Obtener IDs Ãºnicos de sponsors
    final sponsorIds = associations.map((a) => a.sponsorId).toSet().toList();
    debugPrint('ðŸŽ¯ Sponsors a cargar: ${sponsorIds.join(", ")}');

    // Cargar datos de todos los sponsors
    final sponsorsMap = await getSponsorsByIds(sponsorIds);

    // Crear lista enriquecida
    final List<GameSponsorAssociationInfo> enrichedList = [];

    for (final association in associations) {
      final sponsor = sponsorsMap[association.sponsorId];

      enrichedList.add(GameSponsorAssociationInfo(
        association: association,
        sponsorName: sponsor?.nombreEmpresa,
        // TODO: Si necesitas nombre del juego o pista, agregar aquÃ­
        gameName: null,
        clueName: null,
      ));

      debugPrint('âœ¨ AsociaciÃ³n enriquecida: ${sponsor?.nombreEmpresa ?? association.sponsorId} (${association.sponsorshipType.displayName})');
    }

    debugPrint('âœ… ${enrichedList.length} asociaciones enriquecidas creadas');
    return enrichedList;
  }

  /// ðŸ†• Limpiar cache de sponsors
  void clearSponsorCache() {
    debugPrint('ðŸ§¹ Limpiando cache de sponsors (${_sponsorCache.length} elementos)');
    _sponsorCache.clear();
    notifyListeners();
  }

  /// ðŸ†• Limpiar cache de un sponsor especÃ­fico
  void clearSponsorFromCache(String sponsorId) {
    final sponsorName = _sponsorCache[sponsorId]?.nombreEmpresa ?? sponsorId;
    debugPrint('ðŸ§¹ Eliminando sponsor $sponsorName del cache');
    _sponsorCache.remove(sponsorId);
    notifyListeners();
  }

  /// Crear una nueva asociaciÃ³n
  Future<bool> createAssociation(String gameId, CreateGameSponsorAssociationRequest request) async {
    if (!_checkAuthAndPermissions()) {
      return false;
    }

    try {
      debugPrint('âž• GameSponsorProvider: Creando asociaciÃ³n para juego $gameId...');
      _isCreating = true;
      _errorMessage = null;
      notifyListeners();

      final newAssociation = await GameSponsorApiService.createGameSponsorAssociation(gameId, request, _token!);

      // Actualizar cache local
      if (_gameAssociations[gameId] != null) {
        _gameAssociations[gameId]!.add(newAssociation);
      }

      // Limpiar cache de sponsors disponibles para este juego
      _availableSponsorsCache.remove(gameId);

      debugPrint('âœ… GameSponsorProvider: AsociaciÃ³n creada exitosamente');
      return true;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('âŒ GameSponsorProvider Error creating association: $_errorMessage');
      return false;
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  /// âœ… NUEVO: Asignar sponsor a juego usando el endpoint correcto
  Future<bool> assignSponsorToGame(String gameId, AssignSponsorToGameRequest request) async {
    if (!_checkAuthAndPermissions()) {
      return false;
    }

    try {
      debugPrint('âž• GameSponsorProvider: Asignando sponsor a juego $gameId...');
      _isCreating = true;
      _errorMessage = null;
      notifyListeners();

      final newAssociation = await GameSponsorApiService.assignSponsorToGame(gameId, request, _token!);

      // Actualizar cache local
      if (_gameAssociations[gameId] != null) {
        _gameAssociations[gameId]!.add(newAssociation);
      } else {
        _gameAssociations[gameId] = [newAssociation];
      }

      // Limpiar cache de sponsors disponibles para este juego
      _availableSponsorsCache.remove(gameId);

      debugPrint('âœ… GameSponsorProvider: Sponsor asignado exitosamente');
      return true;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('âŒ GameSponsorProvider Error assigning sponsor: $_errorMessage');
      return false;
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  /// âœ… ACTUALIZADO: Actualizar sponsor en juego usando gameId y sponsorId
  Future<bool> updateGameSponsor(String gameId, String sponsorId, UpdateGameSponsorAssociationRequest request) async {
    if (!_checkAuthAndPermissions()) {
      return false;
    }

    try {
      debugPrint('âœï¸ GameSponsorProvider: Actualizando sponsor $sponsorId en juego $gameId...');
      _isUpdating = true;
      _errorMessage = null;
      notifyListeners();

      final updatedAssociation = await GameSponsorApiService.updateGameSponsor(gameId, sponsorId, request, _token!);

      // Actualizar cache local
      if (_gameAssociations[gameId] != null) {
        final associations = _gameAssociations[gameId]!;
        final index = associations.indexWhere((a) => a.sponsorId == sponsorId);
        if (index != -1) {
          associations[index] = updatedAssociation;
        }
      }

      debugPrint('âœ… GameSponsorProvider: Sponsor actualizado exitosamente');
      return true;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('âŒ GameSponsorProvider Error updating game sponsor: $_errorMessage');
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  /// âœ… DEPRECATED: Eliminar una asociaciÃ³n por ID (usar removeSponsorFromGame)
  @deprecated
  Future<bool> deleteAssociation(String associationId) async {
    _errorMessage = 'MÃ©todo obsoleto. Usa removeSponsorFromGame(gameId, sponsorId)';
    notifyListeners();
    return false;
  }

  /// âœ… NUEVO: Remover sponsor de un juego
  Future<bool> removeSponsorFromGame(String gameId, String sponsorId) async {
    if (!_checkAuthAndPermissions()) {
      return false;
    }

    try {
      debugPrint('ðŸ—‘ï¸ GameSponsorProvider: Removiendo sponsor $sponsorId del juego $gameId...');
      _isDeleting = true;
      _errorMessage = null;
      notifyListeners();

      final success = await GameSponsorApiService.removeSponsorFromGame(gameId, sponsorId, _token!);

      if (success) {
        // Remover de cache local
        if (_gameAssociations[gameId] != null) {
          _gameAssociations[gameId]!.removeWhere((a) => a.sponsorId == sponsorId);
        }

        // Limpiar cache de sponsors disponibles
        _availableSponsorsCache.remove(gameId);

        debugPrint('âœ… GameSponsorProvider: Sponsor removido exitosamente');
        return true;
      } else {
        _errorMessage = 'No se pudo remover el sponsor del juego';
        return false;
      }

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('âŒ GameSponsorProvider Error removing sponsor: $_errorMessage');
      return false;
    } finally {
      _isDeleting = false;
      notifyListeners();
    }
  }

  /// âœ… NUEVO: Activar sponsor
  Future<bool> activateSponsor(String gameId, String sponsorId) async {
    if (!_checkAuthAndPermissions()) {
      return false;
    }

    try {
      debugPrint('âœ… GameSponsorProvider: Activando sponsor $sponsorId...');
      _isUpdating = true;
      _errorMessage = null;
      notifyListeners();

      final updatedAssociation = await GameSponsorApiService.activateSponsor(gameId, sponsorId, _token!);

      // Actualizar cache local
      if (_gameAssociations[gameId] != null) {
        final associations = _gameAssociations[gameId]!;
        final index = associations.indexWhere((a) => a.sponsorId == sponsorId);
        if (index != -1) {
          associations[index] = updatedAssociation;
        }
      }

      debugPrint('âœ… GameSponsorProvider: Sponsor activado exitosamente');
      return true;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('âŒ GameSponsorProvider Error activating sponsor: $_errorMessage');
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  /// âœ… NUEVO: Desactivar sponsor
  Future<bool> deactivateSponsor(String gameId, String sponsorId) async {
    if (!_checkAuthAndPermissions()) {
      return false;
    }

    try {
      debugPrint('âŒ GameSponsorProvider: Desactivando sponsor $sponsorId...');
      _isUpdating = true;
      _errorMessage = null;
      notifyListeners();

      final updatedAssociation = await GameSponsorApiService.deactivateSponsor(gameId, sponsorId, _token!);

      // Actualizar cache local
      if (_gameAssociations[gameId] != null) {
        final associations = _gameAssociations[gameId]!;
        final index = associations.indexWhere((a) => a.sponsorId == sponsorId);
        if (index != -1) {
          associations[index] = updatedAssociation;
        }
      }

      debugPrint('âœ… GameSponsorProvider: Sponsor desactivado exitosamente');
      return true;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('âŒ GameSponsorProvider Error deactivating sponsor: $_errorMessage');
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  /// âœ… ACTUALIZADO: Obtener sponsors disponibles para un juego (ðŸ†• MEJORADO con cache de sponsors)
  Future<List<Sponsor>> getAvailableSponsorsForGame(String gameId) async {
    if (!_checkAuthAndPermissions(requireAdmin: false)) {
      return [];
    }

    // Usar cache si estÃ¡ disponible
    if (_availableSponsorsCache.containsKey(gameId)) {
      return _availableSponsorsCache[gameId]!;
    }

    try {
      debugPrint('ðŸ“¥ GameSponsorProvider: Obteniendo sponsors disponibles para juego $gameId...');

      // Obtener todos los sponsors del sistema
      final availableSponsors = await GameSponsorApiService.getAvailableSponsorsForGame(gameId, _token!);

      // TODO: Filtrar sponsors que ya estÃ¡n asociados al juego
      // Por ahora devolvemos todos los sponsors
      final filteredSponsors = availableSponsors;

      // Guardar en cache
      _availableSponsorsCache[gameId] = filteredSponsors;

      // ðŸ†• NUEVO: Cachear sponsors individuales tambiÃ©n
      for (final sponsor in filteredSponsors) {
        if (sponsor.id != null) {
          _sponsorCache[sponsor.id!] = sponsor;
        }
      }

      debugPrint('âœ… GameSponsorProvider: ${filteredSponsors.length} sponsors disponibles para juego $gameId');
      return filteredSponsors;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('âŒ GameSponsorProvider Error getting available sponsors: $_errorMessage');
      return [];
    }
  }

  /// âœ… NUEVO: Obtener todos los sponsors del sistema
  Future<Map<String, dynamic>?> getAllSponsors({
    int page = 1,
    int limit = 10,
    String? search,
  }) async {
    if (!_checkAuthAndPermissions(requireAdmin: false)) {
      return null;
    }

    try {
      debugPrint('ðŸ“¥ GameSponsorProvider: Obteniendo todos los sponsors...');

      final sponsorsData = await GameSponsorApiService.getAllSponsors(
          _token!,
          page: page,
          limit: limit,
          search: search
      );

      debugPrint('âœ… GameSponsorProvider: Sponsors obtenidos exitosamente');
      return sponsorsData;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('âŒ GameSponsorProvider Error getting all sponsors: $_errorMessage');
      return null;
    }
  }

  /// âœ… MEJORADO: Obtener sponsor por ID (ahora con cache)
  Future<Sponsor?> getSponsorById(String sponsorId) async {
    if (!_checkAuthAndPermissions(requireAdmin: false)) {
      return null;
    }

    // ðŸ†• NUEVO: Verificar cache primero
    if (_sponsorCache.containsKey(sponsorId)) {
      debugPrint('ðŸ“¦ Sponsor $sponsorId obtenido desde cache: ${_sponsorCache[sponsorId]!.nombreEmpresa}');
      return _sponsorCache[sponsorId];
    }

    try {
      debugPrint('ðŸ“¥ GameSponsorProvider: Obteniendo sponsor $sponsorId desde API...');

      final sponsor = await GameSponsorApiService.getSponsorById(sponsorId, _token!);

      // ðŸ†• NUEVO: Cachear sponsor obtenido
      if (sponsor != null && sponsor.id != null) {
        _sponsorCache[sponsor.id!] = sponsor;
        debugPrint('ðŸ“¦ Sponsor ${sponsor.nombreEmpresa} cacheado exitosamente');
      }

      debugPrint('âœ… GameSponsorProvider: Sponsor obtenido exitosamente');
      return sponsor;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('âŒ GameSponsorProvider Error getting sponsor: $_errorMessage');
      return null;
    }
  }

  /// âœ… NUEVO: Buscar sponsor por NIT
  Future<Sponsor?> getSponsorByNit(String nit) async {
    if (!_checkAuthAndPermissions(requireAdmin: false)) {
      return null;
    }

    try {
      debugPrint('ðŸ“¥ GameSponsorProvider: Buscando sponsor con NIT $nit...');

      final sponsor = await GameSponsorApiService.getSponsorByNit(nit, _token!);

      debugPrint('âœ… GameSponsorProvider: BÃºsqueda completada');
      return sponsor;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('âŒ GameSponsorProvider Error searching sponsor by NIT: $_errorMessage');
      return null;
    }
  }

  /// âœ… NUEVO: Obtener conteo de sponsors
  Future<int> getSponsorsCount() async {
    if (!_checkAuthAndPermissions(requireAdmin: false)) {
      return 0;
    }

    try {
      debugPrint('ðŸ“¥ GameSponsorProvider: Obteniendo conteo de sponsors...');

      final count = await GameSponsorApiService.getSponsorsCount(_token!);

      debugPrint('âœ… GameSponsorProvider: $count sponsors en total');
      return count;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('âŒ GameSponsorProvider Error getting sponsors count: $_errorMessage');
      return 0;
    }
  }

  /// Obtener pistas colaborativas de un juego
  Future<List<Clue>> getCollaborativeClues(String gameId) async {
    if (!_checkAuthAndPermissions(requireAdmin: false)) {
      return [];
    }

    // Usar cache si estÃ¡ disponible
    if (_collaborativeCluesCache.containsKey(gameId)) {
      return _collaborativeCluesCache[gameId]!;
    }

    try {
      debugPrint('ðŸ“¥ GameSponsorProvider: Obteniendo pistas colaborativas para juego $gameId...');

      final collaborativeClues = await GameSponsorApiService.getCollaborativeClues(gameId, _token!);

      // Guardar en cache
      _collaborativeCluesCache[gameId] = collaborativeClues;

      debugPrint('âœ… GameSponsorProvider: ${collaborativeClues.length} pistas colaborativas para juego $gameId');
      return collaborativeClues;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('âŒ GameSponsorProvider Error getting collaborative clues: $_errorMessage');
      return [];
    }
  }

  /// Validar si se puede asignar un sponsor a una pista
  Future<bool> canAssignSponsorToClue(String gameId, String sponsorId, String clueId) async {
    if (!_checkAuthAndPermissions(requireAdmin: false)) {
      return false;
    }

    try {
      debugPrint('ðŸ” GameSponsorProvider: Validando asignaciÃ³n de sponsor $sponsorId a pista $clueId...');
      _isValidating = true;
      notifyListeners();

      final canAssign = await GameSponsorApiService.canAssignSponsorToClue(gameId, sponsorId, clueId, _token!);

      debugPrint('âœ… GameSponsorProvider: ValidaciÃ³n completada - ${canAssign ? 'Permitido' : 'No permitido'}');
      return canAssign;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('âŒ GameSponsorProvider Error validating assignment: $_errorMessage');
      return false;
    } finally {
      _isValidating = false;
      notifyListeners();
    }
  }

  /// Verificar si un sponsor ya estÃ¡ asociado a un juego
  Future<bool> isSponsorAssociated(String gameId, String sponsorId) async {
    if (!_checkAuthAndPermissions(requireAdmin: false)) {
      return false;
    }

    try {
      debugPrint('ðŸ” GameSponsorProvider: Verificando asociaciÃ³n de sponsor $sponsorId en juego $gameId...');

      final isAssociated = await GameSponsorApiService.isSponsorAssociatedToGame(gameId, sponsorId, _token!);

      debugPrint('âœ… GameSponsorProvider: Sponsor ${isAssociated ? 'ya estÃ¡' : 'no estÃ¡'} asociado');
      return isAssociated;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('âŒ GameSponsorProvider Error checking association: $_errorMessage');
      return false;
    }
  }

  /// Cargar estadÃ­sticas de sponsors de un juego
  Future<Map<String, dynamic>?> loadGameSponsorStats(String gameId) async {
    if (!_checkAuthAndPermissions(requireAdmin: false)) {
      return null;
    }

    try {
      debugPrint('ðŸ“Š GameSponsorProvider: Cargando estadÃ­sticas para juego $gameId...');

      final stats = await GameSponsorApiService.getGameSponsorStats(gameId, _token!);

      // Guardar en cache
      _gameStatsCache[gameId] = stats;

      debugPrint('âœ… GameSponsorProvider: EstadÃ­sticas cargadas');
      notifyListeners();
      return stats;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('âŒ GameSponsorProvider Error loading stats: $_errorMessage');
      return null;
    }
  }

  /// Obtener asociaciones de un sponsor especÃ­fico
  Future<List<GameSponsorAssociation>> getAssociationsBySponsor(String sponsorId) async {
    if (!_checkAuthAndPermissions(requireAdmin: false)) {
      return [];
    }

    try {
      debugPrint('ðŸ“¥ GameSponsorProvider: Obteniendo asociaciones del sponsor $sponsorId...');

      final associations = await GameSponsorApiService.getAssociationsBySponsor(sponsorId, _token!);

      debugPrint('âœ… GameSponsorProvider: ${associations.length} asociaciones encontradas para sponsor');
      return associations;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('âŒ GameSponsorProvider Error getting associations by sponsor: $_errorMessage');
      return [];
    }
  }

  /// âœ… NUEVO: Desbloquear pista usando sponsor
  Future<bool> unlockClueUsingSponsor(String gameId, String sponsorId, String playerId) async {
    if (!_checkAuthAndPermissions(requireAdmin: false)) {
      return false;
    }

    try {
      debugPrint('ðŸ”“ GameSponsorProvider: Desbloqueando pista usando sponsor $sponsorId...');

      final success = await GameSponsorApiService.unlockClueUsingSponsor(gameId, sponsorId, playerId, _token!);

      if (success) {
        // Actualizar cache local incrementando totalUnlocks
        if (_gameAssociations[gameId] != null) {
          final associations = _gameAssociations[gameId]!;
          final index = associations.indexWhere((a) => a.sponsorId == sponsorId);
          if (index != -1) {
            final association = associations[index];
            final updatedUnlocks = List<UnlockRecord>.from(association.unlockedFor);
            updatedUnlocks.add(UnlockRecord(playerId: playerId, unlockedAt: DateTime.now()));

            associations[index] = association.copyWith(
              totalUnlocks: association.totalUnlocks + 1,
              unlockedFor: updatedUnlocks,
            );
            notifyListeners();
          }
        }

        debugPrint('âœ… GameSponsorProvider: Desbloqueo registrado exitosamente');
        return true;
      }

      return false;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('âŒ GameSponsorProvider Error unlocking clue: $_errorMessage');
      return false;
    }
  }

  /// âœ… DEPRECATED: Registrar desbloqueo de sponsor por jugador (usar unlockClueUsingSponsor)
  @deprecated
  Future<bool> recordSponsorUnlock(String associationId, String playerId) async {
    _errorMessage = 'MÃ©todo obsoleto. Usa unlockClueUsingSponsor(gameId, sponsorId, playerId)';
    notifyListeners();
    return false;
  }

  /// Getter para todas las asociaciones
  List<GameSponsorAssociation> get allAssociations => _allAssociations;

  /// Obtener estadÃ­sticas de un juego desde cache
  Map<String, dynamic>? getGameStats(String gameId) {
    return _gameStatsCache[gameId];
  }

  /// Limpiar cache de un juego especÃ­fico (ðŸ†• MEJORADO)
  void clearGameCache(String gameId) {
    _gameAssociations.remove(gameId);
    _availableSponsorsCache.remove(gameId);
    _collaborativeCluesCache.remove(gameId);
    _gameStatsCache.remove(gameId);
    // ðŸ†• NUEVO: Limpiar sponsors asociados al juego del cache global
    final associations = _gameAssociations[gameId] ?? [];
    for (final association in associations) {
      _sponsorCache.remove(association.sponsorId);
    }
    notifyListeners();
    debugPrint('ðŸ§¹ GameSponsorProvider: Cache limpiado para juego $gameId');
  }


  Future<bool> assignSponsorToClue(String gameId, String clueId, AssignSponsorToClueRequest request) async {
    if (!_checkAuthAndPermissions()) {
      return false;
    }

    try {
      debugPrint('âž• GameSponsorProvider: Asignando sponsor a pista $clueId en juego $gameId...');
      _isCreating = true;
      _errorMessage = null;
      notifyListeners();

      await GameSponsorApiService.assignSponsorToClue(gameId, clueId, request, _token!);
      await loadGameAssociations(gameId);

      debugPrint('âœ… GameSponsorProvider: Sponsor asignado a pista exitosamente');
      return true;
    } catch (e) {
      // âœ… CORREGIDO: Usar solo _errorMessage y _cleanErrorMessage como el resto de mÃ©todos
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('âŒ GameSponsorProvider Error assigning sponsor to clue: $_errorMessage');
      return false;
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }






  /// Refrescar datos de un juego especÃ­fico
  Future<bool> refreshGameData(String gameId) async {
    debugPrint('ðŸ”„ GameSponsorProvider: Refrescando datos para juego $gameId...');
    clearGameCache(gameId);
    clearError();
    return await loadGameAssociations(gameId);
  }

  /// Limpiar mensajes de error para mostrar al usuario
  String _cleanErrorMessage(String error) {
    return error
        .replaceFirst('Exception: ', '')
        .replaceFirst('Network error: ', '')
        .replaceFirst('Exception: ', '');
  }

  /// Estado del usuario para debugging
  String get userStatus {
    if (_userProvider == null) return 'UserProvider no conectado';
    if (_token == null) return 'No hay token disponible';
    if (!_hasAdminPermissions) return 'Usuario sin permisos de admin';
    return 'Usuario autenticado con permisos de admin';
  }

  /// ðŸ†• Obtener estadÃ­sticas del cache
  Map<String, dynamic> getCacheStats() {
    return {
      'sponsors_cached': _sponsorCache.length,
      'games_with_associations': _gameAssociations.length,
      'available_sponsors_cached': _availableSponsorsCache.length,
      'collaborative_clues_cached': _collaborativeCluesCache.length,
    };
  }

  /// Obtener nÃºmero total de asociaciones de un juego
  int getGameAssociationsCount(String gameId) {
    return _gameAssociations[gameId]?.length ?? 0;
  }

  /// Obtener asociaciones activas de un juego
  List<GameSponsorAssociation> getActiveGameAssociations(String gameId) {
    return getGameAssociations(gameId).where((a) => a.isActive).toList();
  }

  /// Obtener asociaciones generales de un juego
  List<GameSponsorAssociation> getGeneralAssociations(String gameId) {
    return getGameAssociations(gameId).where((a) => a.isGeneralSponsorship).toList();
  }

  /// Obtener asociaciones de pistas especÃ­ficas de un juego
  List<GameSponsorAssociation> getClueAssociations(String gameId) {
    return getGameAssociations(gameId).where((a) => a.isClueSponsorship).toList();
  }

  /// Obtener asociaciÃ³n por ID
  GameSponsorAssociation? getAssociationById(String associationId) {
    for (final associations in _gameAssociations.values) {
      for (final association in associations) {
        if (association.id == associationId) {
          return association;
        }
      }
    }
    return null;
  }

  /// ✅ NUEVO: Actualizar asociación de sponsor (para asociar/desasociar pistas)
  Future<bool> updateAssociation(
      String gameId,
      String sponsorId,
      String? clueId, {
        SponsorshipType? sponsorshipType,
        double? sponsorshipAmount,
        String? sponsorshipDescription,
        bool? isActive,
      }) async {
    if (!_checkAuthAndPermissions()) {
      return false;
    }

    try {
      debugPrint('🔄 GameSponsorProvider: Actualizando asociación de sponsor $sponsorId en juego $gameId...');
      debugPrint('  - Nueva pista: ${clueId ?? "SPONSOR GENERAL"}');

      _isUpdating = true;
      _errorMessage = null;
      notifyListeners();

      // Crear request de actualización
      final updateRequest = UpdateGameSponsorAssociationRequest(
        clueId: clueId,
        sponsorshipType: sponsorshipType,
        sponsorshipAmount: sponsorshipAmount,
        sponsorshipDescription: sponsorshipDescription,
        isActive: isActive,
      );

      debugPrint('  - Update request: ${updateRequest.toJson()}');

      // Llamar al servicio API usando el método optimizado
      final updatedAssociation = await GameSponsorApiService.updateAssociation(
        gameId,
        sponsorId,
        updateRequest,
        token: _token!,
      );

      debugPrint('✅ GameSponsorProvider: Asociación actualizada exitosamente');

      // Actualizar el estado local
      await _updateLocalAssociation(gameId, updatedAssociation);

      // Limpiar cache relacionado
      _clearRelatedCache(gameId, sponsorId);

      return true;

    } catch (e) {
      debugPrint('❌ GameSponsorProvider Error updating association: $e');

      // Manejar errores específicos según el patrón del provider
      _errorMessage = _cleanErrorMessage(e.toString());
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  /// ✅ HELPER: Actualizar asociación en el estado local
  Future<void> _updateLocalAssociation(String gameId, GameSponsorAssociation updatedAssociation) async {
    try {
      // Actualizar en gameAssociations siguiendo el patrón existente
      if (_gameAssociations.containsKey(gameId)) {
        final associations = List<GameSponsorAssociation>.from(_gameAssociations[gameId]!);

        // Buscar y reemplazar la asociación existente
        final index = associations.indexWhere((a) => a.sponsorId == updatedAssociation.sponsorId);
        if (index != -1) {
          associations[index] = updatedAssociation;
          _gameAssociations[gameId] = associations;
          debugPrint('📱 GameSponsorProvider: Asociación actualizada en estado local');
        } else {
          // Si no existe, agregarla (caso edge)
          associations.add(updatedAssociation);
          _gameAssociations[gameId] = associations;
          debugPrint('📱 GameSponsorProvider: Nueva asociación agregada al estado local');
        }
      }

      // Notificar cambios siguiendo el patrón del provider
      notifyListeners();

    } catch (e) {
      debugPrint('⚠️ GameSponsorProvider Error updating local association: $e');
      // No relanzar el error, ya que la actualización remota fue exitosa
    }
  }

  /// ✅ HELPER: Limpiar cache relacionado siguiendo el patrón existente
  void _clearRelatedCache(String gameId, String sponsorId) {
    try {
      // Limpiar cache de sponsors siguiendo el patrón existente
      if (_sponsorCache.containsKey(sponsorId)) {
        final sponsorName = _sponsorCache[sponsorId]?.nombreEmpresa ?? sponsorId;
        debugPrint('🗑️ GameSponsorProvider: Limpiando cache de sponsor: $sponsorName');
        _sponsorCache.remove(sponsorId);
      }

      // Limpiar cache de sponsors disponibles para este juego
      _availableSponsorsCache.remove(gameId);

      // Limpiar cache de estadísticas si existe
      _gameStatsCache.remove(gameId);

      debugPrint('🗑️ GameSponsorProvider: Cache relacionado limpiado para juego $gameId');

    } catch (e) {
      debugPrint('⚠️ GameSponsorProvider Error clearing related cache: $e');
    }
  }

  /// ✅ NUEVO: Método de conveniencia para asociar pista a sponsor
  Future<bool> associateClueToSponsor(
      String gameId,
      String sponsorId,
      String clueId,
      ) async {
    debugPrint('🔗 GameSponsorProvider: Asociando pista $clueId a sponsor $sponsorId');
    return updateAssociation(gameId, sponsorId, clueId);
  }

  /// ✅ NUEVO: Método de conveniencia para desasociar pista de sponsor (convertir a general)
  Future<bool> dissociateClueFromSponsor(
      String gameId,
      String sponsorId,
      ) async {
    debugPrint('🔓 GameSponsorProvider: Convirtiendo sponsor $sponsorId a general');
    return updateAssociation(gameId, sponsorId, null); // null = sponsor general
  }

  /// ✅ NUEVO: Verificar si una pista está disponible para asociación
  Future<bool> isClueAvailableForAssociation(
      String gameId,
      String clueId,
      String currentSponsorId,
      ) async {
    try {
      debugPrint('🔍 GameSponsorProvider: Verificando disponibilidad de pista $clueId para sponsor $currentSponsorId');

      // Obtener todas las asociaciones del juego
      final associations = getGameAssociations(gameId);

      // Verificar si la pista ya está asociada a otro sponsor
      final conflictingAssociation = associations.where(
              (a) => a.clueId == clueId && a.sponsorId != currentSponsorId
      ).isNotEmpty;

      final isAvailable = !conflictingAssociation;

      debugPrint('🔍 GameSponsorProvider: Pista $clueId ${isAvailable ? "DISPONIBLE" : "NO DISPONIBLE"} para sponsor $currentSponsorId');

      return isAvailable;

    } catch (e) {
      debugPrint('❌ GameSponsorProvider Error checking clue availability: $e');
      return false; // En caso de error, asumir que no está disponible por seguridad
    }
  }

  /// ✅ NUEVO: Obtener información de la asociación actual de un sponsor
  GameSponsorAssociation? getCurrentAssociation(String gameId, String sponsorId) {
    try {
      final associations = getGameAssociations(gameId);
      final association = associations.where((a) => a.sponsorId == sponsorId).firstOrNull;

      if (association != null) {
        debugPrint('📋 GameSponsorProvider: Asociación actual encontrada para sponsor $sponsorId');
      } else {
        debugPrint('📋 GameSponsorProvider: No se encontró asociación para sponsor $sponsorId');
      }

      return association;
    } catch (e) {
      debugPrint('❌ GameSponsorProvider Error getting current association: $e');
      return null;
    }
  }

  /// ✅ NUEVO: Obtener pistas asociadas a sponsors en un juego
  List<String> getAssociatedClueIds(String gameId) {
    try {
      final associations = getGameAssociations(gameId);
      final clueIds = associations
          .where((a) => a.clueId != null && a.clueId!.isNotEmpty)
          .map((a) => a.clueId!)
          .toList();

      debugPrint('📋 GameSponsorProvider: ${clueIds.length} pistas asociadas en juego $gameId');
      return clueIds;
    } catch (e) {
      debugPrint('❌ GameSponsorProvider Error getting associated clue IDs: $e');
      return [];
    }
  }

  /// ✅ NUEVO: Verificar si un sponsor es general o de pista específica
  bool isSponsorGeneral(String gameId, String sponsorId) {
    try {
      final association = getCurrentAssociation(gameId, sponsorId);
      final isGeneral = association?.isGeneralSponsorship ?? true;

      debugPrint('📋 GameSponsorProvider: Sponsor $sponsorId es ${isGeneral ? "GENERAL" : "ESPECÍFICO"}');
      return isGeneral;
    } catch (e) {
      debugPrint('❌ GameSponsorProvider Error checking if sponsor is general: $e');
      return true; // Default a general en caso de error
    }
  }

  /// ✅ NUEVO: Obtener pistas disponibles para asociación (excluyendo colaborativas y ya asociadas)
  Future<List<Clue>> getAvailableCluesForAssociation(
      String gameId,
      String currentSponsorId,
      List<Clue> allGameClues,
      ) async {
    try {
      debugPrint('🔍 GameSponsorProvider: Filtrando pistas disponibles para asociación...');

      // Obtener IDs de pistas ya asociadas (excluyendo la del sponsor actual)
      final associations = getGameAssociations(gameId);
      final associatedClueIds = associations
          .where((a) => a.clueId != null && a.sponsorId != currentSponsorId)
          .map((a) => a.clueId!)
          .toSet();

      // Filtrar pistas disponibles
      final availableClues = allGameClues.where((clue) {
        // Excluir pistas colaborativas si tienen ese campo
        final isCollaborative = clue.isCollaborative ?? false;
        if (isCollaborative) {
          debugPrint('  ❌ Pista ${clue.title} excluida: es colaborativa');
          return false;
        }

        // Excluir pistas ya asociadas a otros sponsors
        if (clue.id != null && associatedClueIds.contains(clue.id)) {
          debugPrint('  ❌ Pista ${clue.title} excluida: ya asociada a otro sponsor');
          return false;
        }

        debugPrint('  ✅ Pista ${clue.title} disponible');
        return true;
      }).toList();

      // Ordenar por order
      availableClues.sort((a, b) => (a.order ?? 0).compareTo(b.order ?? 0));

      debugPrint('✅ GameSponsorProvider: ${availableClues.length}/${allGameClues.length} pistas disponibles');
      return availableClues;

    } catch (e) {
      debugPrint('❌ GameSponsorProvider Error filtering available clues: $e');
      return [];
    }
  }
}