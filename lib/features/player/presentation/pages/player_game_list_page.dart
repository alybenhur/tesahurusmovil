// player_game_list_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../shared/models/clue_models.dart';
import '../../../../shared/models/game_models.dart';
import '../../../../shared/models/user_models.dart';
import '../../../../shared/widgets/custom_card.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../../game/presentation/providers/game_provider.dart';
import '../../../auth/presentation/providers/user_provider.dart';

class PlayerGameListPage extends StatefulWidget {
  const PlayerGameListPage({Key? key}) : super(key: key);

  @override
  _PlayerGameListPageState createState() => _PlayerGameListPageState();
}

class _PlayerGameListPageState extends State<PlayerGameListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadGames();
    });
  }

  Future<void> _loadGames() async {
    final userProvider = context.read<UserProvider>();
    final currentUser = userProvider.currentUser;

    if (currentUser == null) {
      print('⚠️ Usuario no logueado');
      CustomSnackBar.showError(context, 'Usuario no logueado. Inicia sesión nuevamente.');
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    if (currentUser.role == UserRole.admin) {
      print('🔧 Admin intentó acceder a PlayerGameListPage');
      Navigator.pop(context); // Redirigir al tab Admin
      return;
    }

    print('🎮 Cargando juegos activos para jugador');
    await context.read<ActiveGamesProvider>().loadActiveGames();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Juegos Disponibles'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _refreshGames(),
          ),
        ],
      ),
      body: Consumer<ActiveGamesProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const LoadingWidget(message: 'Cargando juegos...');
          }

          if (provider.errorMessage != null) {
            return _buildErrorState(provider.errorMessage!);
          }

          final availableGames = provider.joinableGames
              .where((game) => game.status == GameStatus.active)
              .toList();

          if (availableGames.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.games_outlined,
              title: 'No hay juegos activos',
              subtitle: 'No hay juegos en progreso disponibles para unirse',
              actionText: 'Actualizar',
              onAction: () => _refreshGames(),
            );
          }

          return _buildGamesList(availableGames);
        },
      ),
    );
  }

  Widget _buildGamesList(List<Game> games) {
    return RefreshIndicator(
      onRefresh: () => _refreshGames(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: games.length,
        itemBuilder: (context, index) {
          final game = games[index];
          return _buildGameCard(game);
        },
      ),
    );
  }

  Widget _buildGameCard(Game game) {
    final userProvider = context.read<UserProvider>();
    final currentUser = userProvider.currentUser;
    final isPlayerInGame = currentUser != null && game.playerIds.contains(userProvider.currentUserId);

    return CustomCard(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  game.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'ACTIVO',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            game.description,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildInfoChip(
                icon: Icons.people,
                label: '${game.playerIds.length}/${game.maxPlayers}',
              ),
              const SizedBox(width: 8),
              _buildInfoChip(
                icon: Icons.quiz,
                label: '${game.clueCount} pistas',
              ),
              const SizedBox(width: 8),
              if (game.startedAt != null)
                _buildInfoChip(
                  icon: Icons.access_time,
                  label: _formatDuration(game.duration),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isPlayerInGame
                  ? null // Deshabilitar botón si el jugador ya está en el juego
                  : game.availableSlots > 0
                  ? () => _joinGame(game)
                  : null,
              child: Text(
                isPlayerInGame
                    ? 'Ya estás en este juego'
                    : game.availableSlots > 0
                    ? 'Unirse al Juego'
                    : 'Juego Lleno',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: isPlayerInGame || game.availableSlots == 0 ? Colors.grey : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red,
          ),
          const SizedBox(height: 16),
          const Text(
            'Error al cargar juegos',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => _refreshGames(),
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration? duration) {
    if (duration == null) return 'N/A';
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return hours > 0 ? '${hours}h ${minutes}m' : '${minutes}m';
  }

  Future<void> _refreshGames() async {
    await context.read<ActiveGamesProvider>().refreshActiveGames();
  }

  /*
  Future<void> _joinGame(Game game) async {
    final userProvider = context.read<UserProvider>();
    final currentUser = userProvider.currentUser;

    if (currentUser == null || currentUser.name == null) {
      CustomSnackBar.showError(context, 'Error: Información de usuario incompleta.');
      return;
    }

    final result = await context.read<GamesProvider>().joinGame(
      game.id!,
      JoinGameRequest(
        playerId: userProvider.currentUserId!,
        playerName: currentUser.name!,
      ),
    );

    if (result && context.mounted) {
      CustomSnackBar.showSuccess(context, 'Te has unido al juego "${game.name}"');
      context.read<GameProvider>().setCurrentGame(game);

      // Revelar la primera pista (order 0)
      final gamesProvider = context.read<GamesProvider>();
      final clues = await gamesProvider.loadCluesForGame(game.id!);
      final firstClue = clues.firstWhere(
            (clue) => clue.order == 0,
        orElse: () => gamesProvider.createEmptyClue('no_clue'),
      );

      if (firstClue.id != 'no_clue') {
        final success = await gamesProvider.discoverClue(
          game.id!,
          firstClue.id,
          userProvider.currentUserId!,
        );
        if (success && context.mounted) {
          CustomSnackBar.showSuccess(context, 'Primera pista revelada: ${firstClue.title}');
        } else if (context.mounted) {
          CustomSnackBar.showError(context, 'Error al revelar la primera pista');
        }
      } else if (context.mounted) {
        CustomSnackBar.showError(context, 'No se encontró la primera pista');
      }
    } else if (context.mounted) {
      CustomSnackBar.showError(context, 'Error al unirse al juego');
    }
  }
  */

  Future<void> _joinGame(Game game) async {
    final userProvider = context.read<UserProvider>();
    final currentUser = userProvider.currentUser;

    if (currentUser == null || currentUser.name == null) {
      CustomSnackBar.showError(context, 'Error: Información de usuario incompleta.');
      return;
    }

    final gamesProvider = context.read<GamesProvider>();
    final result = await gamesProvider.joinGame(
      game.id!,
      JoinGameRequest(
        playerId: userProvider.currentUserId!,
        playerName: currentUser.name!,
      ),
    );

    if (result.success && context.mounted) {
      CustomSnackBar.showSuccess(context, result.message ?? 'Te has unido al juego "${game.name}"');
      if (result.data != null) {
        context.read<GameProvider>().setCurrentGame(result.data!);
      }

      // Procesar la primera pista devuelta por el backend
      if (result.firstClue != null && result.firstClue!.id != null) {
        CustomSnackBar.showSuccess(context, 'Primera pista revelada: ${result.firstClue!.title}');
        // Actualizar la lista local de pistas en GamesProvider
        gamesProvider.updateClue(result.firstClue!);
      } else if (context.mounted) {
        CustomSnackBar.showError(context, 'No se encontró la primera pista');
      }
    } else if (context.mounted) {
      CustomSnackBar.showError(context, result.message ?? 'Error al unirse al juego');
    }
  }
}