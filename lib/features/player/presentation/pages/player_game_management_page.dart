import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../shared/models/game_models.dart';
import '../../../../shared/widgets/custom_card.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../game/presentation/providers/game_provider.dart';
import '../../../auth/presentation/providers/user_provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../game/presentation/pages/qr_scanner_page.dart';

class PlayerGameManagementPage extends StatefulWidget {
  @override
  _PlayerGameManagementPageState createState() => _PlayerGameManagementPageState();
}

class _PlayerGameManagementPageState extends State<PlayerGameManagementPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserGames();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mis Juegos 2'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () => _refreshGames(),
          ),
        ],
      ),
      body: Consumer2<GamesProvider, UserProvider>(
        builder: (context, gamesProvider, userProvider, child) {
          final currentUser = userProvider.currentUser;

          if (currentUser == null) {
            return Center(
              child: Text('Error: Usuario no encontrado'),
            );
          }

          if (gamesProvider.isLoading) {
            return LoadingWidget(message: 'Cargando tus juegos...');
          }

          // Filtrar juegos donde el usuario participa
          final userGames = gamesProvider.games.where((game) =>
              game.playerIds.contains(currentUser.id)
          ).toList();

          if (userGames.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.games_outlined,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: 24),
                  Text(
                    'No tienes juegos unidos',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Únete a juegos disponibles para empezar a jugar',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[500],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Buscar Juegos'),
                  ),
                ],
              ),
            );
          }

          return _buildGamesList(userGames, currentUser);
        },
      ),
    );
  }

  Widget _buildGamesList(List<Game> games, currentUser) {
    return RefreshIndicator(
      onRefresh: () => _refreshGames(),
      child: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: games.length,
        itemBuilder: (context, index) {
          final game = games[index];
          return _buildGameCard(game, currentUser);
        },
      ),
    );
  }

  Widget _buildGameCard(Game game, currentUser) {
    return CustomCard(
      margin: EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header del juego
          Row(
            children: [
              Expanded(
                child: Text(
                  game.name,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _buildStatusChip(game.status),
            ],
          ),
          SizedBox(height: 8),

          // Descripción
          Text(
            game.description,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 12),

          // Información del juego
          Row(
            children: [
              _buildInfoChip(
                icon: Icons.people,
                label: '${game.playerIds.length}/${game.maxPlayers}',
              ),
              SizedBox(width: 8),
              _buildInfoChip(
                icon: Icons.quiz,
                label: '${game.clueCount} pistas',
              ),
              SizedBox(width: 8),
              if (game.duration != null)
                _buildInfoChip(
                  icon: Icons.access_time,
                  label: _formatDuration(game.duration!),
                ),
            ],
          ),
          SizedBox(height: 16),

          // Progreso de pistas (placeholder para siguiente funcionalidad)
          _buildProgressSection(game, currentUser),
          SizedBox(height: 16),

          // Botones de acción
          _buildActionButtons(game),
        ],
      ),
    );
  }

  Widget _buildStatusChip(GameStatus status) {
    Color color;
    String label;

    switch (status) {
      case GameStatus.waiting:
        color = Colors.orange;
        label = 'ESPERANDO';
        break;
      case GameStatus.active:
        color = Colors.green;
        label = 'ACTIVO';
        break;
      case GameStatus.completed:
        color = Colors.blue;
        label = 'COMPLETADO';
        break;
      case GameStatus.paused: // ✅ CASO AGREGADO
        color = Colors.yellow[700]!; // O Colors.amber
        label = 'PAUSADO';
        break;
      case GameStatus.cancelled:
        color = Colors.red;
        label = 'CANCELADO';
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          SizedBox(width: 4),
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

  Widget _buildProgressSection(Game game, currentUser) {
    // TODO: En la siguiente funcionalidad, aquí mostraremos las pistas descubiertas
    // Por ahora, mostramos información básica
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.track_changes,
                size: 16,
                color: AppConstants.primaryColor,
              ),
              SizedBox(width: 8),
              Text(
                'Progreso del Juego',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppConstants.primaryColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pistas Descubiertas',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      '0 / ${game.clueCount}', // TODO: Implementar conteo real
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey[200],
                ),
                child: Center(
                  child: Text(
                    '0%', // TODO: Implementar porcentaje real
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppConstants.primaryColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(Game game) {
    return Row(
      children: [
        if (game.isActive) ...[
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _scanQR(game),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.primaryColor,
                foregroundColor: Colors.white,
              ),
              icon: Icon(Icons.qr_code_scanner),
              label: Text('Escanear QR'),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _viewGameDetails(game),
              icon: Icon(Icons.info_outline),
              label: Text('Detalles'),
            ),
          ),
        ] else if (game.isWaiting) ...[
          Expanded(
            child: OutlinedButton(
              onPressed: () => _viewGameDetails(game),
              child: Text('Esperando inicio del juego'),
            ),
          ),
        ] else ...[
          Expanded(
            child: OutlinedButton(
              onPressed: () => _viewGameDetails(game),
              child: Text('Ver Resumen'),
            ),
          ),
        ],
      ],
    );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  Future<void> _loadUserGames() async {
    final gamesProvider = context.read<GamesProvider>();
    await gamesProvider.loadGames();
  }

  Future<void> _refreshGames() async {
    final gamesProvider = context.read<GamesProvider>();
    await gamesProvider.loadGames();
  }

  void _scanQR(Game game) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QRScannerPage(
          gameId: game.id!,
          gameName: game.name ?? 'Juego sin nombre',
        ),
      ),
    );
  }

  void _viewGameDetails(Game game) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(game.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Descripción:'),
            SizedBox(height: 4),
            Text(
              game.description,
              style: TextStyle(color: Colors.grey[600]),
            ),
            SizedBox(height: 12),
            Text('Estado: ${game.statusText}'),
            SizedBox(height: 4),
            Text('Jugadores: ${game.playerIds.length}/${game.maxPlayers}'),
            SizedBox(height: 4),
            Text('Pistas totales: ${game.clueCount}'),
            if (game.startedAt != null) ...[
              SizedBox(height: 4),
              Text('Iniciado: ${_formatDate(game.startedAt!)}'),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cerrar'),
          ),
          if (game.isActive)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _scanQR(game);
              },
              child: Text('Escanear QR'),
            ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}