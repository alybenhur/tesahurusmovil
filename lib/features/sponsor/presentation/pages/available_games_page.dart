// lib/features/sponsor/presentation/pages/available_games_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/models/sponsor_models.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../../auth/presentation/providers/user_provider.dart';
import '../providers/sponsor_provider.dart';
import '../widgets/game_card_widget.dart';
import '../widgets/empty_games_widget.dart';
import '../widgets/collaborative_clues_detail_widget.dart';

class AvailableGamesPage extends StatefulWidget {
  const AvailableGamesPage({super.key});

  @override
  State<AvailableGamesPage> createState() => _AvailableGamesPageState();
}

class _AvailableGamesPageState extends State<AvailableGamesPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this); // 🆕 4 tabs ahora
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SponsorProvider>(
      builder: (context, sponsorProvider, child) {
        final statistics = sponsorProvider.getGameStatistics();

        return Scaffold(
          appBar: AppBar(
            title: Text('Juegos Disponibles (${sponsorProvider.totalAvailable})'),
            backgroundColor: AppConstants.primaryColor,
            foregroundColor: Colors.white,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => _refreshGames(sponsorProvider),
                tooltip: 'Actualizar',
              ),
              // 🆕 NUEVO: Icono de información
              IconButton(
                icon: const Icon(Icons.info_outline),
                onPressed: _showInfoDialog,
                tooltip: 'Información',
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              indicatorColor: Colors.white,
              isScrollable: true,
              tabs: [
                Tab(
                  icon: const Icon(Icons.games),
                  text: 'Todos (${statistics['totalGames']})',
                ),
                Tab(
                  icon: const Icon(Icons.gavel),
                  text: 'Con Subasta (${statistics['gamesWithAuction']})',
                ),
                Tab(
                  icon: const Icon(Icons.monetization_on),
                  text: 'Con Pujas (${statistics['gamesWithBids']})',
                ),
                Tab(
                  icon: const Icon(Icons.star),
                  text: 'Sin Pujas (${statistics['gamesWithoutBids']})',
                ),
              ],
            ),
          ),
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppConstants.primaryColor,
                  Colors.white,
                ],
                stops: [0.0, 0.2],
              ),
            ),
            child: sponsorProvider.isLoading
                ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 16),
                  Text(
                    'Cargando juegos disponibles...',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            )
                : sponsorProvider.errorMessage != null
                ? _buildErrorState(sponsorProvider.errorMessage!)
                : TabBarView(
              controller: _tabController,
              children: [
                _buildGamesList(sponsorProvider.availableGames, 'todos'),
                _buildGamesList(sponsorProvider.gamesWithAuction, 'subasta'),
                _buildGamesList(sponsorProvider.gamesWithActiveBids, 'con_pujas'),
                _buildGamesList(sponsorProvider.gamesWithoutAnyBids, 'sin_pujas'),
              ],
            ),
          ),
          // 🆕 NUEVO: Floating action button para estadísticas
          floatingActionButton: sponsorProvider.hasGames ? FloatingActionButton.extended(
            onPressed: _showStatistics,
            backgroundColor: AppConstants.accentColor,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.analytics),
            label: const Text('Estadísticas'),
          ) : null,
        );
      },
    );
  }

  Widget _buildGamesList(List<AvailableGame> games, String type) {
    if (games.isEmpty) {
      return EmptyGamesWidget(type: type);
    }

    return RefreshIndicator(
      onRefresh: () => _refreshGames(context.read<SponsorProvider>()),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: games.length,
        itemBuilder: (context, index) {
          final game = games[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GameCardWidget(
              game: game,
              onTap: () => _showGameDetails(game),
              onActionPressed: () => _handleGameAction(game),
            ),
          );
        },
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[300],
            ),
            const SizedBox(height: 16),
            Text(
              'Error al cargar juegos',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.red[600],
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.red[500],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _refreshGames(context.read<SponsorProvider>()),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.primaryColor,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.refresh),
              label: const Text('Intentar de nuevo'),
            ),
          ],
        ),
      ),
    );
  }

  // 🆕 NUEVO: Mostrar detalles del juego con pistas colaborativas
  void _showGameDetails(AvailableGame game) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CollaborativeCluesDetailWidget(game: game),
    );
  }

  // 🆕 ACTUALIZADO: Manejar acciones según tipo de juego
  void _handleGameAction(AvailableGame game) {
    if (game.hasActiveAuction) {
      // Si tiene subasta, mostrar las pistas para pujar
      _showGameDetails(game);
    } else {
      // Si no tiene subasta, es patrocinio directo
      _showSponsorshipRequest(game);
    }
  }

  void _showSponsorshipRequest(AvailableGame game) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Solicitar Patrocinio'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('¿Deseas solicitar el patrocinio para "${game.name}"?'),
            const SizedBox(height: 16),
            Text('Máximo jugadores: ${game.maxPlayers}'),
            Text('Pistas colaborativas: ${game.collaborativeClues}'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'Este juego no requiere participar en subastas. Es un patrocinio directo.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.blue[700],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              CustomSnackBar.showInfo(
                context,
                'Funcionalidad de solicitud de patrocinio estará disponible próximamente',
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Solicitar'),
          ),
        ],
      ),
    );
  }

  // 🆕 NUEVO: Mostrar información sobre el flujo
  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.info, color: AppConstants.primaryColor),
            const SizedBox(width: 8),
            const Text('Información'),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '¿Cómo funciona?',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('• Aquí ves juegos donde aún no has participado'),
              Text('• Puedes pujar en pistas colaborativas específicas'),
              Text('• Al hacer una puja, el juego se mueve a "Mis Subastas"'),
              Text('• Solo puedes pujar una vez por juego'),
              SizedBox(height: 16),
              Text(
                'Tipos de Juegos:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('🎯 Con Subasta: Requiere pujas competitivas'),
              Text('🤝 Sin Subasta: Patrocinio directo'),
              Text('💰 Con Pujas: Ya tienen ofertas activas'),
              Text('⭐ Sin Pujas: Primeras oportunidades'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  // 🆕 NUEVO: Mostrar estadísticas detalladas
  void _showStatistics() {
    final sponsorProvider = context.read<SponsorProvider>();
    final stats = sponsorProvider.getGameStatistics();

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics, color: AppConstants.primaryColor),
                const SizedBox(width: 8),
                Text(
                  'Estadísticas de Oportunidades',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppConstants.primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Grid de estadísticas
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.5,
              children: [
                _buildStatCard('Juegos Totales', stats['totalGames'].toString(), Icons.games, AppConstants.primaryColor),
                _buildStatCard('Con Subasta', stats['gamesWithAuction'].toString(), Icons.gavel, Colors.orange),
                _buildStatCard('Con Pujas', stats['gamesWithBids'].toString(), Icons.monetization_on, Colors.green),
                _buildStatCard('Pistas Totales', stats['totalClues'].toString(), Icons.lightbulb, Colors.blue),
              ],
            ),

            const SizedBox(height: 20),

            // Información adicional
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Resumen de Actividad',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('• ${stats['totalActiveBids']} pujas activas en total'),
                  Text('• ${stats['gamesWithoutBids']} juegos sin competencia'),
                  Text('• ${stats['totalClues']} pistas colaborativas disponibles'),
                ],
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Cerrar'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _refreshGames(SponsorProvider sponsorProvider) async {
    try {
      final userProvider = context.read<UserProvider>();
      if (userProvider.currentUser != null) {
        await sponsorProvider.refreshAvailableGames(userProvider.currentUser!.id);
        if (mounted) {
          CustomSnackBar.showSuccess(context, 'Datos actualizados correctamente');
        }
      }
    } catch (e) {
      if (mounted) {
        CustomSnackBar.showError(context, 'Error al actualizar: $e');
      }
    }
  }
}