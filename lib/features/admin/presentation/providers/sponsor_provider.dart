// lib/features/admin/presentation/providers/sponsor_provider.dart
import 'package:flutter/foundation.dart';
import '../../../../shared/models/sponsor_models.dart';
import '../../../../shared/services/sponsor_api_service.dart';
import '../../../auth/presentation/providers/user_provider.dart';

class SponsorProvider extends ChangeNotifier {
  // Referencia al UserProvider para obtener token automáticamente
  UserProvider? _userProvider;

  // Estados principales
  List<Sponsor> _sponsors = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Estados para operaciones específicas
  bool _isCreating = false;
  bool _isUpdating = false;
  bool _isDeleting = false;
  bool _isUploading = false;

  // Estados para búsqueda
  List<Sponsor> _filteredSponsors = [];
  String _searchQuery = '';

  // Estados para estadísticas
  Map<String, dynamic>? _sponsorsStats;

  // Getters
  List<Sponsor> get sponsors => _sponsors;
  List<Sponsor> get filteredSponsors => _filteredSponsors.isEmpty ? _sponsors : _filteredSponsors;
  bool get isLoading => _isLoading;
  bool get isCreating => _isCreating;
  bool get isUpdating => _isUpdating;
  bool get isDeleting => _isDeleting;
  bool get isUploading => _isUploading;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  Map<String, dynamic>? get sponsorsStats => _sponsorsStats;

  // Getter para verificar si hay sponsors
  bool get hasSponsors => _sponsors.isNotEmpty;
  int get sponsorsCount => _sponsors.length;

  // Getter para obtener el token del UserProvider
  String? get _token => _userProvider?.token;

  /// Inicializar con referencia al UserProvider
  void initialize(UserProvider userProvider) {
    _userProvider = userProvider;
    debugPrint('🔗 SponsorProvider: Conectado con UserProvider');

    // Si ya hay token, cargar sponsors automáticamente
    if (_token != null) {
      loadSponsors();
    }
  }

  /// Verificar si el usuario tiene permisos de admin
  bool get _hasAdminPermissions => _userProvider?.isAdmin ?? false;

  /// Limpiar estado de error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Limpiar todos los datos
  void clear() {
    _sponsors.clear();
    _filteredSponsors.clear();
    _searchQuery = '';
    _errorMessage = null;
    _isLoading = false;
    _isCreating = false;
    _isUpdating = false;
    _isDeleting = false;
    _isUploading = false;
    _sponsorsStats = null;
    notifyListeners();
    debugPrint('🧹 SponsorProvider: Estado limpiado');
  }

