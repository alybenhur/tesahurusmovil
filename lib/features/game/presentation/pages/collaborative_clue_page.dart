// game/presentation/pages/collaborative_clue_page.dart - VERSIÓN MEJORADA
import 'package:flutter/material.dart';
import '../../../../shared/widgets/collaborative_clue_widget.dart';
import '../../../../shared/models/clue_models.dart';

class CollaborativeCluePage extends StatefulWidget {
  final String gameId;
  final String clueId;
  final String playerId;
  final String token;
  final CollaborativeStatusInfo collaborativeStatus;
  final String clueTitle;
  final String clueDescription;

  const CollaborativeCluePage({
    Key? key,
    required this.gameId,
    required this.clueId,
    required this.playerId,
    required this.token,
    required this.collaborativeStatus,
    required this.clueTitle,
    required this.clueDescription,
  }) : super(key: key);

  @override
  State<CollaborativeCluePage> createState() => _CollaborativeCluePageState();
}

class _CollaborativeCluePageState extends State<CollaborativeCluePage> {
  bool _hasShownResult = false;
  bool _isPageActive = true;

  @override
  void initState() {
    super.initState();

    print('🤝 CollaborativeCluePage iniciada:');
    print('  - gameId: ${widget.gameId}');
    print('  - clueId: ${widget.clueId}');
    print('  - playerId: ${widget.playerId}');
    print('  - clueTitle: ${widget.clueTitle}');
    print('  - clueDescription: ${widget.clueDescription}');
    print('  - collaborativeStatus: ${widget.collaborativeStatus}');
  }

  @override
  void dispose() {
    _isPageActive = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Confirmar si el usuario quiere salir
        return await _showExitConfirmation(context) ?? false;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text(
            widget.clueTitle,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              final shouldExit = await _showExitConfirmation(context);
              if (shouldExit == true) {
                Navigator.of(context).pop(null);
              }
            },
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: _showClueInfo,
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Header con información de la pista
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Colors.deepPurple,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.group_work,
                      size: 48,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.clueDescription,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Se necesitan ${widget.collaborativeStatus.requiredParticipants} jugadores',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Widget colaborativo principal
              Expanded(
                child: CollaborativeClueWidget(
                  gameId: widget.gameId,
                  clueId: widget.clueId,
                  playerId: widget.playerId,
                  token: widget.token,
                  initialStatus: widget.collaborativeStatus,
                  onCompleted: () => _handleCompleted(context),
                  onExpired: () => _handleExpired(context),
                  onError: () => _handleError(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  String _getStatusText(CollaborativeStatusInfo status) {
    if (status.isCompleted) return 'Completada';
    if (status.isExpired) return 'Expirada';
    if (status.isWaiting) return 'Esperando jugadores';
    return status.status; // Usar directamente el campo status
  }

  void _handleCompleted(BuildContext context) {
    if (_hasShownResult || !_isPageActive) return;
    _hasShownResult = true;

    print('✅ Pista colaborativa completada exitosamente');

    // Mostrar diálogo de éxito y navegar de vuelta
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 32),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                '¡Pista Descubierta!',
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¡Excelente trabajo en equipo! Todos los jugadores han escaneado la pista a tiempo.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.emoji_events, color: Colors.green, size: 32),
                  const SizedBox(height: 8),
                  Text(
                    '${widget.clueTitle} completada',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Trabajo colaborativo exitoso con ${widget.collaborativeStatus.requiredParticipants} jugadores',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.green.shade700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // Cerrar diálogo
                Navigator.of(context).pop(true); // Volver al scanner con éxito
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Continuar',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleExpired(BuildContext context) {
    if (_hasShownResult || !_isPageActive) return;
    _hasShownResult = true;

    print('⏰ Pista colaborativa expirada');

    // Mostrar diálogo de tiempo agotado
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.timer_off, color: Colors.red, size: 32),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Tiempo Agotado',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Se agotó el tiempo para completar la pista colaborativa. La pista se ha reiniciado y pueden intentar nuevamente.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.refresh, color: Colors.orange),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pueden volver a escanear el código QR para intentar de nuevo',
                      style: TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.lightbulb_outline, color: Colors.blue, size: 24),
                  const SizedBox(height: 8),
                  const Text(
                    'Consejo:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Coordinen mejor entre los ${widget.collaborativeStatus.requiredParticipants} jugadores para escanear al mismo tiempo.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.blue,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Cerrar diálogo
                Navigator.of(context).pop(false); // Volver al scanner
              },
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Intentar Nuevamente',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleError(BuildContext context) {
    if (!_isPageActive) return;

    print('❌ Error en pista colaborativa');

    // Mostrar mensaje de error
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.error, color: Colors.white),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Error en la pista colaborativa. Intenta nuevamente.',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        action: SnackBarAction(
          label: 'Reintentar',
          textColor: Colors.white,
          onPressed: () {
            // Aquí podrías agregar lógica para reintentar
            print('🔄 Reintentando pista colaborativa');
          },
        ),
      ),
    );
  }

  Future<bool?> _showExitConfirmation(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.orange),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Salir de Pista Colaborativa',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¿Estás seguro de que quieres salir?',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Si abandonas ahora, los otros jugadores tendrán que esperar a que alguien más se una para completar la pista.',
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info, color: Colors.blue, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Participantes actuales: ${widget.collaborativeStatus.currentParticipants}/${widget.collaborativeStatus.requiredParticipants}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.blue,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'Cancelar',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text(
              'Salir',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showClueInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.info, color: Colors.blue),
            SizedBox(width: 8),
            Text('Información de la Pista'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoRow('Título:', widget.clueTitle),
              const SizedBox(height: 8),
              _buildInfoRow('Descripción:', widget.clueDescription),
              const SizedBox(height: 8),
              _buildInfoRow('Jugadores requeridos:', '${widget.collaborativeStatus.requiredParticipants}'),
              const SizedBox(height: 8),
              _buildInfoRow('Participantes actuales:', '${widget.collaborativeStatus.currentParticipants}'),
              const SizedBox(height: 8),
              _buildInfoRow('Tiempo límite:', '${widget.collaborativeStatus.timeRemainingSeconds} segundos'),
              const SizedBox(height: 8),
              _buildInfoRow('Estado:', _getStatusText(widget.collaborativeStatus)),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.group_work, color: Colors.blue, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Pista Colaborativa',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Esta es una pista colaborativa. Necesitas esperar a que otros jugadores se unan para completarla. Cuando todos hayan escaneado el código QR dentro del tiempo límite, la pista se desbloqueará automáticamente.',
                      style: TextStyle(
                        fontStyle: FontStyle.italic,
                        color: Colors.blue,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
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

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey,
              fontSize: 13,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}

