
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/clue_models.dart';
// ✅ Agregar import
import '../../features/game/presentation/providers/collaborative_clue_provider.dart';
import '../widgets/custom_card.dart';
import '../widgets/loading_widget.dart';
import '../widgets/empty_state_widget.dart';
import 'collaborative_clue_dialog.dart';

class CollaborativeCluesOverview extends StatefulWidget {
  final String gameId;
  final String playerId;
  final List<Clue> collaborativeClues;

  const CollaborativeCluesOverview({
    Key? key,
    required this.gameId,
    required this.playerId,
    required this.collaborativeClues,
  }) : super(key: key);

  @override
  State<CollaborativeCluesOverview> createState() => _CollaborativeCluesOverviewState();
}

class _CollaborativeCluesOverviewState extends State<CollaborativeCluesOverview>
    with AutomaticKeepAliveClientMixin {

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadCollaborativeClues();
  }

  void _loadCollaborativeClues() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<CollaborativeClueProvider>();
      provider.loadActiveCollaborativeClues(widget.gameId);
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Consumer<CollaborativeClueProvider>(
      builder: (context, provider, child) {
        return CustomCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(provider),
              const SizedBox(height: 16),
              _buildContent(provider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(CollaborativeClueProvider provider) {
    final activeCount = provider.getCluesWaitingForPlayers().length;
    final completedCount = provider.getCompletedClues().length;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.group_work,
            color: Colors.blue,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pistas Colaborativas',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '$activeCount activas • $completedCount completadas',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: Icon(
            Icons.refresh,
            color: provider.isLoading ? Colors.grey : Colors.blue,
          ),
          onPressed: provider.isLoading ? null : _loadCollaborativeClues,
          tooltip: 'Actualizar estado',
        ),
      ],
    );
  }

  Widget _buildContent(CollaborativeClueProvider provider) {
    if (provider.isLoading && provider.collaborativeStatuses.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: LoadingWidget(),
        ),
      );
    }

    if (provider.error != null) {
      return _buildErrorState(provider);
    }

    if (widget.collaborativeClues.isEmpty) {
      // ✅ CORRECCIÓN: Agregar parámetro subtitle requerido
      return const EmptyStateWidget(
        icon: Icons.group_work,
        title: 'No hay pistas colaborativas',
        subtitle: 'Este juego no tiene pistas colaborativas configuradas.',
      );
    }

    return Column(
      children: [
        _buildSummaryCards(provider),
        const SizedBox(height: 16),
        _buildCluesList(provider),
      ],
    );
  }

  Widget _buildErrorState(CollaborativeClueProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: Colors.red[300],
          ),
          const SizedBox(height: 12),
          const Text(
            'Error al cargar las pistas',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            provider.error!,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _loadCollaborativeClues,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(CollaborativeClueProvider provider) {
    final waitingClues = provider.getCluesWaitingForPlayers();
    final completedClues = provider.getCompletedClues();
    final expiredClues = provider.collaborativeStatuses.values
        .where((status) => status.isExpired && status.canStartNewAttempt)
        .length;

    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            title: 'Esperando',
            count: waitingClues.length,
            color: Colors.orange,
            icon: Icons.hourglass_bottom,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildSummaryCard(
            title: 'Completadas',
            count: completedClues.length,
            color: Colors.green,
            icon: Icons.check_circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildSummaryCard(
            title: 'Expiradas',
            count: expiredClues,
            color: Colors.red,
            icon: Icons.timer_off,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required int count,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCluesList(CollaborativeClueProvider provider) {
    return Column(
      children: widget.collaborativeClues.map((clue) {
        // ✅ CORRECCIÓN: Usar clue.id de forma segura
        final clueId = clue.id ?? '';
        final status = provider.getCollaborativeStatus(clueId);
        return _buildClueItem(clue, status, provider);
      }).toList(),
    );
  }

  Widget _buildClueItem(
      Clue clue,
      CollaborativeClueStatus? status,
      CollaborativeClueProvider provider,
      ) {
    final clueId = clue.id ?? '';
    final hasPlayerRead = provider.hasPlayerReadClue(clueId, widget.playerId);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => _openClueDialog(clue),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.withOpacity(0.2)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              _buildClueStatusIcon(status),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      clue.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _buildClueStatusText(status, provider, clueId),
                    if (status != null && status.currentReadings > 0) ...[
                      const SizedBox(height: 8),
                      _buildProgressBar(status),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                children: [
                  if (hasPlayerRead)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Leída',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  const SizedBox(height: 4),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Colors.grey[400],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClueStatusIcon(CollaborativeClueStatus? status) {
    if (status == null) {
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.group,
          size: 20,
          color: Colors.grey[600],
        ),
      );
    }

    Color color;
    IconData icon;

    switch (status.state) {
      case CollaborativeClueState.waiting:
        color = Colors.orange;
        icon = Icons.hourglass_empty;
        break;
      case CollaborativeClueState.active:
        color = Colors.blue;
        icon = Icons.group_work;
        break;
      case CollaborativeClueState.completed:
        color = Colors.green;
        icon = Icons.check_circle;
        break;
      case CollaborativeClueState.expired:
        color = Colors.red;
        icon = Icons.timer_off;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        size: 20,
        color: color,
      ),
    );
  }

  Widget _buildClueStatusText(
      CollaborativeClueStatus? status,
      CollaborativeClueProvider provider,
      String clueId,
      ) {
    if (status == null) {
      return const Text(
        'Sin información de estado',
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey,
        ),
      );
    }

    String statusText;
    Color textColor = Colors.grey[600]!;

    switch (status.state) {
      case CollaborativeClueState.waiting:
        statusText = 'Esperando primer jugador';
        textColor = Colors.orange;
        break;
      case CollaborativeClueState.active:
        final remaining = provider.getFormattedTimeRemaining(clueId);
        statusText = '${status.currentReadings}/${status.requiredReadings} jugadores • $remaining';
        textColor = Colors.blue;
        break;
      case CollaborativeClueState.completed:
        statusText = '¡Completada por ${status.currentReadings} jugadores!';
        textColor = Colors.green;
        break;
      case CollaborativeClueState.expired:
        if (status.canStartNewAttempt) {
          statusText = 'Tiempo agotado • Disponible para reintento';
        } else {
          statusText = 'Tiempo agotado';
        }
        textColor = Colors.red;
        break;
    }

    return Text(
      statusText,
      style: TextStyle(
        fontSize: 14,
        color: textColor,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildProgressBar(CollaborativeClueStatus status) {
    final progress = status.currentReadings / status.requiredReadings;

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey.withOpacity(0.3),
            valueColor: AlwaysStoppedAnimation<Color>(
              progress >= 1.0 ? Colors.green : Colors.blue,
            ),
            minHeight: 6,
          ),
        ),
      ],
    );
  }

  void _openClueDialog(Clue clue) {
    CollaborativeClueDialog.show(
      context: context,
      clue: clue,
      gameId: widget.gameId,
      playerId: widget.playerId,
    );
  }
}