import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_constants.dart';

class AppUtils {
  /// Formatear número de teléfono
  static String formatPhoneNumber(String phone) {
    // Remover caracteres no numéricos
    final cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');

    if (cleaned.startsWith('+57')) {
      // Formato colombiano: +57 300 123 4567
      if (cleaned.length == 13) {
        return '${cleaned.substring(0, 3)} ${cleaned.substring(3, 6)} ${cleaned.substring(6, 9)} ${cleaned.substring(9)}';
      }
    }

    return cleaned;
  }

  /// Capitalizar primera letra
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  /// Capitalizar cada palabra
  static String capitalizeWords(String text) {
    if (text.isEmpty) return text;
    return text.split(' ').map((word) => capitalize(word)).join(' ');
  }

  /// Generar ID único simple
  static String generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  /// Vibración háptica
  static void vibrate({String type = 'light'}) {
    switch (type) {
      case 'light':
        HapticFeedback.lightImpact();
        break;
      case 'medium':
        HapticFeedback.mediumImpact();
        break;
      case 'heavy':
        HapticFeedback.heavyImpact();
        break;
      case 'selection':
        HapticFeedback.selectionClick();
        break;
      case 'vibrate':
        HapticFeedback.vibrate();
        break;
      default:
        HapticFeedback.lightImpact();
    }
  }

  /// Copiar texto al portapapeles
  static Future<void> copyToClipboard(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
  }

  /// Obtener texto del portapapeles
  static Future<String?> getFromClipboard() async {
    final data = await Clipboard.getData('text/plain');
    return data?.text;
  }

  /// Ocultar teclado
  static void hideKeyboard(BuildContext context) {
    FocusScope.of(context).unfocus();
  }

  /// Obtener tamaño de pantalla
  static Size getScreenSize(BuildContext context) {
    return MediaQuery.of(context).size;
  }

  /// Verificar si es tablet
  static bool isTablet(BuildContext context) {
    final shortestSide = MediaQuery.of(context).size.shortestSide;
    return shortestSide >= 600;
  }

  /// Verificar si es móvil
  static bool isMobile(BuildContext context) {
    return !isTablet(context);
  }

  /// Obtener altura segura (sin status bar ni navigation bar)
  static double getSafeHeight(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    return mediaQuery.size.height -
        mediaQuery.padding.top -
        mediaQuery.padding.bottom;
  }

  /// Obtener ancho seguro
  static double getSafeWidth(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    return mediaQuery.size.width -
        mediaQuery.padding.left -
        mediaQuery.padding.right;
  }

  /// Formatear bytes a string legible
  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  /// Verificar si una URL es válida
  static bool isValidUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      return false;
    }
  }

  /// Generar color aleatorio
  static Color randomColor() {
    return Color((DateTime.now().millisecondsSinceEpoch * 0xFFFFFF).toInt())
        .withOpacity(1.0);
  }

  /// Obtener contraste de color
  static Color getContrastColor(Color color) {
    final luminance = color.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }

  /// Delay async
  static Future<void> delay(Duration duration) {
    return Future.delayed(duration);
  }

  /// Ejecutar función después de build
  static void postFrameCallback(VoidCallback callback) {
    WidgetsBinding.instance.addPostFrameCallback((_) => callback());
  }

  /// Calcular distancia entre dos puntos (Haversine)
  static double calculateDistance(
      double lat1, double lon1,
      double lat2, double lon2,
      ) {
    const double earthRadius = 6371000; // metros

    final double dLat = (lat2 - lat1) * (pi / 180);
    final double dLon = (lon2 - lon1) * (pi / 180);

    final double a =
        sin(dLat / 2) * sin(dLat / 2) +
            cos(lat1 * (pi / 180)) * cos(lat2 * (pi / 180)) *
                sin(dLon / 2) * sin(dLon / 2);

    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }
  /// Formatear distancia
  static String formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.round()} m';
    } else {
      return '${(meters / 1000).toStringAsFixed(1)} km';
    }
  }

  /// Verificar si está dentro del radio
  static bool isWithinRadius(
      double lat1, double lon1,
      double lat2, double lon2,
      double radiusMeters,
      ) {
    final distance = calculateDistance(lat1, lon1, lat2, lon2);
    return distance <= radiusMeters;
  }
}

const String baseUrl = 'http://localhost:3000';
 const String apiVersion = 'v1';

// Endpoints
 const String gamesEndpoint = '/api/games';
 const String cluesEndpoint = '/api/clues';
 const String playersEndpoint = '/api/players';
 const String authEndpoint = '/api/auth';

// Timeouts
 const Duration connectionTimeout = Duration(seconds: 30);
 const Duration receiveTimeout = Duration(seconds: 30);

