// lib/features/player/presentation/pages/player_my_games_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/models/game_models.dart';
import '../../../../shared/models/clue_models.dart';
import '../../../game/presentation/providers/game_provider.dart';
import '../../../auth/presentation/providers/user_provider.dart';

class PlayerMyGamesPage extends StatefulWidget {
  const PlayerMyGamesPage({super.key});

  @override
  _PlayerMyGamesPageState createState() => _PlayerMyGamesPageState();
}

class _PlayerMyGamesPageState extends State<PlayerMyGamesPage> {
  @override
  void initState() {
    super.initState();
    // Cargar juegos del backend al montar la página
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final gamesProvider = Provider.of<GamesProvider>(context, listen: false);
    final currentUser = userProvider.currentUser;
    if (currentUser != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Provider.of<GamesProvider>(context, listen: false).fetchGamesByPlayer(currentUser.id);
      });
    }
  }

  // ✅ NUEVO: Método helper para obtener estilos según estado del juego
  ({Color cardColor, IconData icon, Color iconColor, String statusText}) _getGameStatusStyle(GameStatus status) {
    switch (status) {
      case GameStatus.active:
        return (
        cardColor: Colors.green[50]!,
        icon: Icons.play_circle,
        iconColor: Colors.green[600]!,
        statusText: 'Activo'
        );
      case GameStatus.completed:
        return (
        cardColor: Colors.blue[50]!,
        icon: Icons.check_circle,
        iconColor: Colors.blue[600]!,
        statusText: 'Completado'
        );
      case GameStatus.waiting:
        return (
        cardColor: Colors.orange[50]!,
        icon: Icons.schedule,
        iconColor: Colors.orange[600]!,
        statusText: 'Esperando'
        );
      case GameStatus.paused: // ✅ AGREGADO: Caso faltante
        return (
        cardColor: Colors.yellow[50]!,
        icon: Icons.pause_circle,
        iconColor: Colors.yellow[700]!,
        statusText: 'Pausado'
        );
      case GameStatus.cancelled:
        return (
        cardColor: Colors.red[50]!,
        icon: Icons.cancel,
        iconColor: Colors.red[600]!,
        statusText: 'Cancelado'
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final currentUser = userProvider.currentUser;

        if (currentUser == null) {
          return const Scaffold(
            body: Center(child: Text('Cargando usuario...')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Mis Juegos'),
            backgroundColor: AppConstants.primaryColor,
            foregroundColor: Colors.white,
          ),
          body: Consumer<GamesProvider>(
            builder: (context, gamesProvider, child) {
              final userGames = gamesProvider.getGamesByPlayer(currentUser.id);

              if (gamesProvider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (gamesProvider.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Error: ${gamesProvider.errorMessage}',
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => gamesProvider.fetchGamesByPlayer(currentUser.id),
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                );
              }

              if (userGames.isEmpty) {
                return const Center(
                  child: Text(
                    'No te has unido a ningún juego aún.',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                );
              }

              // ✅ NUEVO: Mostrar estadísticas de juegos por estado
              return Column(
                children: [
                  _buildGameStatsHeader(userGames),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: userGames.length,
                      itemBuilder: (context, index) {
                        final game = userGames[index];
                        return _buildGameSection(context, gamesProvider, game, currentUser.id);
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  // ✅ NUEVO: Widget para mostrar estadísticas de juegos
  Widget _buildGameStatsHeader(List<Game> userGames) {
    final activeCount = userGames.where((game) => game.status == GameStatus.active).length;
    final completedCount = userGames.where((game) => game.status == GameStatus.completed).length;
    final waitingCount = userGames.where((game) => game.status == GameStatus.waiting).length;
    final cancelledCount = userGames.where((game) => game.status == GameStatus.cancelled).length;

    return Container(
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Wrap( // ✅ CORREGIDO: Usar Wrap en lugar de Row
        spacing: 16, // Espacio horizontal entre elementos
        runSpacing: 8, // Espacio vertical si se envuelven
        alignment: WrapAlignment.spaceEvenly,
        children: [
          _buildStatChip('Activos', activeCount, Colors.green[600]!),
          _buildStatChip('Completados', completedCount, Colors.blue[600]!),
          if (waitingCount > 0) _buildStatChip('Esperando', waitingCount, Colors.orange[600]!),
          if (cancelledCount > 0) _buildStatChip('Cancelados', cancelledCount, Colors.red[600]!),
        ],
      ),
    );
  }

  Widget _buildStatChip(String label, int count, Color color) {
    return Container(
      constraints: const BoxConstraints(minWidth: 60), // ✅ AÑADIDO: Ancho mínimo
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center, // ✅ AÑADIDO: Centrar texto
            maxLines: 1, // ✅ AÑADIDO: Máximo una línea
            overflow: TextOverflow.ellipsis, // ✅ AÑADIDO: Overflow como elipsis
          ),
        ],
      ),
    );
  }

  // ✅ MODIFICADO: Añadir diferenciación visual por estado
  Widget _buildGameSection(
      BuildContext context, GamesProvider gamesProvider, Game game, String playerId) {
    print('🔍 Player ID: $playerId');
    print('🔍 Game ID: ${game.id}');
    print('🔍 Game Status: ${game.status}');
    print('🔍 Game discoveredClues: ${game.discoveredClues.length}');

    // Filtrar solo por estado "discovered"
    final discoveredClues = game.discoveredClues
        .where((clue) => clue.status == ClueStatus.discovered)
        .toList();

    print('🔍 Discovered clues from game: ${discoveredClues.length}');

    // ✅ NUEVO: Obtener estilos según estado del juego
    final gameStyle = _getGameStatusStyle(game.status);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: gameStyle.iconColor.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Card(
        margin: EdgeInsets.zero,
        // ✅ NUEVO: Color de fondo según estado
        color: gameStyle.cardColor,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: ExpansionTile(
          // ✅ MODIFICADO: Icono según estado del juego
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: gameStyle.iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              gameStyle.icon,
              color: gameStyle.iconColor,
              size: 28,
            ),
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  game.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis, // ✅ CORREGIDO: Evitar overflow
                ),
              ),
              const SizedBox(width: 8), // ✅ AÑADIDO: Espacio entre elementos
              // ✅ NUEVO: Chip con estado del juego
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: gameStyle.iconColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  gameStyle.statusText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                game.description,
                maxLines: 2, // ✅ AÑADIDO: Máximo 2 líneas
                overflow: TextOverflow.ellipsis, // ✅ AÑADIDO: Overflow como elipsis
              ),
              const SizedBox(height: 4),
              // ✅ CORREGIDO: Usar Wrap en lugar de Row para evitar overflow
              Wrap(
                spacing: 16, // Espacio horizontal entre elementos
                runSpacing: 4, // Espacio vertical si se envuelven
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min, // ✅ IMPORTANTE: Usar tamaño mínimo
                    children: [
                      Icon(
                        Icons.person,
                        size: 14,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${game.playerIds.length}/${game.maxPlayers} jugadores',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min, // ✅ IMPORTANTE: Usar tamaño mínimo
                    children: [
                      Icon(
                        Icons.emoji_events,
                        size: 14,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${discoveredClues.length} pistas descubiertas',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          children: [
            // ✅ MODIFICADO: Contenido según estado del juego
            if (game.status == GameStatus.completed)
              Container(
                margin: const EdgeInsets.all(16.0),
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.blue[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.celebration, color: Colors.blue[600]),
                    const SizedBox(width: 8),
                    Expanded( // ✅ CORREGIDO: Usar Expanded para evitar overflow
                      child: Text(
                        '¡Juego completado! Felicidades por participar.',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                        maxLines: 2, // ✅ AÑADIDO: Máximo 2 líneas
                        overflow: TextOverflow.ellipsis, // ✅ AÑADIDO: Overflow como elipsis
                      ),
                    ),
                  ],
                ),
              ),
            if (discoveredClues.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  game.status == GameStatus.completed
                      ? 'No descubriste pistas en este juego.'
                      : 'No se han descubierto pistas en este juego.',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              )
            else
              ...discoveredClues.map((clue) => _buildClueCard(context, clue)),
          ],
        ),
      ),
    );
  }

  Widget _buildClueCard(BuildContext context, Clue clue) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        title: Text(
          clue.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
          maxLines: 2, // ✅ AÑADIDO: Máximo 2 líneas
          overflow: TextOverflow.ellipsis, // ✅ AÑADIDO: Overflow como elipsis
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              clue.description,
              maxLines: 3, // ✅ AÑADIDO: Máximo 3 líneas
              overflow: TextOverflow.ellipsis, // ✅ AÑADIDO: Overflow como elipsis
            ),
            const SizedBox(height: 4),
            Text(
              'Descubierta: ${clue.discoveredAt != null ? clue.discoveredAt!.toLocal().toString().split('.')[0] : 'Fecha desconocida'}',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
              maxLines: 1, // ✅ AÑADIDO: Máximo 1 línea
              overflow: TextOverflow.ellipsis, // ✅ AÑADIDO: Overflow como elipsis
            ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppConstants.successColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            Icons.check_circle,
            color: AppConstants.successColor,
            size: 20,
          ),
        ),
      ),
    );
  }
}