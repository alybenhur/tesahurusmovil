// lib/shared/widgets/game_status_chip.dart
import 'package:flutter/material.dart';
import '../models/game_models.dart';

class GameStatusChip extends StatelessWidget {
  final GameStatus status;
  final bool showIcon;

  const GameStatusChip({
    Key? key,
    required this.status,
    this.showIcon = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: showIcon ? Icon(
        _getStatusIcon(),
        size: 16,
        color: Colors.white,
      ) : null,
      label: Text(
        _getStatusText(),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
      backgroundColor: _getStatusColor(),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
  }

  String _getStatusText() {
    switch (status) {
      case GameStatus.waiting:
        return 'Esperando';
      case GameStatus.active:
        return 'Activo';
      case GameStatus.paused:
        return 'Pausado';
      case GameStatus.completed:
        return 'Completado';
      case GameStatus.cancelled:
        return 'Cancelado';
    }
  }

  IconData _getStatusIcon() {
    switch (status) {
      case GameStatus.waiting:
        return Icons.hourglass_empty;
      case GameStatus.active:
        return Icons.play_arrow;
      case GameStatus.paused:
        return Icons.pause;
      case GameStatus.completed:
        return Icons.check_circle;
      case GameStatus.cancelled:
        return Icons.cancel;
    }
  }

  Color _getStatusColor() {
    switch (status) {
      case GameStatus.waiting:
        return Colors.orange;
      case GameStatus.active:
        return Colors.green;
      case GameStatus.paused:
        return Colors.amber;
      case GameStatus.completed:
        return Colors.blue;
      case GameStatus.cancelled:
        return Colors.red;
    }
  }
}