// Cache
 const Duration cacheTimeout = Duration(minutes: 5);

// Game Constants
 const int minGamePlayers = 2;
 const int maxGamePlayers = 20;
 const int defaultMaxPlayers = 8;
 const int minRevealDelayMinutes = 1;
 const int maxRevealDelayMinutes = 30;
 const int defaultRevealDelayMinutes = 10;

// Clue Constants
 const int minClueDifficulty = 1;
 const int maxClueDifficulty = 5;
 const int defaultClueDifficulty = 3;
 const int minCluePoints = 5;
 const int maxCluePoints = 50;
 const int defaultCluePoints = 10;

// Validation
 const int minGameNameLength = 3;
 const int maxGameNameLength = 100;
 const int minGameDescriptionLength = 10;
 const int maxGameDescriptionLength = 500;
 const int minClueTitleLength = 3;
 const int maxClueTitleLength = 100;
 const int minClueDescriptionLength = 10;
 const int maxClueDescriptionLength = 300;

// Map Constants (Montería, Colombia)
 const double monteriaLatitude = 8.7574;
 const double monteriaLongitude = -75.8814;
 const double defaultZoomLevel = 14.0;
 const double maxLocationRadius = 100.0; // metros
 const double defaultLocationRadius = 20.0; // metros

// Storage Keys
 const String userIdKey = 'user_id';
 const String userNameKey = 'user_name';
 const String userEmailKey = 'user_email';
 const String isLoggedInKey = 'is_logged_in';
 const String lastGameIdKey = 'last_game_id';
 const String authTokenKey = 'auth_token';
 const String refreshTokenKey = 'refresh_token';
 const String userPreferencesKey = 'user_preferences';

// Messages
 const String networkErrorMessage = 'Error de conexión. Verifica tu conexión a internet.';
 const String serverErrorMessage = 'Error del servidor. Intenta más tarde.';
 const String unknownErrorMessage = 'Ha ocurrido un error inesperado.';
 const String validationErrorMessage = 'Por favor verifica los datos ingresados.';
 const String permissionDeniedMessage = 'Permisos denegados. Verifica la configuración.';

// Success Messages
 const String gameCreatedMessage = 'Juego creado exitosamente';
 const String gameUpdatedMessage = 'Juego actualizado exitosamente';
 const String gameDeletedMessage = 'Juego eliminado exitosamente';
 const String gameStartedMessage = 'Juego iniciado exitosamente';
 const String playerJoinedMessage = 'Te has unido al juego exitosamente';
 const String clueCreatedMessage = 'Pista creada exitosamente';
 const String clueUpdatedMessage = 'Pista actualizada exitosamente';
 const String clueDeletedMessage = 'Pista eliminada exitosamente';

// Error Messages
 const String gameNotFoundMessage = 'Juego no encontrado';
 const String clueNotFoundMessage = 'Pista no encontrada';
 const String gameFullMessage = 'El juego está lleno';
 const String gameAlreadyStartedMessage = 'El juego ya ha iniciado';
 const String unauthorizedMessage = 'No tienes permisos para esta acción';
 const String locationPermissionMessage = 'Se requiere permiso de ubicación';
 const String cameraPermissionMessage = 'Se requiere permiso de cámara';

// Feature Flags
 const bool enableWebSockets = true;
 const bool enableOfflineMode = false;
 const bool enableAnalytics = false;
 const bool enableCrashlytics = false;
 const bool enableDebugLogs = true;
 const bool enableBiometrics = false;

// UI Constants
const double defaultPadding = 16.0;
 const double defaultMargin = 8.0;
 const double defaultBorderRadius = 12.0;
const double defaultElevation = 2.0;

// Animation Durations
const Duration shortAnimationDuration = Duration(milliseconds: 200);
const Duration mediumAnimationDuration = Duration(milliseconds: 400);
const Duration longAnimationDuration = Duration(milliseconds: 600);

// QR Code Constants
const double qrCodeSize = 200.0;
const int qrCodeVersion = 4;
const String qrCodePrefix = 'TESAURUS_';

// File Paths
const String imagesPath = 'assets/images/';
const String iconsPath = 'assets/icons/';
const String animationsPath = 'assets/animations/';

// Regular Expressions
const String emailRegex = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
const String phoneRegex = r'^\+?[1-9]\d{1,14}$';
const String nameRegex = r'^[a-zA-Z\s]+$';

// Date Formats
const String dateFormat = 'dd/MM/yyyy';
const String timeFormat = 'HH:mm';
const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
const String isoDateFormat = 'yyyy-MM-ddTHH:mm:ss.SSSZ';
