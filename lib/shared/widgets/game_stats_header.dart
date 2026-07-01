// lib/shared/widgets/game_stats_header.dart
import 'package:flutter/material.dart';
import '../models/game_clue_stats_models.dart';

class GameStatsHeader extends StatelessWidget {
  final GameStatsSummary summary;

  const GameStatsHeader({
    Key? key,
    required this.summary,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).primaryColor.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Estadísticas Generales',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 16),

          // Grid de estadísticas principales
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 2.5,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            children: [
              _buildStatCard(
                context,
                'Total Pistas',
                '${summary.totalClues}',
                Icons.list_alt,
                Colors.blue,
              ),
              _buildStatCard(
                context,
                'Patrocinadas',
                '${summary.sponsoredClues}',
                Icons.attach_money,
                Colors.green,
              ),
              _buildStatCard(
                context,
                'Colaborativas',
                '${summary.collaborativeClues}',
                Icons.group_work,
                Colors.orange,
              ),
              _buildStatCard(
                context,
                'Normales',
                '${summary.normalClues}',
                Icons.task,
                Colors.purple,
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Información del patrocinio
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.monetization_on,
                  color: Colors.green.shade700,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Monto Total de Patrocinios',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        _formatAmount(summary.totalSponsorshipAmount),
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.green.shade800,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Porcentaje de patrocinio
          if (summary.totalClues > 0) ...[
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: summary.sponsorshipPercentage / 100,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(
                summary.sponsorshipPercentage >= 50
                    ? Colors.green
                    : Colors.orange,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${summary.sponsorshipPercentage.toStringAsFixed(1)}% de pistas patrocinadas',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],

          // Desglose por tipo de patrocinio si hay patrocinios
          if (summary.totalSponsorshipAmount > 0) ...[
            const SizedBox(height: 16),
            Text(
              'Patrocinios por Tipo',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            _buildSponsorshipTypeBreakdown(),
          ],
        ],
      ),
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSponsorshipTypeBreakdown() {
    final types = [
      {'key': 'main', 'label': 'Principal', 'color': Colors.green},
      {'key': 'secondary', 'label': 'Secundario', 'color': Colors.blue},
      {'key': 'media', 'label': 'Medios', 'color': Colors.purple},
      {'key': 'prize', 'label': 'Premio', 'color': Colors.orange},
    ];

    return Column(
      children: types.map((type) {
        final stat = summary.getSponsorshipStat(type['key'] as String);
        final color = type['color'] as Color;

        if (stat.count == 0) return const SizedBox.shrink();

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(
                  _getSponsorshipTypeIcon(type['key'] as String),
                  color: color,
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      type['label'] as String,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: color.withOpacity(0.8),
                      ),
                    ),
                    Text(
                      '${stat.count} pista${stat.count != 1 ? 's' : ''} - ${_formatAmount(stat.totalAmount)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: color.withOpacity(0.3),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).where((widget) => widget is! SizedBox).toList(),
    );
  }

  IconData _getSponsorshipTypeIcon(String type) {
    switch (type) {
      case 'main':
        return Icons.star;
      case 'secondary':
        return Icons.business;
      case 'media':
        return Icons.campaign;
      case 'prize':
        return Icons.emoji_events;
      default:
        return Icons.help_outline;
    }
  }

  String _formatAmount(double amount) {
    if (amount == 0) return '\$0';

    return '\$${amount.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
            (Match m) => '${m[1]},'
    )}';
  }
}