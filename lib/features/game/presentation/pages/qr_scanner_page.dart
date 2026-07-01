import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../../../shared/models/api_response.dart' ;
import '../../../../shared/services/clue_api_service.dart';
import '../../../../shared/services/qr_scanner_service.dart';
import '../../../../shared/services/location_service.dart'; // ✅ NUEVA IMPORTACIÓN
import '../../../auth/presentation/providers/user_provider.dart';
import '../providers/qr_validation_provider.dart';
import '../../../../../shared/models/clue_models.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../../game/presentation/providers/game_provider.dart';
import '../../../../shared/models/game_models.dart';
import 'collaborative_clue_page.dart';

// Enum para estados del QR Validation
enum QRValidationState {
  idle,
  scanning,
  validating,
  success,
  error,
}

// Clase para resultados de validación
class ClueValidationResult {
  final String message;
  final int? newPoints;
  final Clue? clue;

  ClueValidationResult({
    required this.message,
    this.newPoints,
    this.clue,
  });
}

class QRScannerPage extends StatefulWidget {
  final String? gameId;
  final String? gameName;
  final String playerMode;

  const QRScannerPage({
    Key? key,
    this.gameId,
    this.gameName,
    this.playerMode = "free_scan",
  }) : super(key: key);

  @override
  State<QRScannerPage> createState() => _QRScannerPageState();
}

class _QRScannerPageState extends State<QRScannerPage> {
  MobileScannerController controller = MobileScannerController(
    detectionTimeoutMs: 500,
    torchEnabled: false,
  );
  bool isFlashOn = false;
  bool hasScanned = false;

  // Variables para manejar el juego dinámicamente
  String? _currentGameId;
  String? _currentGameName;
  bool _isFreeScanMode = true;

  // Estados locales
  QRValidationState _currentState = QRValidationState.idle;
  ClueValidationResult? _lastResult;
  PlayerGameProgress? _playerProgress;
  int _totalClues = 0;
  int _completedClues = 0;

  // ✅ VARIABLES SIMPLIFICADAS PARA UBICACIÓN
  LocationResult? _currentLocation;
  bool _isLoadingLocation = false;
  String? _locationError;
  bool _canScan = false; // Solo permitir escaneo si hay ubicación

