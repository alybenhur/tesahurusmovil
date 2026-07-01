// lib/core/constants/app_constants.dart

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart'; // ← Agregar esta importación

class AppConstants {

  static const LatLng monteriaCenter = LatLng(8.7479, -75.8814); // Coordenadas de Montería, Colombia

  // Límites geográficos de Montería, Córdoba, Colombia
  static const LatLng southWestBound = LatLng(8.7200, -75.9200); // Esquina suroeste
  static const LatLng northEastBound = LatLng(8.7800, -75.8400); // Esquina noreste

  // TAMBIÉN AGREGAR LA URL DEL MAPA SI NO EXISTE
  static const String mapTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  // COLORES SI NO ESTÁN DEFINIDOS


  // Configuración de la aplicación
  static const String appName = 'Treasure Hunt Game';
  static const String appVersion = '1.0.0';

  // URLs y endpoints
  static const String baseUrl = 'http://localhost:3000';
  static const String apiVersion = '/api/v1';

  // Configuración de UI
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;

  static const double defaultBorderRadius = 8.0;
  static const double smallBorderRadius = 4.0;
  static const double largeBorderRadius = 16.0;

  // Animaciones
  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);
  static const Duration fastAnimationDuration = Duration(milliseconds: 150);
  static const Duration slowAnimationDuration = Duration(milliseconds: 500);

  static const Curve defaultAnimationCurve = Curves.easeInOut; // ← Ahora funciona
  static const Curve bounceAnimationCurve = Curves.bounceOut;
  static const Curve elasticAnimationCurve = Curves.elasticOut;

  // Tamaños de iconos
  static const double smallIconSize = 16.0;
  static const double defaultIconSize = 24.0;
  static const double largeIconSize = 32.0;
  static const double extraLargeIconSize = 48.0;

  // Configuración de juegos
  static const int defaultMaxPlayers = 6;
  static const int minPlayers = 2;
  static const int maxPlayers = 20;

  static const int defaultRevealDelayMs = 300000; // 5 minutos
  static const int minRevealDelayMs = 60000;      // 1 minuto
  static const int maxRevealDelayMs = 1800000;    // 30 minutos

  // Colores del tema
  static const Color primaryColor = Color(0xFF2196F3);
  static const Color secondaryColor = Color(0xFF03DAC6);
  static const Color errorColor = Color(0xFFB00020);
  static const Color warningColor = Color(0xFFFF9800);
  static const Color successColor = Color(0xFF4CAF50);

  // Colores adicionales para UI
  static const Color accentColor = Color(0xFF03DAC6);
  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color surfaceColor = Color(0xFFFFFFFF);
  static const Color onPrimaryColor = Color(0xFFFFFFFF);
  static const Color onSecondaryColor = Color(0xFF000000);

  // Colores de estado de juegos
  static const Color waitingGameColor = Colors.orange;
  static const Color activeGameColor = Colors.green;
  static const Color completedGameColor = Colors.blue;
  static const Color cancelledGameColor = Colors.red;

  // Configuración de mapas
  static const double defaultZoom = 15.0;
  static const double minZoom = 10.0;
  static const double maxZoom = 20.0;

  // Configuración de red
  static const Duration networkTimeout = Duration(seconds: 30);
  static const int maxRetryAttempts = 3;

  // Configuración de almacenamiento local
  static const String userTokenKey = 'user_token';
  static const String userIdKey = 'user_id';
  static const String userNameKey = 'user_name';
  static const String isFirstLaunchKey = 'is_first_launch';

  // Configuración de QR
  static const double qrCodeSize = 200.0;
  static const int qrCodeVersion = 4;

  // Mensajes de error comunes
  static const String networkErrorMessage = 'Error de conexión. Verifica tu internet.';
  static const String serverErrorMessage = 'Error del servidor. Intenta más tarde.';
  static const String unknownErrorMessage = 'Ha ocurrido un error inesperado.';
  static const String noDataMessage = 'No hay datos disponibles.';

  // Validaciones
  static const int minGameNameLength = 3;
  static const int maxGameNameLength = 100;
  static const int minDescriptionLength = 10;
  static const int maxDescriptionLength = 500;

  // Configuración de permisos
  static const String cameraPermissionMessage = 'Se requiere acceso a la cámara para escanear códigos QR.';
  static const String locationPermissionMessage = 'Se requiere acceso a la ubicación para mostrar el mapa.';

  // URLs de ayuda y soporte
  static const String helpUrl = 'https://yourapp.com/help';
  static const String privacyPolicyUrl = 'https://yourapp.com/privacy';
  static const String termsOfServiceUrl = 'https://yourapp.com/terms';

  // Configuración de debug
  static const bool enableDebugMode = true; // Cambiar a false en producción
  static const bool enableApiLogging = true;
}

// Extensión para facilitar el uso de las constantes
extension AppConstantsExtension on BuildContext {
  double get defaultPadding => AppConstants.defaultPadding;
  double get smallPadding => AppConstants.smallPadding;
  double get largePadding => AppConstants.largePadding;

  Duration get defaultAnimationDuration => AppConstants.defaultAnimationDuration;
  Curve get defaultAnimationCurve => AppConstants.defaultAnimationCurve;

  Color get primaryColor => AppConstants.primaryColor;
  Color get secondaryColor => AppConstants.secondaryColor;
  Color get errorColor => AppConstants.errorColor;
  Color get successColor => AppConstants.successColor;
}

// Clase para constantes de rutas
class AppRoutes {
  static const String splash = '/';
  static const String home = '/home';
  static const String login = '/login';
  static const String register = '/register';
  static const String profile = '/profile';

  // Rutas de administrador
  static const String admin = '/admin';
  static const String createGame = '/admin/create-game';
  static const String editGame = '/admin/edit-game';
  static const String gameManagement = '/admin/game-management';
  static const String addClue = '/admin/add-clue';
  static const String qrPrint = '/admin/qr-print';

  // Rutas de juego
  static const String gameDetails = '/game-details';
  static const String gamePlay = '/game-play';
  static const String qrScanner = '/qr-scanner';
  static const String map = '/map';

  // Rutas de configuración
  static const String settings = '/settings';
  static const String help = '/help';
  static const String about = '/about';
}

// Clase para constantes de assets
class AppAssets {


  // Imágenes
  static const String logo = 'assets/images/logo.png';
  static const String placeholder = 'assets/images/placeholder.png';
  static const String emptyState = 'assets/images/empty_state.png';

  // Iconos
  static const String gameIcon = 'assets/icons/game.png';
  static const String treasureIcon = 'assets/icons/treasure.png';
  static const String mapIcon = 'assets/icons/map.png';

  // Animaciones (si usas Lottie)
  static const String loadingAnimation = 'assets/animations/loading.json';
  static const String successAnimation = 'assets/animations/success.json';
  static const String errorAnimation = 'assets/animations/error.json';
}