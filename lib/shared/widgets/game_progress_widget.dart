import 'package:flutter/material.dart';
import '../models/clue_models.dart';
import '../../features/game/presentation/providers/qr_validation_provider.dart';

class GameProgressWidget extends StatelessWidget {
  final QrValidationProvider provider;
  final String gameName;
  final VoidCallback? onViewDetails;

  const GameProgressWidget({
    Key? key,
    required this.provider,
    required this.gameName,
    this.onViewDetails,
  }) : super(key: key);

  // Helpers para obtener datos del provider
  GameProgressData? get gameProgress => provider.lastDiscoveryResult?.gameProgress;

  int getCompletedCluesCount() {
    return provider.lastDiscoveryResult?.gameProgress?.discoveredClues ?? 0;
  }

  int getTotalCluesCount() {
    return provider.lastDiscoveryResult?.gameProgress?.totalClues ?? 0;
  }

  double getCompletionPercentage() {
    final total = getTotalCluesCount();
    if (total == 0) return 0;
    return (getCompletedCluesCount() / total) * 100;
  }

  @override
  Widget build(BuildContext context) {
    if (provider.isLoading) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    if (gameProgress == null && provider.lastDiscoveryResult == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(
            child: Text('Cargando progreso...'),
          ),
        ),
      );
    }

    return Card(
      elevation: 4,
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 16),
            _buildProgressBar(context),
            const SizedBox(height: 16),
            _buildStats(context),
            if (provider.lastDiscoveryResult?.clue != null) ...[
              const SizedBox(height: 16),
              _buildLastClueCard(context),
            ],
            if (onViewDetails != null) ...[
              const SizedBox(height: 16),
              _buildActionButton(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isCompleted = provider.isCurrentGameCompleted();
    final gameProgress = provider.getCurrentGameProgress();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                gameName,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isCompleted ? '¡Juego completado!' : 'En progreso',
                style: TextStyle(
                  color: isCompleted ? Colors.green : Colors.orange,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            '${gameProgress?.discoveredClues ?? 0} pistas',
            style: TextStyle(
              color: Theme.of(context).primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar(BuildContext context) {
    final completedClues = getCompletedCluesCount();
    final totalClues = getTotalCluesCount();
    final percentage = getCompletionPercentage();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Progreso',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '$completedClues / $totalClues pistas',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: totalClues > 0 ? percentage / 100 : 0,
            minHeight: 8,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(
              _getProgressColor(percentage),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${percentage.toInt()}% completado',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (provider.isCurrentGameCompleted())
              const Icon(
                Icons.emoji_events,
                color: Colors.amber,
                size: 20,
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildStats(BuildContext context) {
    final gameProgress = provider.getCurrentGameProgress();

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            context,
            'Pistas encontradas',
            '${getCompletedCluesCount()}',
            Icons.search,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            context,
            'Progreso',
            '${gameProgress?.progress.toInt() ?? 0}%',
            Icons.trending_up,
            Colors.amber,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            context,
            'Estado',
            gameProgress?.hasMoreClues == true ? 'Activo' : 'Completo',
            Icons.flag,
            gameProgress?.hasMoreClues == true ? Colors.green : Colors.purple,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
      BuildContext context,
      String label,
      String value,
      IconData icon,
      Color color,
      ) {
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
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildLastClueCard(BuildContext context) {
    final clue = provider.getLastDiscoveredClue();
    if (clue == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 24),
              const SizedBox(width: 8),
              Text(
                '¡Última pista descubierta!',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.green[700],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            clue.title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          if (_getClueContentText(clue).isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              _getClueContentText(clue),
              style: Theme.of(context).textTheme.bodyMedium,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onViewDetails,
        icon: const Icon(Icons.visibility),
        label: const Text('Ver detalles completos'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Color _getProgressColor(double percentage) {
    if (percentage >= 100) return Colors.green;
    if (percentage >= 75) return Colors.lightGreen;
    if (percentage >= 50) return Colors.orange;
    if (percentage >= 25) return Colors.deepOrange;
    return Colors.red;
  }

  // Helper para extraer texto del contenido de la pista
  String _getClueContentText(Clue clue) {
    // Si content es un Map, intentar extraer el texto
    if (clue.content is Map<String, dynamic>) {
      final contentMap = clue.content as Map<String, dynamic>;
      // Intentar obtener texto de diferentes campos posibles
      return contentMap['text']?.toString() ??
          contentMap['description']?.toString() ??
          contentMap['hint']?.toString() ??
          '';
    }
    // Si content es String directamente
    if (clue.content is String) {
      return clue.content as String;
    }
    // Si es null o no reconocido
    return '';
  }
}