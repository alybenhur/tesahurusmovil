// lib/features/game/presentation/providers/game_providers.dart

import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import '../../../../shared/models/clue_models.dart' hide ApiResponse;
import '../../../../shared/models/game_models.dart';
import '../../../../shared/services/game_api_service.dart';
import '../../../../shared/models/api_response.dart';
import '../../../../shared/services/clue_api_service.dart';
import '../../../auth/presentation/providers/user_provider.dart';

// Estados posibles para los juegos
enum GamesStatus { initial, loading, loaded, error }

// Provider principal para gestionar el estado de los juegos
class GamesProvider with ChangeNotifier {
  // ✅ NUEVO: Inyección de UserProvider
  final UserProvider _userProvider;

  GamesProvider(this._userProvider);

  Game? _currentGame;
  Game? get currentGame => _currentGame;

  // Estado privado
  List<Game> _games = [];
  GamesStatus _status = GamesStatus.initial;
  String? _errorMessage;

  final ClueApiService _clueApiService = ClueApiService();
  List<Clue> _allClues = [];
  List<Game> _activeGames = [];
  final Set<String> _loadedClueGames = {};

  // Getters públicos
  List<Game> get games => List.unmodifiable(_games);
  GamesStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == GamesStatus.loading;
  bool get hasError => _status == GamesStatus.error;
  bool get hasData => _status == GamesStatus.loaded;

  // Getters calculados
  List<Game> get waitingGames => _games.where((game) => game.isWaiting).toList();
  List<Game> get activeGames => _games.where((game) => game.isActive).toList();
  List<Game> get completedGames => _games.where((game) => game.isCompleted).toList();
  List<Game> get cancelledGames => _games.where((game) => game.isCancelled).toList();
  List<Game> get joinableGames => _games.where((game) => game.canJoin).toList();
  List<Game> get startableGames => _games.where((game) => game.canStart).toList();

  Map<String, int> get gameStats => {
    'total': _games.length,
    'waiting': waitingGames.length,
    'active': activeGames.length,
    'completed': completedGames.length,
    'cancelled': cancelledGames.length,
    'joinable': joinableGames.length,
  };

  // ✅ NUEVO: Helper para obtener token con validación
  String? get _token {
    if (!_userProvider.isAuthenticated) {
      _setError('Usuario no autenticado. Inicia sesión nuevamente.');
      return null;
    }
    return _userProvider.token;
  }

  // ✅ NUEVO: Verificar autenticación antes de operaciones
  bool _checkAuthentication() {
    if (!_userProvider.isAuthenticated) {
      _setError('Usuario no autenticado. Inicia sesión nuevamente.');
      return false;
    }
    return true;
  }

  List<Clue> _parseCluesList(dynamic response) {
    try {
      if (response == null) {
        print('⚠️ Clues response is null');
        return [];
      }

      List<dynamic> cluesJson;

      if (response is String) {
        print('🔄 Parsing clues string response as JSON');
        final parsed = json.decode(response);
        if (parsed is List) {
          cluesJson = parsed;
        } else if (parsed is Map && parsed['clues'] is List) {
          cluesJson = parsed['clues'];
        } else if (parsed is Map && parsed['data'] is List) {
          cluesJson = parsed['data'];
        } else {
          throw Exception('Formato de respuesta de pistas inesperado');
        }
      } else if (response is List) {
        cluesJson = response;
      } else if (response is Map) {
        if (response['clues'] is List) {
          cluesJson = response['clues'];
        } else if (response['data'] is List) {
          cluesJson = response['data'];
        } else {
          throw Exception('Formato de respuesta de pistas no válido');
        }
      } else {
        throw Exception('Formato de respuesta no soportado: ${response.runtimeType}');
      }

      print('📝 Parsing ${cluesJson.length} clues from response');

      return cluesJson.map((clueJson) {
        try {
          if (clueJson is Clue) {
            print('✅ Using existing Clue object: ${clueJson.title}');
            return clueJson;
          }
          if (clueJson is String) {
            clueJson = json.decode(clueJson);
          }
          if (clueJson is! Map<String, dynamic>) {
            clueJson = Map<String, dynamic>.from(clueJson);
          }
          return Clue.fromJson(clueJson);
        } catch (e) {
          print('❌ Error parsing individual clue: $e');
          print('📄 Clue JSON: $clueJson');
          rethrow;
        }
      }).toList();
    } catch (e) {
      print('❌ Error in _parseCluesList: $e');
      print('📄 Full response: $response');
      rethrow;
    }
  }

