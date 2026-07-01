// lib/shared/widgets/clue_summary_card.dart
import 'package:flutter/material.dart';
import '../models/game_clue_stats_models.dart';

class ClueSummaryCard extends StatelessWidget {
  final ClueStatsDetail clue;
  final VoidCallback? onTap;

  const ClueSummaryCard({
    Key? key,
    required this.clue,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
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
              // Header con título y orden
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${clue.order + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      clue.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Icon(
                    _getClueTypeIcon(clue.type),
                    color: Colors.grey.withOpacity(0.7),
                    size: 20,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Información del tipo de pista
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: clue.isCollaborative
                          ? Colors.orange.withOpacity(0.1)
                          : Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: clue.isCollaborative
                            ? Colors.orange.withOpacity(0.3)
                            : Colors.blue.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          clue.isCollaborative
                              ? Icons.group_work
                              : Icons.person,
                          size: 14,
                          color: clue.isCollaborative
                              ? Colors.orange.withOpacity(0.8)
                              : Colors.blue.withOpacity(0.8),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          clue.clueTypeDisplay,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: clue.isCollaborative
                                ? Colors.orange.withOpacity(0.8)
                                : Colors.blue.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      clue.activityTypeDisplay,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.withOpacity(0.8),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Estado del patrocinio
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Color(clue.sponsorshipStatusColor).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Color(clue.sponsorshipStatusColor).withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      clue.hasSponsor ? Icons.attach_money : Icons.money_off,
                      size: 18,
                      color: Color(clue.sponsorshipStatusColor),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            clue.hasSponsor ? 'Patrocinada' : 'Sin patrocinio',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Color(clue.sponsorshipStatusColor),
                            ),
                          ),
                          if (clue.hasSponsor && clue.sponsor != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              clue.sponsor!.nombreEmpresa,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${clue.sponsor!.formattedAmount} - ${clue.sponsor!.sponsorshipTypeDisplay}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Información adicional si es colaborativa
              if (clue.isCollaborative && clue.collaborativeTimeLimit != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.timer,
                      size: 14,
                      color: Colors.grey.withOpacity(0.7),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Tiempo límite: ${clue.collaborativeTimeLimit} min',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Icon(
                      Icons.stars,
                      size: 14,
                      color: Colors.grey.withOpacity(0.7),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${clue.pointsValue} pts',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ] else if (!clue.isCollaborative) ...[
                // Información para pistas normales
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.stars,
                      size: 14,
                      color: Colors.grey.withOpacity(0.7),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${clue.pointsValue} puntos',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Icon(
                      Icons.info_outline,
                      size: 14,
                      color: Colors.grey.withOpacity(0.7),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Individual',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ],

              // Descripción de la pista (truncada)
              if (clue.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.description,
                        size: 14,
                        color: Colors.grey.withOpacity(0.7),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          clue.description.length > 50
                              ? '${clue.description.substring(0, 50)}...'
                              : clue.description,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.withOpacity(0.8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _getClueTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'qr':
        return Icons.qr_code;
      case 'location':
        return Icons.location_on;
      case 'riddle':
        return Icons.quiz;
      case 'photo':
        return Icons.camera_alt;
      case 'text':
        return Icons.text_fields;
      case 'video':
        return Icons.videocam;
      case 'audio':
        return Icons.audiotrack;
      default:
        return Icons.help_outline;
    }
  }
}