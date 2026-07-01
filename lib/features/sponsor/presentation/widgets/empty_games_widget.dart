// lib/features/sponsor/presentation/widgets/empty_games_widget.dart
import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';

class EmptyGamesWidget extends StatelessWidget {
  final String type;

  const EmptyGamesWidget({
    super.key,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icono
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: _getColor().withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getIcon(),
                size: 64,
                color: _getColor(),
              ),
            ),
            const SizedBox(height: 24),

            // TÃ­tulo
            Text(
              _getTitle(),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: _getColor(),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),

            // Mensaje
            Text(
              _getMessage(),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // Sugerencias
            _buildSuggestions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestions(BuildContext context) {
    switch (type) {
      case 'todos':
        return Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue[600], size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'InformaciÃ³n',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Los juegos aparecerÃ¡n aquÃ­ cuando los administradores los publiquen para patrocinio. Solo verÃ¡s juegos donde aÃºn no has participado.',
                    style: TextStyle(color: Colors.blue[700]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => _refreshGames(context),
              icon: const Icon(Icons.refresh),
              label: const Text('Verificar actualizaciones'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppConstants.primaryColor,
              ),
            ),
          ],
        );

      case 'subasta':
        return Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.gavel, color: Colors.orange[600], size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Sobre las Subastas',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.orange[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Las subastas permiten competir por pistas colaborativas especÃ­ficas con mayor visibilidad y engagement.',
                    style: TextStyle(color: Colors.orange[700]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showAllGames(context),
                    icon: const Icon(Icons.visibility),
                    label: const Text('Ver todos'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _refreshGames(context),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Actualizar'),
                  ),
                ),
              ],
            ),
          ],
        );

    // ðŸ†• NUEVO: Filtro para juegos con pujas activas
      case 'con_pujas':
        return Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.monetization_on, color: Colors.green[600], size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Juegos con Actividad',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Estos son juegos donde ya hay sponsors pujando. Puedes unirte a la competencia con una puja mÃ¡s alta.',
                    style: TextStyle(color: Colors.green[700]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showOtherTab(context, 3), // Tab sin pujas
                    icon: const Icon(Icons.star),
                    label: const Text('Ver sin pujas'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _refreshGames(context),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Actualizar'),
                  ),
                ),
              ],
            ),
          ],
        );

    // ðŸ†• NUEVO: Filtro para juegos sin pujas
      case 'sin_pujas':
        return Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.purple[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.purple[200]!),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.star, color: Colors.purple[600], size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Primeras Oportunidades',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.purple[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Excelente momento para ser el primero en pujar. Sin competencia actual, tienes ventaja para conseguir estas pistas.',
                    style: TextStyle(color: Colors.purple[700]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showOtherTab(context, 2), // Tab con pujas
                    icon: const Icon(Icons.trending_up),
                    label: const Text('Ver con pujas'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _refreshGames(context),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Actualizar'),
                  ),
                ),
              ],
            ),
          ],
        );

    // Mantener el caso original para compatibilidad
      case 'sin_subasta':
        return Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.handshake, color: Colors.green[600], size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Patrocinio Directo',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Los patrocinios directos ofrecen oportunidades de colaboraciÃ³n sin competencia mediante subastas.',
                    style: TextStyle(color: Colors.green[700]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showAllGames(context),
                    icon: const Icon(Icons.games),
                    label: const Text('Ver todos'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _refreshGames(context),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Actualizar'),
                  ),
                ),
              ],
            ),
          ],
        );

      default:
        return OutlinedButton.icon(
          onPressed: () => _refreshGames(context),
          icon: const Icon(Icons.refresh),
          label: const Text('Actualizar'),
        );
    }
  }

  IconData _getIcon() {
    switch (type) {
      case 'todos':
        return Icons.games;
      case 'subasta':
        return Icons.gavel;
      case 'con_pujas':
        return Icons.monetization_on;
      case 'sin_pujas':
        return Icons.star;
      case 'sin_subasta':
        return Icons.handshake;
      default:
        return Icons.search_off;
    }
  }

  Color _getColor() {
    switch (type) {
      case 'todos':
        return AppConstants.primaryColor;
      case 'subasta':
        return Colors.orange;
      case 'con_pujas':
        return Colors.green;
      case 'sin_pujas':
        return Colors.purple;
      case 'sin_subasta':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _getTitle() {
    switch (type) {
      case 'todos':
        return 'No hay juegos disponibles';
      case 'subasta':
        return 'No hay subastas activas';
      case 'con_pujas':
        return 'No hay juegos con pujas activas';
      case 'sin_pujas':
        return 'No hay juegos sin pujas';
      case 'sin_subasta':
        return 'No hay patrocinios directos';
      default:
        return 'No se encontraron resultados';
    }
  }

  String _getMessage() {
    switch (type) {
      case 'todos':
        return 'Actualmente no hay juegos publicados donde puedas participar. Verifica mÃ¡s tarde o contacta con los administradores.';
      case 'subasta':
        return 'No hay juegos con subastas activas en este momento. Las subastas aparecerÃ¡n cuando los administradores las publiquen.';
      case 'con_pujas':
        return 'No hay juegos con pujas activas donde puedas participar. Revisa los otros filtros para encontrar oportunidades.';
      case 'sin_pujas':
        return 'No hay juegos sin pujas disponibles. Esto significa que todos los juegos ya tienen actividad de otros sponsors.';
      case 'sin_subasta':
        return 'No hay oportunidades de patrocinio directo disponibles. Estos juegos no requieren participar en subastas.';
      default:
        return 'No se encontraron juegos que coincidan con los criterios de bÃºsqueda.';
    }
  }

  void _refreshGames(BuildContext context) {
    // AquÃ­ podrÃ­as implementar la lÃ³gica de refresh
    // Por ahora, simplemente mostrar un snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Verificando actualizaciones...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showAllGames(BuildContext context) {
    // Cambiar al tab "Todos"
    DefaultTabController.of(context)?.animateTo(0);
  }

  // ðŸ†• NUEVO: Cambiar a un tab especÃ­fico
  void _showOtherTab(BuildContext context, int tabIndex) {
    DefaultTabController.of(context)?.animateTo(tabIndex);
  }
}