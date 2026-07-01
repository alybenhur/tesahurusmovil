import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/clue_models.dart';
import '../../features/game/presentation/providers/collaborative_clue_provider.dart';
import '../services/collaborative_clue_api_service.dart' hide CollaborativeClueStatus;
import '../widgets/loading_widget.dart';

class CollaborativeClueDialog extends StatefulWidget {
  final Clue clue;
  final String gameId;
  final String playerId;

  const CollaborativeClueDialog({
    Key? key,
    required this.clue,
    required this.gameId,
    required this.playerId,
  }) : super(key: key);

  static Future<void> show({
    required BuildContext context,
    required Clue clue,
    required String gameId,
    required String playerId,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => CollaborativeClueDialog(
        clue: clue,
        gameId: gameId,
        playerId: playerId,
      ),
    );
  }

  @override
  State<CollaborativeClueDialog> createState() => _CollaborativeClueDialogState();
}

class _CollaborativeClueDialogState extends State<CollaborativeClueDialog>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late AnimationController _rippleController;

  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rippleAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadInitialData();
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _rippleController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );

    _rippleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _rippleController, curve: Curves.easeOut),
    );

    _fadeController.forward();
    _scaleController.forward();
  }

  void _loadInitialData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // ✅ CORRECCIÓN: Validar que clue.id no sea null
      final clueId = widget.clue.id;
      if (clueId == null || clueId.isEmpty) {
        print('❌ Error: clue.id es null o vacío');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error: ID de pista inválido'),
              backgroundColor: Colors.red,
            ),
          );
          Navigator.of(context).pop();
        }
        return;
      }

      final provider = context.read<CollaborativeClueProvider>();
      provider.refreshCollaborativeStatus(widget.gameId, clueId);
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    _rippleController.dispose();
    super.dispose();
  }

  // ✅ Getter seguro para clueId
  String get _clueId => widget.clue.id ?? '';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnimation.value,
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _scaleAnimation.value,
                  child: _buildDialogContent(),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildDialogContent() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Consumer<CollaborativeClueProvider>(
        builder: (context, provider, child) {
          final status = provider.getCollaborativeStatus(_clueId);

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(status),
              _buildContent(status, provider),
              _buildActions(status, provider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(CollaborativeClueStatus? status) {
    Color headerColor = Colors.blue;
    IconData headerIcon = Icons.group_work;
    String statusText = 'Pista Colaborativa';

    if (status != null) {
      switch (status.state) {
        case CollaborativeClueState.waiting:
          headerColor = Colors.orange;
          headerIcon = Icons.hourglass_empty;
          statusText = 'Esperando jugadores';
          break;
        case CollaborativeClueState.active:
          headerColor = Colors.blue;
          headerIcon = Icons.group_work;
          statusText = 'En progreso';
          break;
        case CollaborativeClueState.completed:
          headerColor = Colors.green;
          headerIcon = Icons.check_circle;
          statusText = '¡Completada!';
          break;
        case CollaborativeClueState.expired:
          headerColor = Colors.red;
          headerIcon = Icons.timer_off;
          statusText = 'Tiempo agotado';
          break;
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: headerColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              if (status?.state == CollaborativeClueState.active)
                AnimatedBuilder(
                  animation: _rippleAnimation,
                  builder: (context, child) {
                    return CustomPaint(
                      size: const Size(60, 60),
                      painter: RipplePainter(
                        animation: _rippleAnimation,
                        color: Colors.white.withOpacity(0.3),
                      ),
                    );
                  },
                ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  headerIcon,
                  size: 32,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            widget.clue.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            statusText,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(CollaborativeClueStatus? status, CollaborativeClueProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildClueDescription(),
          if (status != null) ...[
            const SizedBox(height: 20),
            _buildProgressIndicator(status),
            const SizedBox(height: 16),
            _buildTimer(status, provider),
            const SizedBox(height: 16),
            _buildPlayersList(status),
          ],
          if (status == null) ...[
            const SizedBox(height: 20),
            const Center(child: LoadingWidget()),
          ],
        ],
      ),
    );
  }

  Widget _buildClueDescription() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Descripción:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.clue.description,
            style: const TextStyle(fontSize: 16),
          ),
          if (widget.clue.hint != null) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  size: 16,
                  color: Colors.amber[700],
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    widget.clue.hint!,
                    style: TextStyle(
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      color: Colors.amber[700],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProgressIndicator(CollaborativeClueStatus status) {
    final progress = status.currentReadings / status.requiredReadings;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Progreso de lecturas:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${status.currentReadings}/${status.requiredReadings}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey.withOpacity(0.3),
            valueColor: AlwaysStoppedAnimation<Color>(
              progress >= 1.0 ? Colors.green : Colors.blue,
            ),
            minHeight: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildTimer(CollaborativeClueStatus status, CollaborativeClueProvider provider) {
    if (status.state == CollaborativeClueState.waiting || status.timeRemainingMs == null) {
      return const SizedBox.shrink();
    }

    final timeFormatted = provider.getFormattedTimeRemaining(_clueId);
    final isUrgent = status.timeRemainingMs != null && status.timeRemainingMs! < 60000;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUrgent ? Colors.red.withOpacity(0.1) : Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isUrgent ? Colors.red.withOpacity(0.3) : Colors.blue.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.timer,
            color: isUrgent ? Colors.red : Colors.blue,
            size: 24,
          ),
          const SizedBox(width: 12),
          Column(
            children: [
              Text(
                'Tiempo restante:',
                style: TextStyle(
                  fontSize: 14,
                  color: isUrgent ? Colors.red : Colors.blue,
                ),
              ),
              Text(
                timeFormatted,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isUrgent ? Colors.red : Colors.blue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlayersList(CollaborativeClueStatus status) {
    if (status.readingPlayerIds.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Jugadores participantes:',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        ...status.readingPlayerIds.map((playerId) {
          final isCurrentPlayer = playerId == widget.playerId;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isCurrentPlayer
                  ? Colors.blue.withOpacity(0.1)
                  : Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isCurrentPlayer
                    ? Colors.blue.withOpacity(0.3)
                    : Colors.grey.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: isCurrentPlayer ? Colors.blue : Colors.grey,
                  child: const Icon(
                    Icons.person,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isCurrentPlayer ? 'Tú' : 'Jugador ${playerId.substring(0, 8)}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isCurrentPlayer ? FontWeight.w600 : FontWeight.normal,
                      color: isCurrentPlayer ? Colors.blue : Colors.grey[700],
                    ),
                  ),
                ),
                if (isCurrentPlayer)
                  const Icon(
                    Icons.star,
                    size: 16,
                    color: Colors.blue,
                  ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildActions(CollaborativeClueStatus? status, CollaborativeClueProvider provider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.05),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Column(
        children: [
          if (status != null) _buildActionButton(status, provider),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cerrar'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(CollaborativeClueStatus status, CollaborativeClueProvider provider) {
    final hasPlayerRead = provider.hasPlayerReadClue(_clueId, widget.playerId);

    String buttonText;
    VoidCallback? onPressed;
    Color? buttonColor;
    IconData? icon;

    switch (status.state) {
      case CollaborativeClueState.waiting:
        buttonText = 'Leer Pista';
        icon = Icons.visibility;
        buttonColor = Colors.blue;
        onPressed = () => _readClue(provider);
        break;

      case CollaborativeClueState.active:
        if (hasPlayerRead) {
          buttonText = 'Esperando otros jugadores...';
          icon = Icons.hourglass_bottom;
          buttonColor = Colors.orange;
          onPressed = null;
        } else {
          buttonText = 'Unirse al grupo';
          icon = Icons.group_add;
          buttonColor = Colors.green;
          onPressed = () => _readClue(provider);
        }
        break;

      case CollaborativeClueState.completed:
        buttonText = '¡Pista Completada!';
        icon = Icons.check_circle;
        buttonColor = Colors.green;
        onPressed = null;
        break;

      case CollaborativeClueState.expired:
        if (status.canStartNewAttempt) {
          buttonText = 'Comenzar Nuevo Intento';
          icon = Icons.refresh;
          buttonColor = Colors.blue;
          onPressed = () => _readClue(provider);
        } else {
          buttonText = 'Tiempo Agotado';
          icon = Icons.timer_off;
          buttonColor = Colors.red;
          onPressed = null;
        }
        break;
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: provider.isLoading ? null : onPressed,
        icon: provider.isLoading
            ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
        )
            : Icon(icon),
        label: Text(buttonText),
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 2,
        ),
      ),
    );
  }

  Future<void> _readClue(CollaborativeClueProvider provider) async {
    final currentStatus = provider.getCollaborativeStatus(_clueId);
    if (currentStatus?.state == CollaborativeClueState.waiting) {
      _rippleController.repeat();
    }

    final response = await provider.readCollaborativeClue(
      gameId: widget.gameId,
      clueId: _clueId,
      playerId: widget.playerId,
    );

    if (response != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  response.wasCompleted ? Icons.check_circle : Icons.info,
                  color: Colors.white,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(response.message)),
              ],
            ),
            backgroundColor: response.wasCompleted ? Colors.green : Colors.blue,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }

      if (response.wasCompleted && mounted) {
        _showCompletionCelebration();
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) Navigator.of(context).pop();
        });
      }
    } else if (provider.error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(child: Text(provider.error!)),
            ],
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showCompletionCelebration() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const CompletionCelebrationDialog(),
    );
  }
}

class RipplePainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;

  RipplePainter({required this.animation, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    for (int i = 0; i < 3; i++) {
      final progress = (animation.value + (i * 0.3)) % 1.0;
      final radius = maxRadius * progress;
      final opacity = (1.0 - progress) * 0.6;

      final paint = Paint()
        ..color = color.withOpacity(opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(RipplePainter oldDelegate) {
    return oldDelegate.animation.value != animation.value;
  }
}

class CompletionCelebrationDialog extends StatefulWidget {
  const CompletionCelebrationDialog({Key? key}) : super(key: key);

  @override
  State<CompletionCelebrationDialog> createState() => _CompletionCelebrationDialogState();
}

class _CompletionCelebrationDialogState extends State<CompletionCelebrationDialog>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    ));

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.5,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _controller.forward();

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Transform.rotate(
              angle: _rotationAnimation.value,
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 48,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}