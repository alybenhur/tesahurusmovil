// lib/features/sponsor/presentation/widgets/bid_status_chip.dart
import 'package:flutter/material.dart';
import '../../../../shared/models/sponsor_models.dart';

class BidStatusChip extends StatelessWidget {
  final ActiveBid bid;

  const BidStatusChip({
    super.key,
    required this.bid,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getBackgroundColor(),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _getBorderColor()),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getIcon(),
            size: 12,
            color: _getIconColor(),
          ),
          const SizedBox(width: 4),
          Text(
            _getStatusText(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _getTextColor(),
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusText() {
    if (bid.auctionStatus.isClosed) {
      return bid.isWinning ? 'Ganaste' : 'Perdiste';
    }

    if (bid.auctionStatus.isClosingVerySoon && !bid.isWinning) {
      return '¡Urgente!';
    }

    if (bid.isWinning) {
      return 'Ganando';
    }

    if (bid.auctionStatus.isClosingSoon) {
      return 'Por cerrar';
    }

    return 'Superada';
  }

  IconData _getIcon() {
    if (bid.auctionStatus.isClosed) {
      return bid.isWinning ? Icons.emoji_events : Icons.lock;
    }

    if (bid.auctionStatus.isClosingVerySoon && !bid.isWinning) {
      return Icons.flash_on;
    }

    if (bid.isWinning) {
      return Icons.emoji_events;
    }

    if (bid.auctionStatus.isClosingSoon) {
      return Icons.access_time;
    }

    return Icons.trending_down;
  }

  Color _getBackgroundColor() {
    if (bid.auctionStatus.isClosed) {
      return bid.isWinning ? Colors.green[100]! : Colors.grey[100]!;
    }

    if (bid.auctionStatus.isClosingVerySoon && !bid.isWinning) {
      return Colors.red[100]!;
    }

    if (bid.isWinning) {
      return Colors.green[100]!;
    }

    if (bid.auctionStatus.isClosingSoon) {
      return Colors.orange[100]!;
    }

    return Colors.orange[100]!;
  }

  Color _getBorderColor() {
    if (bid.auctionStatus.isClosed) {
      return bid.isWinning ? Colors.green[300]! : Colors.grey[300]!;
    }

    if (bid.auctionStatus.isClosingVerySoon && !bid.isWinning) {
      return Colors.red[300]!;
    }

    if (bid.isWinning) {
      return Colors.green[300]!;
    }

    if (bid.auctionStatus.isClosingSoon) {
      return Colors.orange[300]!;
    }

    return Colors.orange[300]!;
  }

  Color _getIconColor() {
    if (bid.auctionStatus.isClosed) {
      return bid.isWinning ? Colors.green[600]! : Colors.grey[600]!;
    }

    if (bid.auctionStatus.isClosingVerySoon && !bid.isWinning) {
      return Colors.red[600]!;
    }

    if (bid.isWinning) {
      return Colors.green[600]!;
    }

    if (bid.auctionStatus.isClosingSoon) {
      return Colors.orange[600]!;
    }

    return Colors.orange[600]!;
  }

  Color _getTextColor() {
    if (bid.auctionStatus.isClosed) {
      return bid.isWinning ? Colors.green[700]! : Colors.grey[700]!;
    }

    if (bid.auctionStatus.isClosingVerySoon && !bid.isWinning) {
      return Colors.red[700]!;
    }

    if (bid.isWinning) {
      return Colors.green[700]!;
    }

    if (bid.auctionStatus.isClosingSoon) {
      return Colors.orange[700]!;
    }

    return Colors.orange[700]!;
  }
}