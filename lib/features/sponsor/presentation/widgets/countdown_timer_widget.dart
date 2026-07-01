// lib/features/sponsor/presentation/widgets/countdown_timer_widget.dart
import 'dart:async';
import 'package:flutter/material.dart';

class CountdownTimerWidget extends StatefulWidget {
  final DateTime closingDate;
  final bool isWinning;

  const CountdownTimerWidget({
    super.key,
    required this.closingDate,
    required this.isWinning,
  });

  @override
  State<CountdownTimerWidget> createState() => _CountdownTimerWidgetState();
}

class _CountdownTimerWidgetState extends State<CountdownTimerWidget> {
  Timer? _timer;
  Duration _timeRemaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _updateTimeRemaining();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        _updateTimeRemaining();
      } else {
        timer.cancel();
      }
    });
  }

  void _updateTimeRemaining() {
    final now = DateTime.now();
    final difference = widget.closingDate.difference(now);

    setState(() {
      _timeRemaining = difference.isNegative ? Duration.zero : difference;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_timeRemaining == Duration.zero) {
      return _buildClosedIndicator();
    }

    return _buildCountdownDisplay();
  }

  Widget _buildClosedIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.lock,
            size: 14,
            color: Colors.grey[600],
          ),
          const SizedBox(width: 4),
          Text(
            'Cerrada',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountdownDisplay() {
    final color = _getTimerColor();
    final icon = _getTimerIcon();
    final text = _getFormattedTime();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Color _getTimerColor() {
    if (_timeRemaining.inMinutes <= 30) {
      return Colors.red;
    } else if (_timeRemaining.inHours <= 2) {
      return Colors.orange;
    } else if (_timeRemaining.inHours <= 24) {
      return Colors.amber;
    } else {
      return widget.isWinning ? Colors.green : Colors.blue;
    }
  }

  IconData _getTimerIcon() {
    if (_timeRemaining.inMinutes <= 30) {
      return Icons.flash_on;
    } else if (_timeRemaining.inHours <= 2) {
      return Icons.warning;
    } else {
      return Icons.access_time;
    }
  }

  String _getFormattedTime() {
    if (_timeRemaining.inDays > 0) {
      final days = _timeRemaining.inDays;
      final hours = _timeRemaining.inHours % 24;
      return '${days}d ${hours}h';
    } else if (_timeRemaining.inHours > 0) {
      final hours = _timeRemaining.inHours;
      final minutes = _timeRemaining.inMinutes % 60;
      return '${hours}h ${minutes}m';
    } else {
      final minutes = _timeRemaining.inMinutes;
      final seconds = _timeRemaining.inSeconds % 60;
      return '${minutes}m ${seconds}s';
    }
  }
}