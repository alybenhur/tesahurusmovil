// widgets/collaborative_clue_widget.dart - VERSIÓN FINAL CORREGIDA
import 'package:flutter/material.dart';
import 'dart:async';
import '/shared/models/clue_models.dart';
import '/shared/models/api_response.dart';
import '/shared/services/clue_api_service.dart';

class CollaborativeClueWidget extends StatefulWidget {
  final String gameId;
  final String clueId;
  final String playerId;
  final String token;
  final CollaborativeStatusInfo initialStatus;
  final VoidCallback? onCompleted;
  final VoidCallback? onExpired;
  final VoidCallback? onError;

  const CollaborativeClueWidget({
    Key? key,
    required this.gameId,
    required this.clueId,
    required this.playerId,
    required this.token,
    required this.initialStatus,
    this.onCompleted,
    this.onExpired,
    this.onError,
  }) : super(key: key);

  @override
  _CollaborativeClueWidgetState createState() => _CollaborativeClueWidgetState();
}

class _CollaborativeClueWidgetState extends State<CollaborativeClueWidget>
    with TickerProviderStateMixin {
  late CollaborativeStatusInfo _status;
  Timer? _pollingTimer;
  late AnimationController _progressController;
  late AnimationController _pulseController;
  bool _isLoading = false;
  bool _isManualRefresh = false;
  String? _errorMessage;

  // ✅ Getter para convertir segundos a minutos
  int get _timeRemainingMinutes => (_status.timeRemainingSeconds / 60).floor();

  // ✅ Getter para jugadores faltantes
  int get _playersNeeded => _status.requiredParticipants - _status.currentParticipants;

  @override
  void initState() {
    super.initState();

    print('🎮 CollaborativeClueWidget initialized:');
    print('  - gameId: "${widget.gameId}"');
    print('  - clueId: "${widget.clueId}"');
    print('  - playerId: "${widget.playerId}"');

    if (widget.gameId == "nada" || widget.gameId.isEmpty) {
      print('❌ CRITICAL ERROR: GameID inválido');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.onError?.call();
        }
      });
      return;
    }

    _status = widget.initialStatus;

    _progressController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );

    _startPolling();
    _pulseController.repeat(reverse: true);
    _updateProgressAnimation();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _progressController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _startPolling() {
    _pollingTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      _fetchCollaborativeStatus();
    });
  }

  void _updateProgressAnimation() {
    final progress = _status.currentParticipants / _status.requiredParticipants;
    _progressController.animateTo(progress);
  }

  Future<void> _fetchCollaborativeStatus({bool isManualRefresh = false}) async {
    if (_isLoading) return;

    if (widget.gameId.isEmpty || widget.gameId == "nada") {
      print('❌ GameID inválido en _fetchCollaborativeStatus');
      setState(() {
        _errorMessage = 'ID de juego inválido';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _isManualRefresh = isManualRefresh;
      _errorMessage = null;
    });

    try {
      final response = await ClueApiService.getCollaborativeStatus(
        widget.gameId,
        widget.clueId,
        widget.token,
      );

      if (response.isSuccess && response.data != null) {
        final newStatus = response.data!;

        setState(() {
          _status = newStatus;
        });

        _updateProgressAnimation();

        if (_status.isCompleted) {
          _handleCompleted();
        } else if (_status.isExpired) {
          _handleExpired();
        }
      } else {
        setState(() {
          _errorMessage = response.message ?? 'Error al obtener estado';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error de conexión: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
        _isManualRefresh = false;
      });
    }
  }

  void _handleCompleted() {
    _pollingTimer?.cancel();
    _pulseController.stop();
    _progressController.animateTo(1.0);
    widget.onCompleted?.call();
  }

  void _handleExpired() {
    _pollingTimer?.cancel();
    _pulseController.stop();
    widget.onExpired?.call();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 600;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _getStatusColor().withOpacity(0.1),
              _getStatusColor().withOpacity(0.05),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: screenHeight - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
              ),
              child: Padding(
                padding: EdgeInsets.all(isSmallScreen ? 16.0 : 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '🤝 Pista Colaborativa',
                      style: TextStyle(
                        fontSize: isSmallScreen ? 20 : 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                    SizedBox(height: isSmallScreen ? 4 : 8),
                    Text(
                      _getStatusText(),
                      style: TextStyle(
                        fontSize: isSmallScreen ? 14 : 16,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: isSmallScreen ? 16 : 24),
                    _buildMainProgress(isSmallScreen),
                    SizedBox(height: isSmallScreen ? 16 : 24),
                    _buildTimeInfo(isSmallScreen),
                    SizedBox(height: isSmallScreen ? 16 : 24),
                    _buildParticipantsInfo(isSmallScreen),
                    SizedBox(height: isSmallScreen ? 12 : 16),
                    _buildStatusMessages(isSmallScreen),
                    if (_errorMessage != null) ...[
                      SizedBox(height: isSmallScreen ? 8 : 12),
                      _buildErrorMessage(),
                    ],
                    SizedBox(height: isSmallScreen ? 16 : 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _fetchCollaborativeStatus(isManualRefresh: true),
        backgroundColor: _getStatusColor(),
        child: _isManualRefresh
            ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        )
            : const Icon(Icons.refresh, color: Colors.white),
      ),
    );
  }

  Widget _buildMainProgress(bool isSmallScreen) {
    final size = isSmallScreen ? 160.0 : 200.0;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey.shade100,
              border: Border.all(color: Colors.grey.shade300, width: 2),
            ),
          ),
          AnimatedBuilder(
            animation: _progressController,
            builder: (context, child) {
              return SizedBox(
                width: size - 8,
                height: size - 8,
                child: CircularProgressIndicator(
                  value: _progressController.value,
                  strokeWidth: isSmallScreen ? 6 : 8,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation<Color>(_getStatusColor()),
                ),
              );
            },
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  final scale = 1.0 + (_pulseController.value * 0.1);
                  return Transform.scale(
                    scale: scale,
                    child: Icon(
                      _getStatusIcon(),
                      size: isSmallScreen ? 36 : 48,
                      color: _getStatusColor(),
                    ),
                  );
                },
              ),
              SizedBox(height: isSmallScreen ? 8 : 12),
              Text(
                '${_status.currentParticipants}/${_status.requiredParticipants}',
                style: TextStyle(
                  fontSize: isSmallScreen ? 26 : 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'jugadores',
                style: TextStyle(
                  fontSize: isSmallScreen ? 12 : 14,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeInfo(bool isSmallScreen) {
    if (_timeRemainingMinutes <= 0) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? 16 : 20,
        vertical: isSmallScreen ? 8 : 12,
      ),
      decoration: BoxDecoration(
        color: _getStatusColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _getStatusColor().withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer, color: _getStatusColor(), size: isSmallScreen ? 18 : 20),
          const SizedBox(width: 8),
          Text(
            '$_timeRemainingMinutes',
            style: TextStyle(
              fontSize: isSmallScreen ? 16 : 18,
              fontWeight: FontWeight.bold,
              color: _getStatusColor(),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            _timeRemainingMinutes == 1 ? 'minuto' : 'minutos',
            style: TextStyle(fontSize: isSmallScreen ? 12 : 14, color: _getStatusColor()),
          ),
          const SizedBox(width: 4),
          Text(
            'restante${_timeRemainingMinutes == 1 ? '' : 's'}',
            style: TextStyle(fontSize: isSmallScreen ? 12 : 14, color: _getStatusColor()),
          ),
        ],
      ),
    );
  }

  Widget _buildParticipantsInfo(bool isSmallScreen) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.group, color: Colors.deepPurple, size: isSmallScreen ? 18 : 20),
                const SizedBox(width: 8),
                Text(
                  'Progreso Colaborativo',
                  style: TextStyle(fontSize: isSmallScreen ? 14 : 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(height: isSmallScreen ? 12 : 16),
            LinearProgressIndicator(
              value: _status.currentParticipants / _status.requiredParticipants,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(_getStatusColor()),
            ),
            SizedBox(height: isSmallScreen ? 8 : 12),
            if (_playersNeeded > 0)
              Text(
                'Faltan $_playersNeeded jugador${_playersNeeded == 1 ? '' : 'es'} más',
                style: TextStyle(
                  fontSize: isSmallScreen ? 12 : 14,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              )
            else
              Text(
                '¡Todos los jugadores necesarios se han unido!',
                style: TextStyle(
                  fontSize: isSmallScreen ? 12 : 14,
                  color: Colors.green.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusMessages(bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      decoration: BoxDecoration(
        color: _getStatusColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _getStatusColor().withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(_getStatusIcon(), color: _getStatusColor(), size: isSmallScreen ? 18 : 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _status.message.isNotEmpty ? _status.message : _getDefaultStatusMessage(),
              style: TextStyle(
                fontSize: isSmallScreen ? 12 : 14,
                fontWeight: FontWeight.w500,
                color: _darkenColor(_getStatusColor()),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade600),
          const SizedBox(width: 8),
          Expanded(
            child: Text(_errorMessage!, style: TextStyle(fontSize: 12, color: Colors.red.shade800)),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor() {
    if (_status.isWaiting) return Colors.orange.shade600;
    if (_status.isCompleted) return Colors.green.shade600;
    if (_status.isExpired) return Colors.red.shade600;
    return Colors.blue.shade600;
  }

  IconData _getStatusIcon() {
    if (_status.isWaiting) return Icons.group_add;
    if (_status.isCompleted) return Icons.check_circle;
    if (_status.isExpired) return Icons.timer_off;
    return Icons.group_work;
  }

  String _getStatusText() {
    if (_status.isWaiting) return 'Esperando que más jugadores se unan';
    if (_status.isCompleted) return '¡Pista completada exitosamente!';
    if (_status.isExpired) return 'Se agotó el tiempo';
    return 'Pista colaborativa en progreso';
  }

  String _getDefaultStatusMessage() {
    if (_status.isWaiting) return 'Esperando más jugadores...';
    if (_status.isCompleted) return '¡Pista descubierta por el grupo!';
    if (_status.isExpired) return 'Tiempo agotado. La pista se ha reiniciado.';
    return 'Pista colaborativa activa...';
  }

  Color _darkenColor(Color color) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness * 0.7).clamp(0.0, 1.0)).toColor();
  }
}