  Game _parseGame(dynamic response) {
    try {
      if (response == null) {
        throw Exception('Game response is null');
      }

      Map<String, dynamic> gameJson;

      if (response is String) {
        print('🔄 Parsing game string response as JSON');
        gameJson = json.decode(response);
      } else if (response is Map<String, dynamic>) {
        gameJson = response;
      } else if (response is Map) {
        gameJson = Map<String, dynamic>.from(response);
      } else {
        throw Exception('Formato de respuesta de juego no soportado: ${response.runtimeType}');
      }

      print('🎮 Parsing game: ${gameJson['name'] ?? 'Unknown'}');

      return Game.fromJson(gameJson);
    } catch (e) {
      print('❌ Error in _parseGame: $e');
      print('📄 Game response: $response');
      rethrow;
    }
  }

  // ✅ MODIFICADO: Obtener juegos por jugador - Con token
  Future<void> fetchGamesByPlayer(String playerId) async {
    if (!_checkAuthentication()) return;

    _setLoading();
    try {
      print('🔍 Obteniendo juegos para el jugador: $playerId desde el backend');
      final response = await GameApiService.getGamesByPlayerId(playerId, _token!);

      if (response.success && response.data != null) {
        _games = response.data!;
        _allClues.removeWhere((clue) => !_games.any((game) => game.safeClues.contains(clue.id)));
        _loadedClueGames.clear();

        for (final game in _games) {
          for (final clue in game.discoveredClues) {
            final existingIndex = _allClues.indexWhere((c) => c.id == clue.id);
            if (existingIndex != -1) {
              _allClues[existingIndex] = clue;
            } else {
              _allClues.add(clue);
            }
          }
        }
        print('✅ ${_games.length} juegos cargados exitosamente para el jugador $playerId');
        print('✅ ${_allClues.length} pistas descubiertas cargadas');
        _setLoaded();
      } else {
        print('❌ Error en respuesta: ${response.message}');
        _setError(response.message ?? 'Error al cargar juegos del jugador');
      }
    } catch (e) {
      print('❌ Excepción en fetchGamesByPlayer: $e');
      _setError('Error de conexión: ${e.toString()}');
    }
  }

  // ✅ MODIFICADO: Cargar juegos por rol - Con token
  Future<void> loadGamesByUserRole(String userRole) async {
    if (!_checkAuthentication()) return;

    _setLoading();
    try {
      print('🔄 Cargando juegos para rol: $userRole');

      if (userRole.toLowerCase() == 'admin') {
        await loadGames();
        print('✅ Juegos de admin cargados: ${_games.length}');
      } else if (userRole.toLowerCase() == 'player') {
        await loadPlayerGames();
        print('✅ Juegos de player cargados: ${_games.length}');
      } else {
        await loadAvailableGames();
        print('⚠️ Rol desconocido, cargando juegos disponibles: ${_games.length}');
      }
    } catch (e) {
      print('❌ Error cargando juegos por rol: $e');
      _setError('Error al cargar juegos: $e');
    }
  }

  // ✅ MODIFICADO: Cargar juegos de jugador - Con token
  Future<void> loadPlayerGames() async {
    if (!_checkAuthentication()) return;

    _setLoading();
    try {
      print('🎮 Cargando juegos para jugador...');

      final response = await GameApiService.getActiveGames(_token!);

      if (response.success && response.data != null) {
        _games = response.data!;
        print('✅ ${_games.length} juegos activos cargados para player');

        for (final game in _games) {
          print('  - ${game.name} (${game.status}) - ${game.playerIds.length}/${game.maxPlayers} jugadores');
        }

        _setLoaded();
      } else {
        print('❌ Error en respuesta: ${response.message}');
        _setError(response.message ?? 'Error al cargar juegos disponibles');
      }
    } catch (e) {
      print('❌ Excepción en loadPlayerGames: $e');
      _setError('Error de conexión: $e');
    }
  }

