// lib/shared/services/location_service.dart
import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationService {
  static LocationService? _instance;
  static LocationService get instance => _instance ??= LocationService._();
  LocationService._();

  Position? _lastKnownPosition;
  DateTime? _lastPositionTime;

  // Cache válido por 2 minutos
  static const Duration _cacheValidDuration = Duration(minutes: 2);

  /// Obtiene la ubicación actual del usuario (cualquier precisión disponible)
  Future<LocationResult> getCurrentLocation({
    Duration timeout = const Duration(seconds: 15),
    bool forceRefresh = false,
  }) async {
    try {
      print('🗺️ LocationService: Obteniendo ubicación actual...');

      // Verificar si tenemos una ubicación en cache válida
      if (!forceRefresh &&
          _lastKnownPosition != null &&
          _lastPositionTime != null &&
          DateTime.now().difference(_lastPositionTime!) < _cacheValidDuration) {
        print('✅ Usando ubicación en cache: ${_lastKnownPosition!.latitude}, ${_lastKnownPosition!.longitude}');
        return LocationResult.success(_lastKnownPosition!);
      }

      // Verificar permisos
      final permissionResult = await _checkPermissions();
      if (!permissionResult.hasPermission) {
        print('❌ Sin permisos de ubicación: ${permissionResult.message}');
        return LocationResult.error(permissionResult.message);
      }

      // Verificar servicios de ubicación
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('❌ Servicios de ubicación deshabilitados');
        return LocationResult.error(
            'Los servicios de ubicación están deshabilitados. Por favor, actívalos en la configuración.'
        );
      }

      // Obtener ubicación actual (cualquier precisión disponible)
      print('🔄 Obteniendo nueva ubicación...');
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: timeout,
        forceAndroidLocationManager: false,
      );

      // Guardar en cache
      _lastKnownPosition = position;
      _lastPositionTime = DateTime.now();

      print('✅ Ubicación obtenida: ${position.latitude}, ${position.longitude} (precisión: ${position.accuracy.toInt()}m)');
      return LocationResult.success(position);

    } catch (e) {
      print('❌ Error obteniendo ubicación: $e');

      // Intentar usar última ubicación conocida si está disponible
      if (_lastKnownPosition != null) {
        print('🔄 Usando última ubicación conocida como fallback');
        return LocationResult.success(_lastKnownPosition!);
      }

      return LocationResult.error(_getErrorMessage(e));
    }
  }

  /// Obtiene la última ubicación conocida (más rápido)
  Future<LocationResult> getLastKnownLocation() async {
    try {
      print('🗺️ LocationService: Obteniendo última ubicación conocida...');

      final permissionResult = await _checkPermissions();
      if (!permissionResult.hasPermission) {
        return LocationResult.error(permissionResult.message);
      }

      final position = await Geolocator.getLastKnownPosition();

      if (position != null) {
        _lastKnownPosition = position;
        _lastPositionTime = DateTime.now();
        print('✅ Última ubicación conocida: ${position.latitude}, ${position.longitude}');
        return LocationResult.success(position);
      } else {
        print('⚠️ No hay última ubicación conocida, obteniendo nueva...');
        return await getCurrentLocation();
      }
    } catch (e) {
      print('❌ Error obteniendo última ubicación: $e');
      return LocationResult.error(_getErrorMessage(e));
    }
  }

  /// Verifica y solicita permisos de ubicación
  Future<PermissionResult> _checkPermissions() async {
    try {
      PermissionStatus permission = await Permission.location.status;

      print('🔐 Estado actual del permiso: $permission');

      if (permission.isGranted) {
        return PermissionResult(hasPermission: true, message: 'Permisos concedidos');
      }

      if (permission.isDenied) {
        print('🔄 Solicitando permisos de ubicación...');
        permission = await Permission.location.request();

        if (permission.isGranted) {
          return PermissionResult(hasPermission: true, message: 'Permisos concedidos');
        } else if (permission.isDenied) {
          return PermissionResult(
              hasPermission: false,
              message: 'Permisos de ubicación denegados. Esta función requiere acceso a tu ubicación.'
          );
        }
      }

      if (permission.isPermanentlyDenied) {
        return PermissionResult(
          hasPermission: false,
          message: 'Permisos de ubicación denegados permanentemente. Ve a Configuración para habilitarlos.',
          isPermanentlyDenied: true,
        );
      }

      return PermissionResult(
          hasPermission: false,
          message: 'No se pudieron obtener permisos de ubicación'
      );
    } catch (e) {
      print('❌ Error verificando permisos: $e');
      return PermissionResult(
          hasPermission: false,
          message: 'Error verificando permisos de ubicación'
      );
    }
  }

  /// Abre la configuración de la aplicación
  Future<void> openAppSettings() async {
    await openAppSettings();
  }

  /// Convierte errores de Geolocator en mensajes legibles
  String _getErrorMessage(dynamic error) {
    if (error is LocationServiceDisabledException) {
      return 'Los servicios de ubicación están deshabilitados. Actívalos en la configuración.';
    } else if (error is PermissionDeniedException) {
      return 'Permisos de ubicación denegados. Esta función requiere acceso a tu ubicación.';
    } else if (error is TimeoutException) {
      return 'Tiempo agotado obteniendo ubicación. Intenta de nuevo.';
    } else if (error.toString().contains('timeout')) {
      return 'Tiempo agotado obteniendo ubicación. Verifica que tengas buena señal GPS.';
    } else {
      return 'Error obteniendo ubicación: ${error.toString()}';
    }
  }

  /// Limpia el cache de ubicación
  void clearLocationCache() {
    _lastKnownPosition = null;
    _lastPositionTime = null;
    print('🗑️ Cache de ubicación limpiado');
  }

  /// Verifica si el GPS está habilitado
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Obtiene la precisión de la ubicación
  double? get lastKnownAccuracy => _lastKnownPosition?.accuracy;

  /// Obtiene la edad de la última ubicación
  Duration? get lastLocationAge {
    if (_lastPositionTime == null) return null;
    return DateTime.now().difference(_lastPositionTime!);
  }

  /// Verifica si tenemos una ubicación válida disponible
  bool get hasValidLocation {
    if (_lastKnownPosition == null) return false;

    // Verificar que la ubicación no sea muy antigua (< 2 minutos)
    final age = lastLocationAge;
    if (age == null || age.inMinutes > 2) return false;

    return true;
  }

  /// Obtiene ubicación para escaneo (prioriza rapidez sobre precisión)
  Future<LocationResult> getLocationForScanning() async {
    print('🎯 Obteniendo ubicación para escaneo...');

    // Si tenemos ubicación válida reciente, usarla
    if (hasValidLocation) {
      print('✅ Usando ubicación válida en cache');
      return LocationResult.success(_lastKnownPosition!);
    }

    // Obtener nueva ubicación
    return await getCurrentLocation(
      timeout: Duration(seconds: 10),
      forceRefresh: true,
    );
  }

  /// Verifica capacidad básica de ubicación
  Future<LocationCapabilityResult> checkLocationCapability() async {
    try {
      // Verificar permisos
      final permissionResult = await _checkPermissions();
      if (!permissionResult.hasPermission) {
        return LocationCapabilityResult(
          canGetLocation: false,
          message: permissionResult.message,
          requiresPermission: true,
          isPermanentlyDenied: permissionResult.isPermanentlyDenied,
        );
      }

      // Verificar servicios
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return LocationCapabilityResult(
          canGetLocation: false,
          message: 'Los servicios de ubicación están deshabilitados.',
          requiresLocationService: true,
        );
      }

      return LocationCapabilityResult(
        canGetLocation: true,
        message: 'El dispositivo puede obtener ubicación',
      );
    } catch (e) {
      return LocationCapabilityResult(
        canGetLocation: false,
        message: 'Error verificando capacidad de ubicación: $e',
      );
    }
  }
}

/// Resultado de obtener ubicación
class LocationResult {
  final bool success;
  final Position? position;
  final String? errorMessage;

  LocationResult.success(this.position)
      : success = true,
        errorMessage = null;

  LocationResult.error(this.errorMessage)
      : success = false,
        position = null;

  double? get latitude => position?.latitude;
  double? get longitude => position?.longitude;
  double? get accuracy => position?.accuracy;
}

/// Resultado de verificación de permisos
class PermissionResult {
  final bool hasPermission;
  final String message;
  final bool isPermanentlyDenied;

  PermissionResult({
    required this.hasPermission,
    required this.message,
    this.isPermanentlyDenied = false,
  });
}

/// Resultado de verificación de capacidad de ubicación
class LocationCapabilityResult {
  final bool canGetLocation;
  final String message;
  final bool requiresPermission;
  final bool requiresLocationService;
  final bool isPermanentlyDenied;

  LocationCapabilityResult({
    required this.canGetLocation,
    required this.message,
    this.requiresPermission = false,
    this.requiresLocationService = false,
    this.isPermanentlyDenied = false,
  });
}