  @override
  void initState() {
    super.initState();

    print('🎮 QRScannerPage iniciado:');
    print('  - gameId inicial: "${widget.gameId}"');
    print('  - gameName inicial: "${widget.gameName}"');
    print('  - playerMode: "${widget.playerMode}"');

    // Determinar modo de operación
    if (widget.gameId != null &&
        widget.gameId!.isNotEmpty &&
        widget.gameId != "nada" &&
        widget.gameId != "null") {
      _isFreeScanMode = false;
      _currentGameId = widget.gameId;
      _currentGameName = widget.gameName;
      print('✅ Modo específico de juego: ${_currentGameName}');
    } else {
      _isFreeScanMode = true;
      _currentGameId = null;
      _currentGameName = null;
      print('✅ Modo escaneo libre: cualquier pista válida');
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPlayerProgress();
      _initializeLocation(); // ✅ INICIALIZAR UBICACIÓN
    });
  }

  void _loadPlayerProgress() async {
    final userProvider = context.read<UserProvider>();
    final qrProvider = context.read<QrValidationProvider>();

    if (userProvider.currentUser == null) {
      CustomSnackBar.showError(context, 'Usuario no autenticado');
      return;
    }

    if (!_isFreeScanMode && _currentGameId != null) {
      final progress = qrProvider.getGameProgress(_currentGameId!);
      if (progress != null) {
        setState(() {
          _playerProgress = progress;
          _completedClues = progress.discoveredClues.length;
          _totalClues = 10;
        });
      }
    } else {
      setState(() {
        _completedClues = 0;
        _totalClues = 0;
      });
    }
  }

  // ✅ MÉTODO SIMPLIFICADO: Inicializar ubicación
  Future<void> _initializeLocation() async {
    print('🗺️ Inicializando ubicación (requerida para escaneo)...');
    setState(() {
      _isLoadingLocation = true;
      _locationError = null;
      _canScan = false;
    });

    try {
      // Verificar capacidad básica
      final capability = await LocationService.instance.checkLocationCapability();

      if (!capability.canGetLocation) {
        setState(() {
          _isLoadingLocation = false;
          _locationError = capability.message;
          _canScan = false;
        });

        _showLocationRequiredDialog(capability);
        return;
      }

      // Obtener ubicación
      final locationResult = await LocationService.instance.getLocationForScanning();

      setState(() {
        _currentLocation = locationResult;
        _isLoadingLocation = false;

        if (!locationResult.success) {
          _locationError = locationResult.errorMessage;
          _canScan = false;
          print('❌ Error obteniendo ubicación: ${locationResult.errorMessage}');
        } else {
          _locationError = null;
          _canScan = true;
          print('✅ Ubicación obtenida: ${locationResult.latitude}, ${locationResult.longitude}');
        }
      });

      if (!locationResult.success) {
        _showLocationRequiredDialog(capability);
      }

    } catch (e) {
      print('❌ Error inicializando ubicación: $e');
      setState(() {
        _isLoadingLocation = false;
        _locationError = 'Error obteniendo ubicación: $e';
        _canScan = false;
      });

      _showLocationErrorDialog(e.toString());
    }
  }

  // ✅ MÉTODO SIMPLIFICADO: Refrescar ubicación
  Future<void> _refreshLocation() async {
    print('🔄 Refrescando ubicación...');
    await _initializeLocation();
  }

  // ✅ DIÁLOGO SIMPLIFICADO: Ubicación requerida
  void _showLocationRequiredDialog(LocationCapabilityResult capability) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.gps_off, color: Colors.red),
            SizedBox(width: 8),
            Flexible(child: Text('Ubicación Requerida')),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Se necesita ubicación GPS para validar que estés cerca de las pistas.',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Text('Problema:'),
              SizedBox(height: 4),
              Text(
                capability.message,
                style: TextStyle(color: Colors.red[700]),
              ),
              SizedBox(height: 12),
              if (capability.requiresPermission) ...[
                Text('• Permite acceso a ubicación'),
                Text('• Reintentar'),
              ] else if (capability.requiresLocationService) ...[
                Text('• Activa GPS en Configuración'),
                Text('• Reintentar'),
              ] else ...[
                Text('• Verifica señal GPS'),
                Text('• Reintentar'),
              ],
            ],
          ),
        ),
        actions: [
          if (capability.isPermanentlyDenied || capability.requiresLocationService)
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await LocationService.instance.openAppSettings();
              },
              child: Text('Configuración'),
            ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _refreshLocation();
            },
            child: Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  // ✅ DIÁLOGO SIMPLIFICADO: Error de ubicación
  void _showLocationErrorDialog(String errorMessage) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.error, color: Colors.red),
            SizedBox(width: 8),
            Text('Error de Ubicación'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(errorMessage),
            SizedBox(height: 16),
            Text(
              'No se puede escanear sin ubicación.',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Entendido'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _refreshLocation();
            },
            child: Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  // ✅ INDICADOR SIMPLIFICADO: Estado GPS
  Widget _buildLocationIndicator() {
    if (_isLoadingLocation) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.orange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
              ),
            ),
            SizedBox(width: 6),
            Text(
              'Obteniendo GPS...',
              style: TextStyle(
                fontSize: 11,
                color: Colors.orange[700],
              ),
            ),
          ],
        ),
      );
    }

    // Error o sin ubicación
    if (!_canScan || _locationError != null) {
      return GestureDetector(
        onTap: _refreshLocation,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.red.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.gps_off, size: 12, color: Colors.red),
              SizedBox(width: 4),
              Text(
                'GPS requerido',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.red[700],
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 2),
              Icon(Icons.refresh, size: 10, color: Colors.red),
            ],
          ),
        ),
      );
    }

    // ✅ GPS DISPONIBLE
    if (_currentLocation != null && _currentLocation!.success && _canScan) {
      return GestureDetector(
        onTap: _refreshLocation,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.green.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.gps_fixed, size: 12, color: Colors.green),
              SizedBox(width: 4),
              Text(
                'GPS activo',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.green.shade700,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox.shrink();
  }

  // Reemplaza el método build() existente con esta versión corregida:

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getAppBarTitle()),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          // ✅ INDICADOR DE UBICACIÓN
          Padding(
            padding: EdgeInsets.only(right: 8),
            child: Center(child: _buildLocationIndicator()),
          ),
          IconButton(
            icon: Icon(isFlashOn ? Icons.flash_on : Icons.flash_off),
            onPressed: _toggleFlash,
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showScannerInfo,
          ),
        ],
      ),
      body: Consumer<QrValidationProvider>(
        builder: (context, qrProvider, child) {
          return Column(
            children: [
              _buildDynamicProgressIndicator(),

              // QR Scanner view
              Expanded(
                flex: 4,
                child: Stack(
                  children: [
                    MobileScanner(
                      controller: controller,
                      onDetect: (capture) {
                        final List<Barcode> barcodes = capture.barcodes;
                        if (barcodes.isNotEmpty && !hasScanned && _canScanNext()) {
                          hasScanned = true;
                          _handleQRScan(barcodes.first.rawValue ?? '');
                        }
                      },
                    ),
                    _buildScannerOverlay(context),
                    if (qrProvider.isLoading)
                      Container(
                        color: Colors.black54,
                        child: const Center(
                          child: LoadingWidget(message: 'Validando código...'),
                        ),
                      ),
                    if (_currentState == QRValidationState.success && _lastResult != null)
                      _buildSuccessOverlay(_lastResult!),
                    // ✅ OVERLAY SIMPLIFICADO CUANDO NO HAY GPS
                    if (!_canScan)
                      Container(
                        color: Colors.black54,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.gps_off,
                                size: 64,
                                color: Colors.white70,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'Ubicación requerida',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Se necesita GPS para\nescanear pistas',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                              SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: _refreshLocation,
                                icon: Icon(Icons.refresh),
                                label: Text('Reintentar'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Theme.of(context).primaryColor,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Instructions and status - ✅ SECCIÓN CORREGIDA
              Expanded(
                flex: 2,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView( // ✅ AGREGADO: Hace la columna scrollable
                    child: Column(
                      mainAxisSize: MainAxisSize.min, // ✅ AGREGADO: Solo usa el espacio necesario
                      children: [
                        _buildDynamicInstructions(),
                        const SizedBox(height: 16),
                        _buildStatusMessage(qrProvider),
                        const SizedBox(height: 16),
                        _buildActionButtons(),
                        const SizedBox(height: 8), // ✅ AGREGADO: Padding extra al final
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _getAppBarTitle() {
    if (_isFreeScanMode) {
      return 'Escanear Pistas';
    } else {
      return _currentGameName ?? 'Escaneando Juego';
    }
  }

  Widget _buildDynamicProgressIndicator() {
    if (_isFreeScanMode) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.1),
          border: Border(
            bottom: BorderSide(
              color: Colors.blue.withOpacity(0.3),
            ),
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.qr_code_scanner, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  'Escaneo Libre',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              'Escanea cualquier código QR de pista válida',
              style: TextStyle(
                color: Colors.blue.shade700,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    } else {
      final percentage = _totalClues > 0 ? (_completedClues / _totalClues) : 0.0;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withOpacity(0.1),
          border: Border(
            bottom: BorderSide(
              color: Theme.of(context).primaryColor.withOpacity(0.3),
            ),
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _currentGameName ?? 'Juego',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '$_completedClues / $_totalClues pistas',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: percentage,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${(percentage * 100).toInt()}% completado',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      );
    }
  }

  Widget _buildScannerOverlay(BuildContext context) {
    return Center(
      child: Container(
        width: 250,
        height: 250,
        decoration: BoxDecoration(
          border: Border.all(
            color: _canScan ? Theme.of(context).primaryColor : Colors.grey,
            width: 10,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Widget _buildDynamicInstructions() {
    String instruction;
    Color instructionColor;
    IconData icon;

    // ✅ SIMPLIFICADO: Verificar estado de ubicación primero
    if (!_canScan) {
      instruction = 'Se requiere ubicación GPS para escanear pistas';
      instructionColor = Colors.red;
      icon = Icons.gps_off;
    } else if (_isFreeScanMode) {
      switch (_currentState) {
        case QRValidationState.idle:
          instruction = 'Apunta la cámara hacia cualquier código QR de pista';
          instructionColor = Colors.blue;
          icon = Icons.qr_code_scanner;
          break;
        case QRValidationState.scanning:
          instruction = 'Escaneando código QR...';
          instructionColor = Colors.orange;
          icon = Icons.search;
          break;
        case QRValidationState.validating:
          instruction = 'Verificando pista y ubicación...';
          instructionColor = Colors.orange;
          icon = Icons.hourglass_empty;
          break;
        case QRValidationState.success:
          instruction = '¡Pista descubierta correctamente!';
          instructionColor = Colors.green;
          icon = Icons.check_circle;
          break;
        case QRValidationState.error:
          instruction = 'Busca otro código QR de pista válida';
          instructionColor = Colors.red;
          icon = Icons.error;
          break;
      }
    } else {
      switch (_currentState) {
        case QRValidationState.idle:
          instruction = 'Escanea el código QR de la siguiente pista de ${_currentGameName}';
          instructionColor = Colors.blue;
          icon = Icons.qr_code_scanner;
          break;
        case QRValidationState.scanning:
          instruction = 'Escaneando código QR...';
          instructionColor = Colors.orange;
          icon = Icons.search;
          break;
        case QRValidationState.validating:
          instruction = 'Validando pista y ubicación...';
          instructionColor = Colors.orange;
          icon = Icons.hourglass_empty;
          break;
        case QRValidationState.success:
          instruction = '¡Pista descubierta correctamente!';
          instructionColor = Colors.green;
          icon = Icons.check_circle;
          break;
        case QRValidationState.error:
          instruction = 'Busca la siguiente pista de ${_currentGameName}';
          instructionColor = Colors.red;
          icon = Icons.error;
          break;
      }
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: instructionColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: instructionColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: instructionColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              instruction,
              style: TextStyle(
                color: instructionColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusMessage(QrValidationProvider provider) {
    if (provider.errorMessage != null) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.red.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.error, color: Colors.red),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                provider.errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.red),
              onPressed: () => provider.clearMessages(),
            ),
          ],
        ),
      );
    }

    if (_lastResult != null && _currentState == QRValidationState.success) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.green.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.green),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _lastResult!.message,
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            if (_lastResult!.newPoints != null)
              Padding(
                padding: const EdgeInsets.only(top: 8, left: 36),
                child: Text(
                  '+${_lastResult!.newPoints} puntos',
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _resetScanner(),
            icon: const Icon(Icons.refresh),
            label: const Text('Reiniciar'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey[600],
              foregroundColor: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _showGameProgress(),
            icon: const Icon(Icons.list),
            label: const Text('Ver progreso'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessOverlay(ClueValidationResult result) {
    final qrProvider = context.read<QrValidationProvider>();
    final gameProgress = qrProvider.getCurrentGameProgress();

    return Container(
      color: Colors.black54,
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(32),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                '¡Pista descubierta!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 8),
              if (result.clue != null) ...[
                Text(
                  result.clue!.title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 4),
              ],
              Text(
                result.message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (gameProgress != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Progreso: ${gameProgress.discoveredClues}/${gameProgress.totalClues} pistas',
                    style: const TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
              if (result.newPoints != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '+${result.newPoints} puntos',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ✅ MÉTODO SIMPLIFICADO: Manejar escaneo QR
  void _handleQRScan(String qrData) async {
    if (qrData.isEmpty) return;

    // ✅ VERIFICAR QUE TENEMOS UBICACIÓN
    if (!_canScan || _currentLocation == null || !_currentLocation!.success) {
      print('❌ No se puede escanear sin ubicación');
      CustomSnackBar.showError(context, 'Ubicación requerida para escanear pistas');
      await _refreshLocation();
      return;
    }

    print('🔍 QR Escaneado: $qrData');
    print('📍 Ubicación: ${_currentLocation!.latitude}, ${_currentLocation!.longitude}');

    setState(() {
      _currentState = QRValidationState.validating;
    });

    final userProvider = context.read<UserProvider>();
    final qrProvider = context.read<QrValidationProvider>();

    if (userProvider.currentUser == null) {
      CustomSnackBar.showError(context, 'Usuario no autenticado');
      setState(() {
        _currentState = QRValidationState.error;
      });
      return;
    }

    // ✅ VERIFICAR TOKEN DE AUTENTICACIÓN
    if (userProvider.token == null) {
      print('❌ Token de autenticación no disponible');
      CustomSnackBar.showError(context, 'Token de autenticación requerido');
      setState(() {
        _currentState = QRValidationState.error;
      });
      return;
    }

    try {
      final clueId = _extractClueIdFromQR(qrData);
      print('📱 Clue ID extraído: $clueId');

      // ✅ USAR UBICACIÓN DISPONIBLE
      final latitude = _currentLocation!.latitude!;
      final longitude = _currentLocation!.longitude!;

      print('📍 Enviando ubicación: $latitude, $longitude');
      print('🔑 Usando token: ${userProvider.token!.substring(0, 20)}...');

      // ✅ ⭐ AGREGAR TOKEN COMO QUINTO PARÁMETRO
      final response = await ClueApiService.discoverClueQr(
        clueId,
        userProvider.currentUser!.id,
        latitude,
        longitude,
        userProvider.token!, // ⭐ QUINTO PARÁMETRO: TOKEN
      );

      print('📋 Respuesta del backend:');
      print('  - success: ${response.success}');
      print('  - statusCode: ${response.statusCode}');
      print('  - message: ${response.message}');

      // Verificar respuesta
      bool isSuccessful = false;
      if (response.statusCode != null) {
        isSuccessful = response.statusCode == 200;
      } else {
        isSuccessful = response.success == true;
      }

      if (!isSuccessful) {
        print('❌ Error del backend: ${response.message}');
        setState(() {
          _currentState = QRValidationState.error;
        });
        CustomSnackBar.showError(context, response.message ?? 'Error al validar el código QR');
        return;
      }

      // Extraer gameId
      String? discoveredGameId;
      Map<String, dynamic>? clueData;

      if (response.data != null && response.data is Map<String, dynamic>) {
        clueData = response.data as Map<String, dynamic>;
        discoveredGameId = clueData['gameId']?.toString();
      }

      if (discoveredGameId == null || discoveredGameId.isEmpty) {
        setState(() {
          _currentState = QRValidationState.error;
        });
        CustomSnackBar.showError(context, 'Error: No se pudo obtener el ID del juego');
        return;
      }

      // Actualizar estado local
      setState(() {
        _currentGameId = discoveredGameId;
        if (_isFreeScanMode) {
          _currentGameName = clueData?['title']?.toString() ?? 'Juego Descubierto';
        }
      });

      // Verificar si es colaborativa
      final isCollaborative = response.isCollaborative ??
          (clueData?['isCollaborative'] as bool? ?? false);

      if (isCollaborative) {
        print('🤝 Procesando pista colaborativa');
        await _handleCollaborativeClue(response, clueId, discoveredGameId);
      } else {
        print('👤 Procesando pista individual - SIN LLAMADA ADICIONAL AL BACKEND');
        // ✅ ⭐ CAMBIO PRINCIPAL: Procesar respuesta directamente
        // ANTES: await _handleRegularClue(clueId, qrProvider, userProvider.currentUser!.id);
        // DESPUÉS:
        await _processRegularClueResponse(response, qrProvider);
      }

    } catch (e) {
      print('💥 Error procesando QR: $e');

      // ✅ MANEJAR ERRORES DE AUTENTICACIÓN ESPECÍFICAMENTE
      if (e.toString().contains('401') || e.toString().contains('Unauthorized')) {
        print('🔐 Error de autenticación - Token posiblemente expirado');
        CustomSnackBar.showError(context, 'Sesión expirada. Por favor, inicia sesión nuevamente.');

        // Opcional: Cerrar sesión automáticamente
        // userProvider.logout();
      } else {
        CustomSnackBar.showError(context, 'Error procesando código QR: ${e.toString()}');
      }

      setState(() {
        _currentState = QRValidationState.error;
      });
    }
  }

  // ✅ NUEVO MÉTODO: Procesar respuesta directamente SIN llamada adicional
  Future<void> _processRegularClueResponse(
      ApiResponse response,
      QrValidationProvider qrProvider
      ) async {
    print('👤 Procesando respuesta de pista individual');

    try {
      if (response.success && response.data != null) {
        print('✅ Respuesta exitosa recibida');

        // ✅ USAR LA EXTENSIÓN PARA ACCESO CONSISTENTE
        final hasGameProgress = response.hasGameProgress;
        final isWinner = response.isWinner;
        final gameCompleted = response.gameCompleted;
        final gameStatusMessage = response.gameStatusMessage;
        final gameProgressPercentage = response.gameProgressPercentage;

        print('🎯 Estado del juego usando extensión:');
        print('  - hasGameProgress: $hasGameProgress');
        print('  - isWinner: $isWinner');
        print('  - gameCompleted: $gameCompleted');
        print('  - gameStatusMessage: "$gameStatusMessage"');
        print('  - progress: $gameProgressPercentage%');

        // Extraer información de la pista
        Clue? discoveredClue;
        Map<String, dynamic>? responseData;

        if (response.data is Map<String, dynamic>) {
          responseData = response.data as Map<String, dynamic>;

          if (responseData.containsKey('clue')) {
            try {
              discoveredClue = Clue.fromJson(responseData['clue'] as Map<String, dynamic>);
              print('✅ Pista parseada: ${discoveredClue.title}');
            } catch (e) {
              print('⚠️ Error parseando clue: $e');
            }
          }
        }

        // ✅ LIMPIAR MENSAJES ANTERIORES PRIMERO
        qrProvider.clearMessages();

        // ✅ ACTUALIZAR ESTADO LOCAL DE LA UI
        setState(() {
          _currentState = QRValidationState.success;

          // Usar gameStatusMessage del backend si está disponible, sino usar mensaje por defecto
          final displayMessage = gameStatusMessage.isNotEmpty
              ? gameStatusMessage
              : (response.message ?? '¡Pista descubierta correctamente!');

          _lastResult = ClueValidationResult(
            message: displayMessage,
            newPoints: discoveredClue?.pointsValue ?? 100,
            clue: discoveredClue,
          );

          // Actualizar progreso local
          if (hasGameProgress) {
            _completedClues = response.discoveredClues;
            _totalClues = response.totalClues;
          }
        });

        // ✅ MANEJO ESPECÍFICO DE MENSAJES SEGÚN ESTADO
        await _handleGameStateMessages(
          isWinner: isWinner,
          gameCompleted: gameCompleted,
          gameStatusMessage: gameStatusMessage,
          response: response,
          discoveredClue: discoveredClue,
        );

        // ✅ MOSTRAR DIÁLOGO DE JUEGO COMPLETADO SI ES NECESARIO
        if (gameCompleted) {
          // Esperar un poco para que el SnackBar se muestre primero
          await Future.delayed(Duration(milliseconds: 500));

          final gameProgress = hasGameProgress ? _createGameProgressFromResponse(response) : null;
          _showGameCompletedDialog(discoveredClue, gameProgress, isWinner);
        }

      } else {
        print('❌ Error en respuesta: ${response.message}');
        setState(() {
          _currentState = QRValidationState.error;
        });
        CustomSnackBar.showError(context, response.message ?? 'Error al validar el código QR');
      }

    } catch (e) {
      print('💥 Error procesando respuesta: $e');
      setState(() {
        _currentState = QRValidationState.error;
      });
      CustomSnackBar.showError(context, 'Error procesando pista: ${e.toString()}');
    }
  }


  Future<void> _handleGameStateMessages({
    required bool isWinner,
    required bool gameCompleted,
    required String gameStatusMessage,
    required ApiResponse response,
    Clue? discoveredClue,
  }) async {
    print('💬 Manejando mensajes de estado del juego:');
    print('  - isWinner: $isWinner');
    print('  - gameCompleted: $gameCompleted');
    print('  - gameStatusMessage: "$gameStatusMessage"');

    if (isWinner && gameCompleted) {
      // ✅ CASO ESPECIAL: JUGADOR GANADOR
      print('🏆 Jugador es GANADOR - mostrando mensaje especial');

      // Usar el mensaje del backend si está disponible
      final winnerMessage = gameStatusMessage.isNotEmpty
          ? gameStatusMessage
          : '🏆 ¡Felicitaciones! Has ganado el juego al completar todas las pistas.';

      _showWinnerSnackBar(winnerMessage);

    } else if (gameCompleted && !isWinner) {
      // ✅ CASO: JUEGO COMPLETADO PERO NO GANADOR
      print('🎮 Juego completado pero jugador no es ganador');

      String completedMessage = gameStatusMessage.isNotEmpty
          ? gameStatusMessage
          : '🎉 ¡Has completado el juego!';

      if (response.hasGameProgress) {
        completedMessage += '\nProgreso: ${response.discoveredClues}/${response.totalClues} pistas';
      }

      CustomSnackBar.showSuccess(context, completedMessage);

    } else {
      // ✅ CASO: PISTA NORMAL (no es la última)
      print('📋 Pista normal descubierta');

      String normalMessage = response.message ?? '¡Pista descubierta correctamente!';

      if (response.hasGameProgress) {
        normalMessage += '\nProgreso: ${response.discoveredClues}/${response.totalClues} pistas';
      }

      CustomSnackBar.showSuccess(context, normalMessage);
    }
  }


  void _showWinnerSnackBar(String message) {
    print('🏆 Mostrando SnackBar de GANADOR: $message');

    // ✅ LIMPIAR CUALQUIER SNACKBAR ANTERIOR
    ScaffoldMessenger.of(context).clearSnackBars();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Container(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Row(
            children: [
              // ✅ ICONOS MÚLTIPLES PARA MAYOR IMPACTO VISUAL
              Icon(Icons.emoji_events, color: Colors.amber, size: 28),
              SizedBox(width: 8),
              Icon(Icons.star, color: Colors.yellow, size: 20),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              // ✅ CONFETI EMOJI PARA CELEBRACIÓN
              Text('🎉', style: TextStyle(fontSize: 20)),
            ],
          ),
        ),
        backgroundColor: Colors.green[700], // Verde más oscuro para mayor contraste
        duration: Duration(seconds: 6), // Más tiempo para que se lea bien
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 8,
        // ✅ ACCIÓN OPCIONAL PARA CERRAR
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }



  GameProgressData? _createGameProgressFromResponse(ApiResponse response) {
    try {
      if (!response.hasGameProgress) return null;

      return GameProgressData(
        totalClues: response.totalClues,
        discoveredClues: response.discoveredClues,
        progress: response.gameProgressPercentage,
        hasMoreClues: response.hasMoreClues,
      );
    } catch (e) {
      print('⚠️ Error creando GameProgressData desde response: $e');
      return null;
    }
  }


  /* void _handleQRScan(String qrData) async {
    if (qrData.isEmpty) return;

    // ✅ VERIFICAR QUE TENEMOS UBICACIÓN
    if (!_canScan || _currentLocation == null || !_currentLocation!.success) {
      print('❌ No se puede escanear sin ubicación');
      CustomSnackBar.showError(context, 'Ubicación requerida para escanear pistas');
      await _refreshLocation();
      return;
    }

    print('🔍 QR Escaneado: $qrData');
    print('📍 Ubicación: ${_currentLocation!.latitude}, ${_currentLocation!.longitude}');

    setState(() {
      _currentState = QRValidationState.validating;
    });

    final userProvider = context.read<UserProvider>();
    final qrProvider = context.read<QrValidationProvider>();

    if (userProvider.currentUser == null) {
      CustomSnackBar.showError(context, 'Usuario no autenticado');
      setState(() {
        _currentState = QRValidationState.error;
      });
      return;
    }

    try {
      final clueId = _extractClueIdFromQR(qrData);
      print('📱 Clue ID extraído: $clueId');

      // ✅ USAR UBICACIÓN DISPONIBLE
      final latitude = _currentLocation!.latitude!;
      final longitude = _currentLocation!.longitude!;

      print('📍 Enviando ubicación: $latitude, $longitude');

      // ✅ LLAMADA AL BACKEND (el backend valida la distancia)
      final response = await ClueApiService.discoverClueQr(
        clueId,
        userProvider.currentUser!.id,
        latitude,
        longitude,
      );

      print('📋 Respuesta del backend:');
      print('  - success: ${response.success}');
      print('  - statusCode: ${response.statusCode}');
      print('  - message: ${response.message}');

      // Verificar respuesta
      bool isSuccessful = false;
      if (response.statusCode != null) {
        isSuccessful = response.statusCode == 200;
      } else {
        isSuccessful = response.success == true;
      }

      if (!isSuccessful) {
        print('❌ Error del backend: ${response.message}');
        setState(() {
          _currentState = QRValidationState.error;
        });
        CustomSnackBar.showError(context, response.message ?? 'Error al validar el código QR');
        return;
      }

      // Extraer gameId
      String? discoveredGameId;
      Map<String, dynamic>? clueData;

      if (response.data != null && response.data is Map<String, dynamic>) {
        clueData = response.data as Map<String, dynamic>;
        discoveredGameId = clueData['gameId']?.toString();
      }

      if (discoveredGameId == null || discoveredGameId.isEmpty) {
        setState(() {
          _currentState = QRValidationState.error;
        });
        CustomSnackBar.showError(context, 'Error: No se pudo obtener el ID del juego');
        return;
      }

      // Actualizar estado local
      setState(() {
        _currentGameId = discoveredGameId;
        if (_isFreeScanMode) {
          _currentGameName = clueData?['title']?.toString() ?? 'Juego Descubierto';
        }
      });

      // Verificar si es colaborativa
      final isCollaborative = response.isCollaborative ??
          (clueData?['isCollaborative'] as bool? ?? false);

      if (isCollaborative) {
        print('🤝 Procesando pista colaborativa');
        await _handleCollaborativeClue(response, clueId, discoveredGameId);
      } else {
        print('👤 Procesando pista individual');
        await _handleRegularClue(clueId, qrProvider, userProvider.currentUser!.id);
      }

    } catch (e) {
      print('💥 Error procesando QR: $e');
      setState(() {
        _currentState = QRValidationState.error;
      });
      CustomSnackBar.showError(context, 'Error procesando código QR: ${e.toString()}');
    }

    // Reset scan flag
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        hasScanned = false;
      }
    });
  }
  */

  Future<void> _handleCollaborativeClue(
      ApiResponse response,
      String clueId,
      String gameId
      ) async {
    print('🤝 Iniciando manejo de pista colaborativa');

    try {
      final clueData = response.data as Map<String, dynamic>?;

      CollaborativeStatusInfo collaborativeStatus;

      if (response.collaborativeStatus != null) {
        collaborativeStatus = response.collaborativeStatus!;
      } else {
        final requiredPlayers = clueData?['requiredPlayers'] as int? ?? 2;
        final timeLimit = clueData?['collaborativeTimeLimit'] as int? ?? 300000;

        collaborativeStatus = CollaborativeStatusInfo(
          currentParticipants: 1,
          requiredParticipants: requiredPlayers,
          playersNeeded: requiredPlayers - 1,
          timeRemainingSeconds: (timeLimit / 1000).round(),
          status: 'waiting',
          canJoin: true,
          message: 'Esperando que más jugadores se unan...',
        );
      }

      final clueTitle = clueData?['title']?.toString() ?? 'Pista Colaborativa';
      final clueDescription = clueData?['description']?.toString() ?? 'Colabora con otros jugadores';

      setState(() {
        _currentState = QRValidationState.validating;
      });

      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (context) => CollaborativeCluePage(
            gameId: gameId,
            clueId: clueId,
            playerId: context.read<UserProvider>().currentUser!.id,
            token: context.read<UserProvider>().token!,
            collaborativeStatus: collaborativeStatus,
            clueTitle: clueTitle,
            clueDescription: clueDescription,
          ),
        ),
      );

      print('🔄 Resultado de CollaborativeCluePage: $result');

    } catch (e) {
      print('💥 Error en _handleCollaborativeClue: $e');
      setState(() {
        _currentState = QRValidationState.error;
      });
      CustomSnackBar.showError(context, 'Error procesando pista colaborativa: ${e.toString()}');
    }

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        hasScanned = false;
      }
    });
  }

  /*
  Future<void> _handleRegularClue(String clueId, QrValidationProvider qrProvider, String userId) async {
    print('👤 Procesando pista individual');

    final success = await qrProvider.validateAndProcessQR(clueId, userId);

    if (success) {
      print('✅ Pista individual procesada exitosamente');

      final gameProgress = qrProvider.getCurrentGameProgress();
      final isGameCompleted = qrProvider.isCurrentGameCompleted();
      final discoveredClue = qrProvider.getLastDiscoveredClue();

      setState(() {
        _currentState = QRValidationState.success;
        _lastResult = ClueValidationResult(
          message: qrProvider.successMessage ?? '¡Pista descubierta correctamente!',
          newPoints: discoveredClue?.pointsValue ?? 100,
          clue: discoveredClue,
        );

        if (gameProgress != null) {
          _completedClues = gameProgress.discoveredClues;
          _totalClues = gameProgress.totalClues;
        }
      });

      String successMessage = qrProvider.successMessage ?? '¡Pista descubierta correctamente!';

      if (gameProgress != null) {
        successMessage += '\nProgreso: ${gameProgress.discoveredClues}/${gameProgress.totalClues} pistas';
      }

      if (isGameCompleted) {
        successMessage += '\n🎉 ¡Juego completado!';
      }

      CustomSnackBar.showSuccess(context, successMessage);

      if (isGameCompleted) {
        _showGameCompletedDialog(discoveredClue, gameProgress);
      }
    } else {
      print('❌ Error procesando pista individual: ${qrProvider.errorMessage}');
      setState(() {
        _currentState = QRValidationState.error;
      });
      CustomSnackBar.showError(context, qrProvider.errorMessage ?? 'Error al validar el código QR');
    }
  }
*/

  String _extractClueIdFromQR(String qrCode) {
    print('📱 Extrayendo ID de pista desde QR: $qrCode');

    final cleanCode = qrCode.trim();

    if (cleanCode.startsWith('CLUE_')) {
      print('✅ ID de pista detectado: $cleanCode');
      return cleanCode;
    }

    if (cleanCode.contains('/clue/')) {
      final parts = cleanCode.split('/clue/');
      if (parts.length > 1) {
        final extractedId = parts[1].split('?').first;
        print('✅ ID extraído de URL: $extractedId');
        return extractedId;
      }
    }

    print('✅ Usando QR completo como ID: $cleanCode');
    return cleanCode;
  }

  void _showGameCompletedDialog(Clue? lastClue, GameProgressData? progress, bool isWinner) {
    print('🎯 Mostrando diálogo de juego completado (isWinner: $isWinner)');

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isWinner ? Icons.emoji_events : Icons.check_circle,
              color: isWinner ? Colors.amber : Colors.green,
              size: 28,
            ),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                isWinner ? '¡GANADOR!' : '¡Juego Completado!',
                style: TextStyle(
                  color: isWinner ? Colors.amber[700] : Colors.green[700],
                  fontWeight: FontWeight.bold,
                  fontSize: isWinner ? 18 : 16,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isWinner) ...[
              SizedBox(width: 4),
              Text('🏆', style: TextStyle(fontSize: 20)),
            ],
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ✅ MENSAJE DIFERENCIADO PARA GANADOR
              Text(
                isWinner
                    ? '🎉 ¡Felicitaciones! Has sido el primero en completar todas las pistas del juego.'
                    : '🎊 ¡Excelente trabajo! Has descubierto todas las pistas disponibles.',
                style: TextStyle(fontSize: 14),
                textAlign: TextAlign.center,
              ),

              if (progress != null) ...[
                SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (isWinner ? Colors.amber : Colors.green).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: (isWinner ? Colors.amber : Colors.green).withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        isWinner ? 'Estadísticas de Victoria' : 'Estadísticas Finales',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isWinner ? Colors.amber[700] : Colors.green[700],
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Pistas: ${progress.discoveredClues}/${progress.totalClues}',
                        style: TextStyle(fontSize: 13),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Progreso: ${progress.progress.toStringAsFixed(1)}%',
                        style: TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],

              // ✅ MENSAJE ADICIONAL PARA GANADOR
              if (isWinner) ...[
                SizedBox(height: 12),
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '👑 ¡Eres el campeón de este juego!',
                    style: TextStyle(
                      color: Colors.amber[700],
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // Cerrar diálogo
                Navigator.of(context).pop(); // Volver a pantalla anterior
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isWinner ? Colors.amber : Colors.green,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                isWinner ? '¡Genial! 🏆' : '¡Excelente! 🎉',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
        actionsPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
        contentPadding: EdgeInsets.fromLTRB(16, 16, 16, 8),
        titlePadding: EdgeInsets.fromLTRB(16, 16, 16, 8),
      ),
    );
  }



  void _toggleFlash() async {
    await controller.toggleTorch();
    setState(() {
      isFlashOn = !isFlashOn;
    });
  }

  void _resetScanner() {
    context.read<QrValidationProvider>().clearMessages();
    setState(() {
      _currentState = QRValidationState.idle;
      _lastResult = null;
    });
    hasScanned = false;
  }

  // ✅ MÉTODO SIMPLIFICADO: Verificar si se puede escanear
  bool _canScanNext() {
    final scannerReady = _currentState == QRValidationState.idle || _currentState == QRValidationState.error;
    final locationReady = _canScan && _currentLocation != null && _currentLocation!.success;

    return scannerReady && locationReady;
  }

  void _showScannerInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Información del Scanner'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ INFORMACIÓN SIMPLIFICADA
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.gps_fixed, color: Colors.blue, size: 16),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Ubicación GPS requerida para validar distancia a las pistas',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue[700],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12),
            if (_isFreeScanMode) ...[
              const Text('Modo: Escaneo Libre'),
              const SizedBox(height: 8),
              const Text(
                'Escanea cualquier pista válida. El backend verificará si estás cerca.',
              ),
            ] else ...[
              Text('Juego: ${_currentGameName}'),
              Text('Progreso: $_completedClues / $_totalClues pistas'),
              const SizedBox(height: 8),
              const Text(
                'Escanea las pistas en orden. El backend verificará distancia y secuencia.',
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _showGameProgress() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Progreso del juego'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_isFreeScanMode) ...[
                const Text(
                  'Modo Escaneo Libre',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Escanea cualquier pista válida.',
                ),
              ] else ...[
                Text(
                  'Pistas completadas: $_completedClues / $_totalClues',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Puntos totales: ${_playerProgress?.totalPoints ?? 0}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: _totalClues > 0 ? (_completedClues / _totalClues) : 0.0,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).primaryColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${_totalClues > 0 ? ((_completedClues / _totalClues) * 100).toInt() : 0}% completado',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }



  @override
  void dispose() {
    controller.dispose();
    LocationService.instance.clearLocationCache();
    super.dispose();
  }
}

// Navegación
void navigateToFreeScanner(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const QRScannerPage(
        playerMode: "free_scan",
      ),
    ),
  );
}

void navigateToGameScanner(BuildContext context, String gameId, String gameName) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => QRScannerPage(
        gameId: gameId,
        gameName: gameName,
        playerMode: "specific_game",
      ),
    ),
  );
}

void navigateToScannerSafe(BuildContext context, String? gameId, String? gameName) {
  if (gameId == null || gameId.isEmpty || gameId == "nada") {
    navigateToFreeScanner(context);
  } else {
    navigateToGameScanner(context, gameId, gameName ?? "Juego");
  }
}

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