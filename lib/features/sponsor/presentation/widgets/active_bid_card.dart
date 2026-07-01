// lib/features/sponsor/presentation/widgets/active_bid_card.dart
import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/models/sponsor_models.dart';
import 'countdown_timer_widget.dart';
import 'bid_status_chip.dart';

class ActiveBidCard extends StatelessWidget {
  final ActiveBid bid;
  final VoidCallback? onUpdateBid;
  final VoidCallback? onViewDetails;

  const ActiveBidCard({
    super.key,
    required this.bid,
    this.onUpdateBid,
    this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: bid.requiresAttention ? 6 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: _getBorderColor(),
          width: bid.requiresAttention ? 2 : 0,
        ),
      ),
      child: InkWell(
        onTap: onViewDetails,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con estado y acciones
              _buildHeader(context),

              const SizedBox(height: 12),

              // Información del juego y pista
              _buildGameInfo(context),

              const SizedBox(height: 12),

              // Estado de pujas
              _buildBidInfo(context),

              const SizedBox(height: 12),

              // Timer y acciones
              _buildFooter(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        // Icono de estado
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _getStatusColor().withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            _getStatusIcon(),
            color: _getStatusColor(),
            size: 20,
          ),
        ),

        const SizedBox(width: 12),

        // Información principal
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                bid.name,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppConstants.primaryColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                bid.clueInfo.title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),

        // Estado de la puja
        BidStatusChip(bid: bid),
      ],
    );
  }

  Widget _buildGameInfo(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: Colors.blue[600]),
              const SizedBox(width: 4),
              Text(
                'Descripción de la Pista',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.blue[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            bid.clueInfo.description,
            style: const TextStyle(fontSize: 13),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildBidInfo(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _getBidInfoBackgroundColor(),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _getBidInfoBorderColor()),
      ),
      child: Column(
        children: [
          // Mi puja vs Puja más alta
          Row(
            children: [
              // Mi puja
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.person,
                          size: 14,
                          color: bid.isWinning ? Colors.green[600] : Colors.orange[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Mi Puja',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    Text(
                      bid.sponsorBid.formattedAmount,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: bid.isWinning ? Colors.green[600] : Colors.orange[600],
                      ),
                    ),
                    Text(
                      bid.sponsorBid.timeAgo,
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),

              // Separador
              Container(
                width: 1,
                height: 40,
                color: Colors.grey[300],
              ),

              // Puja más alta
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'Puja Más Alta',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.emoji_events,
                          size: 14,
                          color: Colors.amber[600],
                        ),
                      ],
                    ),
                    Text(
                      bid.auctionStatus.formattedCurrentHighestBid,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.amber[600],
                      ),
                    ),
                    Text(
                      bid.auctionStatus.currentWinnerName ?? 'Anónimo',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[500],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Información adicional
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                bid.bidStatusDescription,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: _getStatusColor(),
                ),
              ),
              if (!bid.isWinning && !bid.auctionStatus.isClosed) ...[
                Text(
                  'Mín. siguiente: ${bid.auctionStatus.formattedNextMinimumBid}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Row(
      children: [
        // Countdown timer
        Expanded(
          child: CountdownTimerWidget(
            closingDate: bid.auctionStatus.closingDate,
            isWinning: bid.isWinning,
          ),
        ),

        const SizedBox(width: 12),

        // Botón de acción
        _buildActionButton(context),
      ],
    );
  }

  Widget _buildActionButton(BuildContext context) {
    if (bid.auctionStatus.isClosed) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              bid.isWinning ? Icons.emoji_events : Icons.lock,
              size: 16,
              color: bid.isWinning ? Colors.green[600] : Colors.grey[600],
            ),
            const SizedBox(width: 4),
            Text(
              bid.isWinning ? 'Ganaste' : 'Cerrada',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: bid.isWinning ? Colors.green[600] : Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    if (bid.isWinning) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.green[50],
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.green[200]!),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.emoji_events,
              size: 16,
              color: Colors.green[600],
            ),
            const SizedBox(width: 4),
            Text(
              'Ganando',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.green[600],
              ),
            ),
          ],
        ),
      );
    }

    // Botón para actualizar puja
    return ElevatedButton.icon(
      onPressed: bid.canUpdateBid ? onUpdateBid : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: bid.auctionStatus.isClosingVerySoon
            ? Colors.red[600]
            : Colors.orange[600],
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: Icon(
        bid.auctionStatus.isClosingVerySoon
            ? Icons.flash_on
            : Icons.trending_up,
        size: 16,
      ),
      label: Text(
        bid.auctionStatus.isClosingVerySoon
            ? '¡Urgente!'
            : 'Aumentar',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Color _getBorderColor() {
    if (bid.auctionStatus.isClosed) return Colors.grey;
    if (bid.auctionStatus.isClosingVerySoon && !bid.isWinning) return Colors.red;
    if (bid.requiresAttention) return Colors.orange;
    if (bid.isWinning) return Colors.green;
    return Colors.grey[300]!;
  }

  Color _getStatusColor() {
    if (bid.auctionStatus.isClosed) {
      return bid.isWinning ? Colors.green : Colors.grey;
    }
    if (bid.auctionStatus.isClosingVerySoon && !bid.isWinning) return Colors.red;
    if (bid.isWinning) return Colors.green;
    if (!bid.isWinning) return Colors.orange;
    return Colors.grey;
  }

  IconData _getStatusIcon() {
    if (bid.auctionStatus.isClosed) {
      return bid.isWinning ? Icons.emoji_events : Icons.lock;
    }
    if (bid.auctionStatus.isClosingVerySoon && !bid.isWinning) return Icons.flash_on;
    if (bid.isWinning) return Icons.emoji_events;
    if (!bid.isWinning) return Icons.trending_down;
    return Icons.info;
  }

  Color _getBidInfoBackgroundColor() {
    if (bid.auctionStatus.isClosed) {
      return bid.isWinning ? Colors.green[50]! : Colors.grey[50]!;
    }
    if (bid.isWinning) return Colors.green[50]!;
    if (bid.auctionStatus.isClosingVerySoon) return Colors.red[50]!;
    return Colors.orange[50]!;
  }

  Color _getBidInfoBorderColor() {
    if (bid.auctionStatus.isClosed) {
      return bid.isWinning ? Colors.green[200]! : Colors.grey[200]!;
    }
    if (bid.isWinning) return Colors.green[200]!;
    if (bid.auctionStatus.isClosingVerySoon) return Colors.red[200]!;
    return Colors.orange[200]!;
  }
}