  /// Verificar token y permisos antes de operaciones
  bool _checkAuthAndPermissions({bool requireAdmin = true}) {
    if (_token == null) {
      _errorMessage = 'Token de autenticación no disponible';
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

  /// Cargar todos los sponsors
  Future<bool> loadSponsors() async {
    if (!_checkAuthAndPermissions(requireAdmin: false)) {
      return false;
    }

    try {
      debugPrint('📥 SponsorProvider: Cargando sponsors...');
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final sponsors = await SponsorApiService.getSponsors(_token!);

      _sponsors = sponsors;
      _applySearchFilter(); // Aplicar filtro si existe búsqueda activa

      debugPrint('✅ SponsorProvider: ${sponsors.length} sponsors cargados');
      return true;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('❌ SponsorProvider Error loading sponsors: $_errorMessage');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Crear un nuevo sponsor
  Future<bool> createSponsor(CreateSponsorRequest request) async {
    if (!_checkAuthAndPermissions()) {
      return false;
    }

    try {
      debugPrint('➕ SponsorProvider: Creando sponsor...');
      _isCreating = true;
      _errorMessage = null;
      notifyListeners();

      final newSponsor = await SponsorApiService.createSponsor(request, _token!);

      _sponsors.add(newSponsor);
      _applySearchFilter();

      debugPrint('✅ SponsorProvider: Sponsor creado exitosamente');
      return true;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('❌ SponsorProvider Error creating sponsor: $_errorMessage');
      return false;
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  /// Actualizar un sponsor existente
  Future<bool> updateSponsor(String sponsorId, UpdateSponsorRequest request) async {
    if (!_checkAuthAndPermissions()) {
      return false;
    }

    try {
      debugPrint('✏️ SponsorProvider: Actualizando sponsor $sponsorId...');
      _isUpdating = true;
      _errorMessage = null;
      notifyListeners();

      final updatedSponsor = await SponsorApiService.updateSponsor(sponsorId, request, _token!);

      final index = _sponsors.indexWhere((s) => s.id == sponsorId);
      if (index != -1) {
        _sponsors[index] = updatedSponsor;
        _applySearchFilter();
      }

      debugPrint('✅ SponsorProvider: Sponsor actualizado exitosamente');
      return true;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('❌ SponsorProvider Error updating sponsor: $_errorMessage');
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  /// Eliminar un sponsor
  Future<bool> deleteSponsor(String sponsorId) async {
    if (!_checkAuthAndPermissions()) {
      return false;
    }

    try {
      debugPrint('🗑️ SponsorProvider: Eliminando sponsor $sponsorId...');
      _isDeleting = true;
      _errorMessage = null;
      notifyListeners();

      final success = await SponsorApiService.deleteSponsor(sponsorId, _token!);

      if (success) {
        _sponsors.removeWhere((s) => s.id == sponsorId);
        _applySearchFilter();
        debugPrint('✅ SponsorProvider: Sponsor eliminado exitosamente');
        return true;
      } else {
        _errorMessage = 'No se pudo eliminar el sponsor';
        return false;
      }

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('❌ SponsorProvider Error deleting sponsor: $_errorMessage');
      return false;
    } finally {
      _isDeleting = false;
      notifyListeners();
    }
  }

  /// Buscar sponsors por nombre de empresa
  Future<bool> searchSponsors(String query) async {
    if (!_checkAuthAndPermissions(requireAdmin: false)) {
      return false;
    }

    _searchQuery = query.trim();

    // Si la búsqueda está vacía, mostrar todos los sponsors
    if (_searchQuery.isEmpty) {
      _filteredSponsors.clear();
      notifyListeners();
      return true;
    }

    try {
      debugPrint('🔍 SponsorProvider: Buscando sponsors con query: "$_searchQuery"');

      // Buscar localmente primero
      _applySearchFilter();

      // Opcionalmente buscar en el servidor si hay endpoint específico:
      // final results = await SponsorApiService.searchSponsorsByName(_searchQuery, _token!);
      // _filteredSponsors = results;

      debugPrint('✅ SponsorProvider: Búsqueda completada: ${_filteredSponsors.length} resultados');
      return true;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('❌ SponsorProvider Error searching sponsors: $_errorMessage');
      return false;
    } finally {
      notifyListeners();
    }
  }

  /// Aplicar filtro de búsqueda local
  void _applySearchFilter() {
    if (_searchQuery.isEmpty) {
      _filteredSponsors.clear();
      return;
    }

    final query = _searchQuery.toLowerCase();
    _filteredSponsors = _sponsors.where((sponsor) {
      return sponsor.nombreEmpresa.toLowerCase().contains(query) ||
          sponsor.nit.toLowerCase().contains(query) ||
          sponsor.representanteLegal.toLowerCase().contains(query) ||
          sponsor.correo.toLowerCase().contains(query);
    }).toList();
  }

  /// Limpiar búsqueda
  void clearSearch() {
    _searchQuery = '';
    _filteredSponsors.clear();
    notifyListeners();
    debugPrint('🧹 SponsorProvider: Búsqueda limpiada');
  }

  /// Verificar si un NIT ya existe
  Future<bool> checkNitExists(String nit, {String? excludeId}) async {
    if (_token == null) {
      debugPrint('⚠️ SponsorProvider: Token no disponible para verificar NIT');
      return false;
    }

    try {
      debugPrint('🔍 SponsorProvider: Verificando si NIT $nit existe...');
      final exists = await SponsorApiService.checkNitExists(nit, _token!, excludeId: excludeId);
      debugPrint('✅ SponsorProvider: NIT $nit ${exists ? 'existe' : 'no existe'}');
      return exists;
    } catch (e) {
      debugPrint('❌ SponsorProvider Error checking NIT: $e');
      return false;
    }
  }

  /// Subir logo de sponsor
  Future<String?> uploadSponsorLogo(String filePath) async {
    if (!_checkAuthAndPermissions()) {
      return null;
    }

    try {
      debugPrint('📤 SponsorProvider: Subiendo logo...');
      _isUploading = true;
      _errorMessage = null;
      notifyListeners();

      final logoUrl = await SponsorApiService.uploadSponsorLogo(filePath, _token!);

      debugPrint('✅ SponsorProvider: Logo subido exitosamente: $logoUrl');
      return logoUrl;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('❌ SponsorProvider Error uploading logo: $_errorMessage');
      return null;
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  /// Cargar estadísticas de sponsors
  Future<bool> loadSponsorsStats() async {
    if (!_checkAuthAndPermissions(requireAdmin: false)) {
      return false;
    }

    try {
      debugPrint('📊 SponsorProvider: Cargando estadísticas...');

      final stats = await SponsorApiService.getSponsorsStats(_token!);
      _sponsorsStats = stats;

      debugPrint('✅ SponsorProvider: Estadísticas cargadas');
      notifyListeners();
      return true;

    } catch (e) {
      _errorMessage = _cleanErrorMessage(e.toString());
      debugPrint('❌ SponsorProvider Error loading stats: $_errorMessage');
      return false;
    }
  }

  /// Obtener sponsor por ID
  Sponsor? getSponsorById(String sponsorId) {
    try {
      return _sponsors.firstWhere((sponsor) => sponsor.id == sponsorId);
    } catch (e) {
      debugPrint('⚠️ SponsorProvider: Sponsor con ID $sponsorId no encontrado');
      return null;
    }
  }

  /// Obtener sponsors ordenados por nombre
  List<Sponsor> get sponsorsOrderedByName {
    final sponsorsToSort = List<Sponsor>.from(filteredSponsors);
    sponsorsToSort.sort((a, b) => a.nombreEmpresa.compareTo(b.nombreEmpresa));
    return sponsorsToSort;
  }

  /// Obtener sponsors recientes (últimos 10)
  List<Sponsor> get recentSponsors {
    final sponsorsToSort = List<Sponsor>.from(filteredSponsors);
    sponsorsToSort.sort((a, b) {
      if (a.createdAt == null && b.createdAt == null) return 0;
      if (a.createdAt == null) return 1;
      if (b.createdAt == null) return -1;
      return b.createdAt!.compareTo(a.createdAt!);
    });
    return sponsorsToSort.take(10).toList();
  }

  /// Refrescar datos (recargar sponsors)
  Future<bool> refresh() async {
    debugPrint('🔄 SponsorProvider: Refrescando datos...');
    clearError();
    return await loadSponsors();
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
}