  // ✅ MODIFICADO: Gestionar juego específico - Con token
  Future<void> manageGame(String gameId) async {
    if (!_checkAuthentication()) return;

    try {
      _setLoading();

      print('⚙️ Iniciando gestión del juego: $gameId');

      final gameResponse = await GameApiService.getGame(gameId, _token!);

      if (gameResponse.success && gameResponse.data != null) {
        _currentGame = _parseGame(gameResponse.data);
        print('✅ Juego cargado: ${_currentGame?.name}');

        await loadCluesForGame(gameId);

        _setLoaded();
        print('✅ Gestión del juego lista');
      } else {
        _setError(gameResponse.message ?? 'Error al cargar el juego');
      }
    } catch (e) {
      print('❌ Error en gestión del juego: $e');
      _setError('Error al cargar la gestión del juego: ${e.toString()}');
    }
  }

  // ✅ MODIFICADO: Cargar pistas para juego - Con token
  Future<List<Clue>> loadCluesForGame(String gameId) async {
    if (!_checkAuthentication()) return [];

    if (_loadedClueGames.contains(gameId) && areCluesLoadedForGame(gameId)) {
      print('✅ Pistas para el juego $gameId ya están cargadas');
      return getCluesForGame(gameId);
    }

    try {
      print('🔍 Cargando pistas para el juego: $gameId');
      final response = await ClueApiService.getGameClues(gameId, token: _token!);

      if (response.success && response.data != null) {
        final gameClues = response.data!;
        print('✅ ${gameClues.length} pistas cargadas exitosamente');
        for (final clue in gameClues) {
          print('  - ${clue.title} (${clue.idPista}) - ${clue.status.name}');
        }

        for (Clue clue in gameClues) {
          final existingIndex = _allClues.indexWhere((c) => c.id == clue.id);
          if (existingIndex != -1) {
            _allClues[existingIndex] = clue;
          } else {
            _allClues.add(clue);
          }
        }

        _loadedClueGames.add(gameId);

        if (gameClues.isNotEmpty) {
          notifyListeners();
        }
        return gameClues;
      } else {
        print('❌ Error loading clues for game $gameId: ${response.message}');
        return <Clue>[];
      }
    } catch (e) {
      print('❌ Error loading clues for game $gameId: $e');
      return <Clue>[];
    }
  }

  // ✅ MODIFICADO: Cargar todas las pistas - Con token
  Future<void> loadClues() async {
    if (!_checkAuthentication()) return;

    try {
      _allClues.clear();

      for (final game in _games) {
        if (game.id != null && game.safeClues.isNotEmpty) {
          print('Loading clues for game: ${game.name} (${game.safeClues.length} pistas)');

          final response = await ClueApiService.getGameClues(game.id!, token: _token!);
          if (response.success && response.data != null) {
            final gameClues = _parseCluesList(response.data);
            _allClues.addAll(gameClues);
            print('Loaded ${gameClues.length} clues for game ${game.id}');
          } else {
            print('Error loading clues for game ${game.id}: ${response.message}');
          }
        }
      }

      print('Total clues loaded: ${_allClues.length}');
      notifyListeners();
    } catch (e) {
      print('Error loading clues: $e');
      _allClues = [];
      notifyListeners();
    }
  }

  List<Clue> getVisibleCluesForGame(String gameId) {
    try {
      return _allClues
          .where((clue) =>
      clue.gameId == gameId &&
          (clue.status == ClueStatus.discovered || clue.status == ClueStatus.revealed))
          .toList();
    } catch (e) {
      print('❌ Error getting visible clues for game $gameId: $e');
      return [];
    }
  }
/*
  // ✅ MODIFICADO: Descubrir pista - Con token
  Future<bool> discoverClue(String gameId, String clueId, String playerId) async {
    if (!_checkAuthentication()) return false;

    try {
      final request = DiscoverClueRequest(
        gameId: gameId,
        clueId: clueId,
        playerId: playerId,
      );

      final response = await ClueApiService.discoverClue(request, token: _token!);

      if (response.success && response.data != null) {
        final clueIndex = _allClues.indexWhere((c) => c.id == clueId);
        if (clueIndex != -1) {
          _allClues[clueIndex] = response.data!;
        }

        await loadGameById(gameId);
        notifyListeners();
        return true;
      } else {
        _setError(response.message ?? 'Error discovering clue');
        return false;
      }
    } catch (e) {
      _setError('Error discovering clue: ${e.toString()}');
      return false;
    }
  }
*/

