// lib/features/auth/presentation/providers/user_provider.dart

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../shared/models/user_models.dart';
import '../../../../shared/services/auth_api_service.dart' as AuthAPI;

class UserProvider with ChangeNotifier {
  User? _currentUser;
  String? _token;
  String? _refreshToken;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isInitializing = false;

  // ✅ Getters existentes mantenidos
  User? get currentUser => _currentUser;
  String? get token => _token;
  String? get refreshToken => _refreshToken;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null && _token != null;

  // ✅ Getters actualizados para usar UserRole
  bool get isAdmin => _currentUser?.role == UserRole.admin;
  bool get isPlayer => _currentUser?.role == UserRole.player;
  bool get isModerator => _currentUser?.role == UserRole.moderator;
  bool get canCreateGames => _currentUser?.canCreateGames ?? false;
  bool get canModerateGames => _currentUser?.canModerateGames ?? false;

  String? get currentUserId => _currentUser?.id;
  String? get currentUserName => _currentUser?.name;
  UserRole? get currentUserRole => _currentUser?.role;

  // ✅ CORREGIDO: Login usando métodos estáticos correctos
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      print('🔐 Iniciando login para: $email');

      // ✅ USAR MÉTODOS ESTÁTICOS CORRECTOS
      final loginRequest = LoginRequest(email: email, password: password);
      final authResponse = await AuthAPI.AuthApiService.login(loginRequest);

      // ✅ USAR DATOS REALES DEL BACKEND
      _currentUser = authResponse.user;
      _token = authResponse.token;
      _refreshToken = authResponse.refreshToken ?? authResponse.token;
      _errorMessage = null;

      print('✅ Login exitoso:');
      print('  ID: ${_currentUser?.id}');
      print('  Nombre: ${_currentUser?.name}');
      print('  Email: ${_currentUser?.email}');
      print('  Rol: ${_currentUser?.role}');

