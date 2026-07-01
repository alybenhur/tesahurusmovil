// lib/features/sponsor/presentation/widgets/collaborative_clues_detail_widget.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/models/sponsor_models.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../../auth/presentation/providers/user_provider.dart';
import '../providers/sponsor_provider.dart';
import 'bid_confirmation_dialog.dart';

class CollaborativeCluesDetailWidget extends StatefulWidget {
  final AvailableGame game;

  const CollaborativeCluesDetailWidget({
    super.key,
    required this.game,
  });

  @override
  State<CollaborativeCluesDetailWidget> createState() => _CollaborativeCluesDetailWidgetState();
}

class _CollaborativeCluesDetailWidgetState extends State<CollaborativeCluesDetailWidget> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          _buildHeader(),

          // Content
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // InformaciÃ³n del juego
                  _buildGameInfo(),
                  const SizedBox(height: 24),

                  // InformaciÃ³n de subasta general
                  if (widget.game.hasActiveAuction && widget.game.auctionInfo != null) ...[
                    _buildAuctionGeneralInfo(),
                    const SizedBox(height: 24),
                  ],

                  // Lista de pistas colaborativas
                  _buildCluesList(),

                  const SizedBox(height: 80), // Espacio para los botones fijos
                ],
              ),
            ),
          ),

          // Botones de acciÃ³n fijos
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppConstants.primaryColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.game.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${widget.game.collaborativeCluesDetails.length} pistas colaborativas disponibles',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'InformaciÃ³n del Juego',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(widget.game.description),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildInfoChip(Icons.people, '${widget.game.maxPlayers} jugadores', Colors.blue),
              const SizedBox(width: 12),
              _buildInfoChip(Icons.calendar_today, _formatDate(widget.game.createdAt), Colors.green),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAuctionGeneralInfo() {
    final auctionInfo = widget.game.auctionInfo!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.gavel, color: Colors.orange[600], size: 20),
              const SizedBox(width: 8),
              Text(
                'InformaciÃ³n General de Subasta',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.orange[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildAuctionDetail('Monto Base', auctionInfo.formattedStartingAmount),
              ),
              Expanded(
                child: _buildAuctionDetail('Incremento', auctionInfo.formattedIncrementValue),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildAuctionDetail('Fecha de Cierre', auctionInfo.formattedClosingDate),

          // Estado de la subasta
          const SizedBox(height: 12),
          _buildAuctionStatus(auctionInfo),
        ],
      ),
    );
  }

  Widget _buildAuctionDetail(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildAuctionStatus(AuctionInfo auctionInfo) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (auctionInfo.isClosed) {
      statusColor = Colors.red;
      statusText = 'Subasta cerrada';
      statusIcon = Icons.lock;
    } else if (auctionInfo.isClosingSoon) {
      statusColor = Colors.orange;
      statusText = 'Cerrando en ${auctionInfo.hoursRemaining} horas';
      statusIcon = Icons.warning;
    } else {
      statusColor = Colors.green;
      statusText = 'Subasta activa - ${auctionInfo.daysRemaining} dÃ­as restantes';
      statusIcon = Icons.check_circle;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(statusIcon, size: 16, color: statusColor),
          const SizedBox(width: 8),
          Text(
            statusText,
            style: TextStyle(
              color: statusColor,
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCluesList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pistas Colaborativas',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppConstants.primaryColor,
          ),
        ),
        const SizedBox(height: 16),

        ...widget.game.collaborativeCluesDetails.map((clue) =>
            _buildClueCard(clue)
        ),
      ],
    );
  }

  Widget _buildClueCard(CollaborativeClueDetail clue) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: clue.hasActiveBids ? Colors.orange[200]! : Colors.grey[200]!,
          width: clue.hasActiveBids ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header de la pista
          Row(
            children: [
              Expanded(
                child: Text(
                  clue.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppConstants.primaryColor,
                  ),
                ),
              ),
              _buildClueStatusChip(clue),
            ],
          ),
          const SizedBox(height: 12),

          // InformaciÃ³n de jugadores requeridos
          Row(
            children: [
              Icon(Icons.people, size: 16, color: Colors.blue[600]),
              const SizedBox(width: 4),
              Text(
                'Requiere ${clue.playersDescription}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.blue[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // InformaciÃ³n de puja
          _buildBidInfo(clue),

          const SizedBox(height: 16),

          // BotÃ³n de acciÃ³n
          _buildClueActionButton(clue),
        ],
      ),
    );
  }

  Widget _buildClueStatusChip(CollaborativeClueDetail clue) {
    if (clue.hasActiveBids) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.orange[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange[300]!),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.monetization_on, size: 12, color: Colors.orange[600]),
            const SizedBox(width: 4),
            Text(
              'Con pujas',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.orange[600],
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
            Icon(Icons.star, size: 12, color: Colors.green[600]),
            const SizedBox(width: 4),
            Text(
              'Disponible',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.green[600],
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildBidInfo(CollaborativeClueDetail clue) {
    if (!clue.hasActiveBids) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.green[200]!),
        ),
        child: Row(
          children: [
            Icon(Icons.emoji_events, color: Colors.green[600], size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sin pujas - Â¡SÃ© el primero!',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green[600],
                    ),
                  ),
                  Text(
                    'Puja mÃ­nima: ${clue.bidInfo.formattedMinimumNextBid}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else {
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
                Icon(Icons.trending_up, color: Colors.orange[600], size: 20),
                const SizedBox(width: 8),
                Text(
                  'Puja Actual',
                  style: TextStyle(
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
                      clue.bidInfo.formattedCurrentBid,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (clue.bidInfo.currentBidderName != null) ...[
                      Text(
                        'Por: ${clue.bidInfo.currentBidderName}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Siguiente puja mÃ­nima',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      clue.bidInfo.formattedMinimumNextBid,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
    }
  }

  Widget _buildClueActionButton(CollaborativeClueDetail clue) {
    // Verificar si la subasta estÃ¡ cerrada
    final isClosed = widget.game.auctionInfo?.isClosed ?? false;

    if (isClosed) {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: null,
          icon: const Icon(Icons.lock),
          label: const Text('Subasta cerrada'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.grey,
            side: BorderSide(color: Colors.grey[300]!),
          ),
        ),
      );
    }

    // Verificar si el usuario ya estÃ¡ pujando (no deberÃ­a pasar en este flujo)
    if (clue.bidInfo.isUserBidding) {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: null,
          icon: const Icon(Icons.check_circle),
          label: const Text('Ya estÃ¡s pujando en esta pista'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.green,
            side: BorderSide(color: Colors.green[300]!),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => _showBidConfirmation(clue),
        style: ElevatedButton.styleFrom(
          backgroundColor: clue.hasActiveBids ? Colors.orange[600] : Colors.green[600],
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        icon: Icon(clue.hasActiveBids ? Icons.gavel : Icons.star),
        label: Text(
          clue.hasActiveBids
              ? 'Pujar ${clue.bidInfo.formattedMinimumNextBid}'
              : 'Hacer Primera Puja ${clue.bidInfo.formattedMinimumNextBid}',
        ),
      ),
    );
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

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cerrar'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Consumer<SponsorProvider>(
              builder: (context, sponsorProvider, child) {
                return ElevatedButton(
                  onPressed: sponsorProvider.isBidding ? null : () => _scrollToFirstAvailableClue(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: sponsorProvider.isBidding
                      ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                      : const Text('Ver Primera Pista'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _scrollToFirstAvailableClue() {
    // Scroll hasta la primera pista sin pujas
    final firstAvailable = widget.game.cluesWithoutBids.isNotEmpty;
    if (firstAvailable) {
      _scrollController.animateTo(
        300,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  void _showBidConfirmation(CollaborativeClueDetail clue) {
    showDialog(
      context: context,
      builder: (context) => BidConfirmationDialog(
        game: widget.game,
        clue: clue,
        onConfirm: (bidAmount) => _placeBid(clue, bidAmount),
      ),
    );
  }

  Future<void> _placeBid(CollaborativeClueDetail clue, int bidAmount) async {
    final userProvider = context.read<UserProvider>();
    final sponsorProvider = context.read<SponsorProvider>();

    if (userProvider.currentUser == null) {
      CustomSnackBar.showError(context, 'Usuario no autenticado');
      return;
    }

    try {
      final success = await sponsorProvider.placeBidOnClue(
        sponsorId: userProvider.currentUser!.id,
        gameId: widget.game.id,
        clueId: clue.id,
        bidAmount: bidAmount,
        token: userProvider.token ?? '',
      );

      if (success && mounted) {
        CustomSnackBar.showSuccess(context, 'Â¡Puja realizada exitosamente!');
        Navigator.pop(context); // Cerrar el modal
      } else if (mounted) {
        final errorMessage = sponsorProvider.bidErrorMessage ?? 'Error al realizar la puja';
        CustomSnackBar.showError(context, errorMessage);
      }
    } catch (e) {
      if (mounted) {
        CustomSnackBar.showError(context, 'Error inesperado: $e');
      }
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}