  /// ✅ MODIFICADO: Cargar todos los juegos - Con token
  Future<void> loadGames({String? status, String? adminId}) async {
    if (!_checkAuthentication()) return;

    _setLoading();
    try {
      final response = await GameApiService.getAllGames(
        status: status,
        adminId: adminId,
        token: _token!,
      );

      if (response.success) {
        _games = response.data ?? [];
        _setLoaded();
      } else {
        _setError(response.message ?? 'Error loading games');
      }
    } catch (e) {
      _setError('Error loading games: ${e.toString()}');
    }
  }

  /// ✅ MODIFICADO: Cargar juegos disponibles - Con token
  Future<void> loadAvailableGames() async {
    if (!_checkAuthentication()) return;

    _setLoading();
    try {
      final response = await GameApiService.getAvailableGames(_token!);

      if (response.success) {
        _games = response.data ?? [];
        _setLoaded();
      } else {
        _setError(response.message ?? 'Error loading available games');
      }
    } catch (e) {
      _setError('Error loading available games: ${e.toString()}');
    }
  }

  /// ✅ MODIFICADO: Crear juego - Con token
  Future<bool> createGame(CreateGameRequest request) async {
    if (!_checkAuthentication()) return false;

    _setLoading();
    try {
      final response = await GameApiService.createGame(request, _token!);

      if (response.success) {
        await loadGames();
        return true;
      } else {
        _setError(response.message ?? 'Error creating game');
        return false;
      }
    } catch (e) {
      _setError('Error creating game: ${e.toString()}');
      return false;
    }
  }

  /// ✅ MODIFICADO: Actualizar juego - Con token
  Future<bool> updateGame(String gameId, UpdateGameRequest request) async {
    if (!_checkAuthentication()) return false;

    try {
      final response = await GameApiService.updateGame(gameId, request, _token!);

      if (response.success) {
        await loadGames();
        return true;
      } else {
        _setError(response.message ?? 'Error updating game');
        return false;
      }
    } catch (e) {
      _setError('Error updating game: ${e.toString()}');
      return false;
    }
  }

  /// ✅ MODIFICADO: Eliminar juego - Con token
  Future<bool> deleteGame(String gameId, String adminId) async {
    if (!_checkAuthentication()) return false;

    try {
      final response = await GameApiService.deleteGame(gameId, adminId, _token!);

      if (response.success) {
        _games.removeWhere((game) => game.id == gameId);
        notifyListeners();
        return true;
      } else {
        _setError(response.message ?? 'Error deleting game');
        return false;
      }
    } catch (e) {
      _setError('Error deleting game: ${e.toString()}');
      return false;
    }
  }

  /// ✅ MODIFICADO: Iniciar juego - Con token
  Future<bool> startGame(String gameId, String adminId) async {
    if (!_checkAuthentication()) return false;

    try {
      final response = await GameApiService.startGame(gameId, adminId, _token!);

      if (response.success) {
        final index = _games.indexWhere((g) => g.id == gameId);
        if (index != -1 && response.data != null) {
          _games[index] = response.data!;
          notifyListeners();
        }
        return true;
      } else {
        _setError(response.message ?? 'Error starting game');
        return false;
      }
    } catch (e) {
      _setError('Error starting game: ${e.toString()}');
      return false;
    }
  }

  void updateClue(Clue clue) {
    final clueIndex = _allClues.indexWhere((c) => c.id == clue.id);
    if (clueIndex != -1) {
      _allClues[clueIndex] = clue;
    } else {
      _allClues.add(clue);
    }
    notifyListeners();
  }