      await _saveUserToStorage();
      _setLoading(false);
      return true;

    } catch (e) {
      print('❌ Error en login: $e');
      _setError('Error al iniciar sesión: ${e.toString()}');
      return false;
    }
  }

  // ✅ CORREGIDO: Registro usando métodos estáticos correctos
  Future<bool> register(String name, String email, String password, {UserRole role = UserRole.player}) async {
    _setLoading(true);
    _clearError();

    try {
      print('📝 Registrando usuario: $email');

      // ✅ USAR CreateUserRequest de user_models.dart
      final registerRequest = CreateUserRequest(
        name: name,
        email: email,
        password: password,
        role: role,
      );

      final authResponse = await AuthAPI.AuthApiService.register(registerRequest);

      // ✅ USAR DATOS REALES DEL BACKEND
      _currentUser = authResponse.user;
      _token = authResponse.token;
      _refreshToken = authResponse.refreshToken ?? authResponse.token;
      _errorMessage = null;

      print('✅ Registro exitoso:');
      print('  ID: ${_currentUser?.id}');
      print('  Nombre: ${_currentUser?.name}');
      print('  Email: ${_currentUser?.email}');
      print('  Rol: ${_currentUser?.role}');

      await _saveUserToStorage();
      _setLoading(false);
      return true;

    } catch (e) {
      print('❌ Error en registro: $e');
      _setError('Error al registrar usuario: ${e.toString()}');
      return false;
    }
  }

  // ✅ CORREGIDO: Inicialización
  Future<void> initialize() async {
    if (_isInitializing) return;
    _isInitializing = true;

    try {
      await _loadUserFromStorage();

      // ✅ Validar token con el servidor si existe
      if (_token != null && _currentUser != null) {
        await _validateTokenWithServer();
      }
    } catch (e) {
      print('❌ Error inicializando usuario: $e');
      await _clearUserFromStorage();
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  // ✅ CORREGIDO: Validar token con servidor usando método estático
  Future<void> _validateTokenWithServer() async {
    if (_token == null || _currentUser == null) return;

    try {
      // ✅ USAR MÉTODO ESTÁTICO CORRECTO
      final user = await AuthAPI.AuthApiService.getCurrentUser(_token!);
      _currentUser = user;
      print('✅ Token válido para usuario: ${_currentUser?.name}');
    } catch (e) {
      print('⚠️ Error validando token, cerrando sesión: $e');
      await logout();
    }
  }

  // ✅ CORREGIDO: Logout usando método estático
  Future<void> logout() async {
    print('🚪 Cerrando sesión para: ${_currentUser?.name}');

    if (_token != null) {
      try {
        // ✅ USAR MÉTODO ESTÁTICO CORRECTO
        await AuthAPI.AuthApiService.logout(_token!);
        print('✅ Logout en servidor exitoso');
      } catch (e) {
        print('⚠️ Error en logout API: $e');
        // Continuar con logout local aunque falle la API
      }
    }

    _currentUser = null;
    _token = null;
    _refreshToken = null;
    _errorMessage = null;

    await _clearUserFromStorage();
    notifyListeners();
    print('✅ Sesión cerrada correctamente');
  }

  // ✅ CORREGIDO: Actualización de perfil (temporal hasta implementar endpoint)
  Future<bool> updateUserProfile(String name, {String? email}) async {
    if (_currentUser == null || _token == null) {
      _setError('No hay usuario logueado');
      return false;
    }

    _setLoading(true);
    try {
      print('🔄 Actualizando perfil para: ${_currentUser?.name}');

      // ✅ TODO: Implementar endpoint de actualización en backend
      // const endpoint = '$baseUrl/users/profile';
      // final response = await http.put(endpoint, headers: authHeaders, body: data);

      // Temporal: actualizar localmente hasta tener API
      _currentUser = _currentUser!.copyWith(
        name: name,
        email: email ?? _currentUser!.email,
      );

      await _saveUserToStorage();
      _setLoading(false);
      notifyListeners();

      print('✅ Perfil actualizado localmente: ${_currentUser?.name}');
      return true;
    } catch (e) {
      print('❌ Error actualizando perfil: $e');
      _setError('Error al actualizar perfil: ${e.toString()}');
      return false;
    }
  }

  // ✅ NUEVO: Agregar pista descubierta
  Future<void> addDiscoveredClue(String clueId, {int points = 0}) async {
    if (_currentUser == null) return;

    try {
      if (!_currentUser!.discoveredClues.contains(clueId)) {
        final updatedClues = List<String>.from(_currentUser!.discoveredClues)..add(clueId);
        final updatedScore = _currentUser!.totalScore + points;

        _currentUser = _currentUser!.copyWith(
          discoveredClues: updatedClues,
          totalScore: updatedScore,
        );

        await _saveUserToStorage();
        notifyListeners();

        print('✅ Pista descubierta: $clueId (+$points puntos)');

        // ✅ TODO: Sincronizar con API cuando esté disponible
        // if (_token != null) {
        //   try {
        //     await AuthApiService.addDiscoveredClue(_token!, clueId, points);
        //   } catch (e) {
        //     print('⚠️ Error sincronizando pista con API: $e');
        //   }
        // }
      }
    } catch (e) {
      print('❌ Error agregando pista: $e');
    }
  }

  // ✅ CORREGIDO: Refrescar token usando método estático
  Future<bool> refreshTokenIfNeeded() async {
    if (_refreshToken == null || _currentUser == null) return false;

    try {
      print('🔄 Refrescando token...');

      // ✅ USAR MÉTODO ESTÁTICO CORRECTO
      final tokens = await AuthAPI.AuthApiService.refreshToken(_refreshToken!, _currentUser!.id);

      _token = tokens['accessToken'];
      _refreshToken = tokens['refreshToken'];

      await _saveUserToStorage();
      print('✅ Token refrescado exitosamente');
      return true;
    } catch (e) {
      print('❌ Error refrescando token: $e');
      await logout();
      return false;
    }
  }

  // ✅ Métodos de cambio de rol solo para admins
  void changeUserRole(UserRole newRole) {
    if (_currentUser != null && _currentUser!.role == UserRole.admin) {
      _currentUser = _currentUser!.copyWith(role: newRole);
      notifyListeners();
      _saveUserToStorage();
      print('✅ Rol cambiado a: $newRole');
    } else {
      print('❌ Solo administradores pueden cambiar roles');
    }
  }

  // ✅ Actualizar usuario con validación
  void updateUser(User updatedUser) {
    if (updatedUser.id == _currentUser?.id) {
      _currentUser = updatedUser;
      notifyListeners();
      _saveUserToStorage();
      print('✅ Usuario actualizado: ${updatedUser.name}');
    } else {
      print('❌ No se puede actualizar: IDs no coinciden');
    }
  }

  // ✅ Actualizar nombre con validación
  void updateUserName(String newName) {
    if (_currentUser != null && newName.trim().isNotEmpty) {
      _currentUser = _currentUser!.copyWith(name: newName.trim());
      notifyListeners();
      _saveUserToStorage();
      print('✅ Nombre actualizado: $newName');
    }
  }

  // ✅ Persistencia mejorada
  Future<void> _loadUserFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('current_user');
      final token = prefs.getString('auth_token');
      final refreshToken = prefs.getString('refresh_token');

      if (userJson != null && userJson.isNotEmpty) {
        try {
          final Map<String, dynamic> userData = json.decode(userJson);
          _currentUser = User.fromJson(userData);
          _token = token;
          _refreshToken = refreshToken;

          print('✅ Usuario cargado desde storage: ${_currentUser?.name}');
        } catch (e) {
          print('❌ Error parseando usuario desde storage: $e');
          await _clearUserFromStorage();
        }
      }
    } catch (e) {
      print('❌ Error cargando usuario desde storage: $e');
    }
  }

  Future<void> _saveUserToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_currentUser != null) {
        final userJson = json.encode(_currentUser!.toJson());
        await prefs.setString('current_user', userJson);

        if (_token != null) {
          await prefs.setString('auth_token', _token!);
        }
        if (_refreshToken != null) {
          await prefs.setString('refresh_token', _refreshToken!);
        }

        print('✅ Usuario guardado en storage: ${_currentUser?.name}');
      }
    } catch (e) {
      print('❌ Error guardando usuario en storage: $e');
    }
  }

  Future<void> _clearUserFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('current_user');
      await prefs.remove('auth_token');
      await prefs.remove('refresh_token');
      print('✅ Storage limpiado');
    } catch (e) {
      print('❌ Error limpiando storage: $e');
    }
  }

  // ✅ Métodos de utilidad
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    if (!_isInitializing) {
      notifyListeners();
    }
  }

  void _setError(String message) {
    _errorMessage = message;
    _isLoading = false;
    if (!_isInitializing) {
      notifyListeners();
    }
  }

  void _clearError() {
    _errorMessage = null;
  }

  // ✅ Headers de autorización para requests
  Map<String, String> get authHeaders {
    if (_token != null) {
      return {
        'Authorization': 'Bearer $_token',
        'Content-Type': 'application/json',
      };
    }
    return {'Content-Type': 'application/json'};
  }

  // ✅ Verificar permisos específicos
  bool hasPermission(String permission) {
    switch (permission) {
      case 'create_games':
        return canCreateGames;
      case 'moderate_games':
        return canModerateGames;
      case 'admin_access':
        return isAdmin;
      default:
        return false;
    }
  }

  // ✅ Actualizar puntuación
  void updateScore(int points) {
    if (_currentUser != null) {
      final newScore = _currentUser!.totalScore + points;
      _currentUser = _currentUser!.copyWith(totalScore: newScore);
      notifyListeners();
      _saveUserToStorage();
      print('✅ Puntuación actualizada: +$points (Total: $newScore)');
    }
  }

  // ✅ Verificar autenticación válida
  bool get isAuthenticated => isLoggedIn && _token != null;

  // ✅ Información del usuario para debugging
  String get userSummary {
    if (_currentUser == null) return 'No hay usuario logueado';
    return 'Usuario: ${_currentUser!.name} (${_currentUser!.role.toString().split('.').last}) - ${_currentUser!.email}';
  }
}