// lib/features/sponsor/presentation/widgets/game_card_widget.dart
import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/models/sponsor_models.dart';

class GameCardWidget extends StatelessWidget {
  final AvailableGame game;
  final VoidCallback? onTap;
  final VoidCallback? onActionPressed;

  const GameCardWidget({
    super.key,
    required this.game,
    this.onTap,
    this.onActionPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con tÃ­tulo y estado
              Row(
                children: [
                  Expanded(
                    child: Text(
                      game.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppConstants.primaryColor,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildStatusChip(),
                ],
              ),
              const SizedBox(height: 12),

              // DescripciÃ³n
              Text(
                game.description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[700],
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),

              // InformaciÃ³n bÃ¡sica
              Row(
                children: [
                  _buildInfoChip(
                    Icons.people,
                    '${game.maxPlayers} jugadores',
                    Colors.blue,
                  ),
                  const SizedBox(width: 12),
                  _buildInfoChip(
                    Icons.lightbulb,
                    '${game.collaborativeClues} pistas',
                    Colors.green,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ðŸ†• NUEVO: InformaciÃ³n de pistas colaborativas y pujas
              _buildCluesInfo(),

              // InformaciÃ³n de subasta si existe
              if (game.hasActiveAuction && game.auctionInfo != null) ...[
                const SizedBox(height: 16),
                _buildAuctionInfo(),
              ],

              const SizedBox(height: 16),

              // BotÃ³n de acciÃ³n
              Row(
                children: [
                  Expanded(
                    child: _buildActionButton(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip() {
    if (game.hasActiveAuction) {
      final isClosed = game.auctionInfo != null &&
          DateTime.now().isAfter(game.auctionInfo!.closingDate);

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isClosed ? Colors.red[100] : Colors.orange[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isClosed ? Colors.red[300]! : Colors.orange[300]!,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isClosed ? Icons.lock : Icons.gavel,
              size: 14,
              color: isClosed ? Colors.red[600] : Colors.orange[600],
            ),
            const SizedBox(width: 4),
            Text(
              isClosed ? 'Cerrada' : 'Subasta',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isClosed ? Colors.red[600] : Colors.orange[600],
              ),
            ),
          ],
        ),
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.green[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green[300]!),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.handshake,
              size: 14,
              color: Colors.green[600],
            ),
            const SizedBox(width: 4),
            Text(
              'Disponible',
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
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ðŸ†• NUEVO: Widget para mostrar informaciÃ³n de pistas colaborativas
  Widget _buildCluesInfo() {
    if (game.collaborativeCluesDetails.isEmpty) {
      return const SizedBox.shrink();
    }

    final cluesWithBids = game.cluesWithBids.length;
    final totalClues = game.collaborativeCluesDetails.length;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.insights, size: 16, color: Colors.blue[600]),
              const SizedBox(width: 4),
              Text(
                'Pistas Colaborativas',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Mostrar estado de pujas
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Estado de pujas',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                    ),
                  ),
                  Text(
                    game.biddingStatusDescription,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              _buildBiddingIndicator(cluesWithBids, totalClues),
            ],
          ),

          const SizedBox(height: 8),

          // Lista compacta de pistas
          ...game.collaborativeCluesDetails.take(2).map((clue) =>
              _buildCompactClueInfo(clue)
          ),

          // Mostrar indicador si hay mÃ¡s pistas
          if (game.collaborativeCluesDetails.length > 2) ...[
            const SizedBox(height: 4),
            Text(
              '... y ${game.collaborativeCluesDetails.length - 2} pistas mÃ¡s',
              style: TextStyle(
                fontSize: 11,
                color: Colors.blue[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ðŸ†• NUEVO: Indicador visual del estado de pujas
  Widget _buildBiddingIndicator(int withBids, int total) {
    return Row(
      children: List.generate(total, (index) {
        final hasBid = index < withBids;
        return Container(
          margin: const EdgeInsets.only(left: 2),
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: hasBid ? Colors.orange[600] : Colors.grey[300],
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }

  // ðŸ†• NUEVO: InformaciÃ³n compacta de una pista
  Widget _buildCompactClueInfo(CollaborativeClueDetail clue) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            clue.hasActiveBids ? Icons.monetization_on : Icons.radio_button_unchecked,
            size: 12,
            color: clue.hasActiveBids ? Colors.orange[600] : Colors.grey[500],
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              '${clue.title} (${clue.playersDescription})',
              style: const TextStyle(fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (clue.hasActiveBids) ...[
            const SizedBox(width: 4),
            Text(
              clue.bidInfo.formattedCurrentBid,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.orange[600],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAuctionInfo() {
    final auctionInfo = game.auctionInfo!;
    final isClosingSoon = DateTime.now().add(const Duration(hours: 24))
        .isAfter(auctionInfo.closingDate);
    final isClosed = DateTime.now().isAfter(auctionInfo.closingDate);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.gavel, size: 16, color: Colors.orange[600]),
              const SizedBox(width: 4),
              Text(
                'InformaciÃ³n de Subasta',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Monto inicial',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                    ),
                  ),
                  Text(
                    auctionInfo.formattedStartingAmount,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Cierre',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                    ),
                  ),
                  Text(
                    _formatDate(auctionInfo.closingDate),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: isClosed ? Colors.red[600] :
                      isClosingSoon ? Colors.orange[600] :
                      Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (isClosingSoon && !isClosed) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red[100],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.warning, size: 12, color: Colors.red[600]),
                  const SizedBox(width: 4),
                  Text(
                    'Cerrando pronto',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: Colors.red[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButton(BuildContext context) {
    final isClosed = game.hasActiveAuction &&
        game.auctionInfo != null &&
        DateTime.now().isAfter(game.auctionInfo!.closingDate);

    if (isClosed) {
      return OutlinedButton.icon(
        onPressed: null,
        icon: const Icon(Icons.lock),
        label: const Text('Subasta cerrada'),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.grey,
          side: BorderSide(color: Colors.grey[300]!),
        ),
      );
    }

    // ðŸ†• NUEVO: Texto del botÃ³n basado en si hay pistas disponibles
    String buttonText;
    IconData buttonIcon;

    if (game.hasActiveAuction) {
      if (game.totalActiveBids > 0) {
        buttonText = 'Ver Pistas y Pujar';
        buttonIcon = Icons.visibility;
      } else {
        buttonText = 'Hacer Primera Puja';
        buttonIcon = Icons.gavel;
      }
    } else {
      buttonText = 'Solicitar Patrocinio';
      buttonIcon = Icons.handshake;
    }

    return ElevatedButton.icon(
      onPressed: onActionPressed,
      icon: Icon(buttonIcon),
      label: Text(buttonText),
      style: ElevatedButton.styleFrom(
        backgroundColor: game.hasActiveAuction
            ? Colors.orange[600]
            : AppConstants.primaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
    );
  }

  String _formatCurrency(int amount) {
    return '\$${amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    )}';
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}