  /// ✅ MODIFICADO: Unirse a juego - Con token
  Future<ApiResponse<Game>> joinGame(String gameId, JoinGameRequest request) async {
    if (!_checkAuthentication()) {
      return ApiResponse<Game>(
        success: false,
        message: 'Usuario no autenticado',
      );
    }

    try {
      final response = await GameApiService.joinGame(gameId, request, _token!);

      if (response.success && response.data != null) {
        final index = _games.indexWhere((g) => g.id == gameId);
        if (index != -1) {
          _games[index] = response.data!;
        } else {
          _games.add(response.data!);
        }

        if (response.firstClue != null) {
          updateClue(response.firstClue!);
        }

        notifyListeners();
        return response;
      } else {
        _setError(response.message ?? 'Error joining game');
        return ApiResponse<Game>(
          success: false,
          message: response.message ?? 'Error joining game',
        );
      }
    } catch (e) {
      _setError('Error joining game: ${e.toString()}');
      return ApiResponse<Game>(
        success: false,
        message: 'Error joining game: ${e.toString()}',
      );
    }
  }

  /// ✅ MODIFICADO: Abandonar juego - Con token
  Future<bool> leaveGame(String gameId, String playerId) async {
    if (!_checkAuthentication()) return false;

    try {
      final response = await GameApiService.leaveGame(gameId, playerId, _token!);

      if (response.success) {
        final index = _games.indexWhere((g) => g.id == gameId);
        if (index != -1 && response.data != null) {
          _games[index] = response.data!;
          notifyListeners();
        }
        return true;
      } else {
        _setError(response.message ?? 'Error leaving game');
        return false;
      }
    } catch (e) {
      _setError('Error leaving game: ${e.toString()}');
      return false;
    }
  }

  Game? getGameById(String gameId) {
    try {
      return _games.firstWhere((game) => game.id == gameId);
    } catch (e) {
      return null;
    }
  }

  /// ✅ MODIFICADO: Cargar juego por ID - Con token
  Future<Game?> loadGameById(String gameId) async {
    if (!_checkAuthentication()) return null;

    try {
      final response = await GameApiService.getGame(gameId, _token!);

      if (response.success && response.data != null) {
        final game = _parseGame(response.data);

        final index = _games.indexWhere((g) => g.id == gameId);
        if (index != -1) {
          _games[index] = game;
          notifyListeners();
        }
        return game;
      } else {
        _setError(response.message ?? 'Error loading game');
        return null;
      }
    } catch (e) {
      _setError('Error loading game: ${e.toString()}');
      return null;
    }
  }

  /// ✅ MODIFICADO: Obtener estadísticas - Con token
  Future<GameStats?> getGameStats(String gameId) async {
    if (!_checkAuthentication()) return null;

    try {
      final response = await GameApiService.getGameStats(gameId, _token!);

      if (response.success) {
        return response.data;
      } else {
        _setError(response.message ?? 'Error loading game stats');
        return null;
      }
    } catch (e) {
      _setError('Error loading game stats: ${e.toString()}');
      return null;
    }
  }

  Clue createEmptyClue(String id) {
    return Clue(
      id: id,
      gameId: '',
      title: 'Pista no encontrada',
      description: 'Esta pista no se pudo cargar. ID: $id',
      idPista: 'UNKNOWN_$id',
      order: 0,
      status: ClueStatus.hidden,
      type: ClueType.qr,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  bool areCluesLoadedForGame(String gameId) {
    try {
      final game = _games.firstWhere((g) => g.id == gameId);

      if (game.safeClues.isEmpty) {
        return true;
      }

      for (String clueId in game.safeClues) {
        final hasClue = _allClues.any((clue) => clue.id == clueId);
        if (!hasClue) {
          return false;
        }
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  List<Clue> getCluesForGame(String gameId) {
    try {
      final game = _games.firstWhere((g) => g.id == gameId);

      if (game.safeClues.isEmpty) {
        return <Clue>[];
      }

      final List<Clue> gameClues = [];

      for (String clueId in game.safeClues) {
        try {
          final clue = _allClues.firstWhere(
                (clue) => clue.id == clueId,
            orElse: () => createEmptyClue(clueId),
          );
          gameClues.add(clue);
        } catch (e) {
          print('Error finding clue $clueId: $e');
          gameClues.add(createEmptyClue(clueId));
        }
      }

      return gameClues;
    } catch (e) {
      print('Error getting clues for game $gameId: $e');
      return <Clue>[];
    }
  }

  List<Game> getGamesByStatus(GameStatus status) {
    return _games.where((game) => game.status == status).toList();
  }

  List<Game> getGamesByAdmin(String adminId) {
    return _games.where((game) => game.adminId == adminId).toList();
  }

  List<Game> getGamesByPlayer(String playerId) {
    return _games.where((game) => game.playerIds.contains(playerId)).toList();
  }

  void clearCurrentGame() {
    _currentGame = null;
    _allClues.clear();
    clearError();
    notifyListeners();
  }

  void clearError() {
    if (_status == GamesStatus.error) {
      _errorMessage = null;
      _status = GamesStatus.initial;
      notifyListeners();
    }
  }

  void _setLoading() {
    _status = GamesStatus.loading;
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoaded() {
    _status = GamesStatus.loaded;
    _errorMessage = null;
    notifyListeners();
  }

  void _setError(String message) {
    _status = GamesStatus.error;
    _errorMessage = message;
    notifyListeners();
  }
}

// ✅ MODIFICADO: GameProvider con inyección de UserProvider
class GameProvider with ChangeNotifier {
  final UserProvider _userProvider;

  GameProvider(this._userProvider);

  Game? _game;
  bool _isLoading = false;
  String? _errorMessage;

  Game? get game => _game;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String? get _token => _userProvider.token;

  bool _checkAuthentication() {
    if (!_userProvider.isAuthenticated) {
      _errorMessage = 'Usuario no autenticado. Inicia sesión nuevamente.';
      notifyListeners();
      return false;
    }
    return true;
  }

  void setCurrentGame(Game game) {
    _game = game;
    notifyListeners();
  }

  // ✅ MODIFICADO: Cargar juego - Con token
  Future<void> loadGame(String gameId) async {
    if (!_checkAuthentication()) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await GameApiService.getGame(gameId, _token!);

      if (response.success) {
        _game = response.data;
      } else {
        _errorMessage = response.message ?? 'Error loading game';
      }
    } catch (e) {
      _errorMessage = 'Error loading game: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ MODIFICADO: Cargar estadísticas - Con token
  Future<GameStats?> loadGameStats(String gameId) async {
    if (!_checkAuthentication()) return null;

    try {
      final response = await GameApiService.getGameStats(gameId, _token!);

      if (response.success) {
        return response.data;
      } else {
        _errorMessage = response.message ?? 'Error loading game stats';
        notifyListeners();
        return null;
      }
    } catch (e) {
      _errorMessage = 'Error loading game stats: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  void setGame(Game game) {
    _game = game;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

// ✅ MODIFICADO: ActiveGamesProvider con inyección de UserProvider
class ActiveGamesProvider with ChangeNotifier {
  final UserProvider _userProvider;

  ActiveGamesProvider(this._userProvider);

  List<Game> _activeGames = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Game> get activeGames => _activeGames;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get totalActiveGames => _activeGames.length;

  List<Game> get joinableGames => _activeGames.where((game) =>
  game.isActive && game.availableSlots > 0
  ).toList();

  String? get _token => _userProvider.token;

  bool _checkAuthentication() {
    if (!_userProvider.isAuthenticated) {
      _errorMessage = 'Usuario no autenticado. Inicia sesión nuevamente.';
      notifyListeners();
      return false;
    }
    return true;
  }

  // ✅ MODIFICADO: Cargar juegos activos - Con token
  Future<void> loadActiveGames() async {
    if (!_checkAuthentication()) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      print('🔄 Cargando juegos activos...');

      final response = await GameApiService.getActiveGames(_token!);

      if (response.success && response.data != null) {
        _activeGames = response.data!;
        _errorMessage = null;
        print('✅ ${_activeGames.length} juegos activos cargados');
      } else {
        _errorMessage = response.message ?? 'Error al cargar juegos activos';
        _activeGames = [];
        print('❌ Error: $_errorMessage');
      }
    } catch (e) {
      _errorMessage = 'Error al cargar juegos: $e';
      _activeGames = [];
      print('❌ Excepción: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> refreshActiveGames() async {
    await loadActiveGames();
  }

  Game? getGameById(String gameId) {
    try {
      return _activeGames.firstWhere((game) => game.id == gameId);
    } catch (e) {
      return null;
    }
  }
}