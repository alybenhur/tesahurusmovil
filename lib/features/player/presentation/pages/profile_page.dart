import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../player/presentation/providers/player_stats_provider.dart';
import '../../../auth/presentation/providers/user_provider.dart';
import '../../../../shared/models/player_stats_models.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    // Cargar datos al inicializar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProvider = context.read<UserProvider>();
      final playerId = userProvider.currentUserId;

      if (playerId != null && playerId.isNotEmpty) {
        context.read<PlayerStatsProvider>().loadPlayerAchievementsStats(playerId);
      } else {
        print('❌ No hay usuario logueado para cargar estadísticas');
        // Opcional: mostrar error o redirigir al login
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<PlayerStatsProvider, UserProvider>(
      builder: (context, statsProvider, userProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Mi Perfil'),
            backgroundColor: AppConstants.primaryColor,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () => _showSettings(context),
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  final playerId = userProvider.currentUserId;
                  if (playerId != null && playerId.isNotEmpty) {
                    statsProvider.loadPlayerAchievementsStats(playerId);
                  }
                },
              ),
            ],
          ),
          body: _buildBody(context, statsProvider, userProvider),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, PlayerStatsProvider statsProvider, UserProvider userProvider) {
    // Verificar si hay usuario logueado
    if (!userProvider.isLoggedIn) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_off,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No hay usuario logueado',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Inicia sesión para ver tu perfil',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Información del perfil
          _buildProfileHeader(context, statsProvider, userProvider),
          const SizedBox(height: 24),

          // Estadísticas
          _buildStatsSection(context, statsProvider),
          const SizedBox(height: 24),

          // Historial
          _buildHistorySection(context, statsProvider, userProvider),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, PlayerStatsProvider statsProvider, UserProvider userProvider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppConstants.primaryColor,
            AppConstants.primaryColor.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Avatar
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.white,
            child: Icon(
              Icons.person,
              size: 60,
              color: AppConstants.primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          // Nombre del usuario real
          Text(
            userProvider.currentUserName ?? 'Usuario',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          // Título dinámico basado en logros
          Text(
            _getPlayerTitle(statsProvider),
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 8),
          // Nivel dinámico
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppConstants.secondaryColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Nivel ${_getPlayerLevel(statsProvider)}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Mostrar rol del usuario
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              userProvider.currentUserRole?.toString().split('.').last.toUpperCase() ?? 'PLAYER',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(BuildContext context, PlayerStatsProvider statsProvider) {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Estadísticas',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppConstants.primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          if (statsProvider.isLoading)
            const Center(child: CircularProgressIndicator())
          else
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    context,
                    'Tesoros Encontrados',
                    '${statsProvider.totalGamesWon}',
                    Icons.emoji_events,
                    AppConstants.secondaryColor,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    context,
                    'Partidas',
                    '${statsProvider.totalGamesPlayed}',
                    Icons.sports_esports,
                    AppConstants.primaryColor,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value,
      IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildHistorySection(BuildContext context, PlayerStatsProvider statsProvider, UserProvider userProvider) {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Historial Reciente',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppConstants.primaryColor,
            ),
          ),
          const SizedBox(height: 16),

          if (statsProvider.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: CircularProgressIndicator(),
              ),
            )
          else if (statsProvider.hasError)
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 48,
                    color: Colors.red[400],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Error al cargar historial',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.red[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    statsProvider.errorMessage ?? '',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      final playerId = userProvider.currentUserId;
                      if (playerId != null && playerId.isNotEmpty) {
                        statsProvider.loadPlayerAchievementsStats(playerId);
                      }
                    },
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            )
          else if (!statsProvider.hasGameHistory)
              Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.history,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No hay actividad reciente',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '¡Empieza a jugar para ver tu historial!',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              )
            else
            // Lista de juegos
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: statsProvider.gameHistory.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final game = statsProvider.gameHistory[index];
                  return _buildGameHistoryCard(context, game);
                },
              ),
        ],
      ),
    );
  }

  Widget _buildGameHistoryCard(BuildContext context, GameParticipationItem game) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: game.isWinner ? AppConstants.successColor : Colors.grey[300]!,
          width: game.isWinner ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con nombre y badge de ganador
          Row(
            children: [
              Expanded(
                child: Text(
                  game.gameDetails.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppConstants.primaryColor,
                  ),
                ),
              ),
              if (game.isWinner)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppConstants.successColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'GANADOR',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),

          // Descripción
          Text(
            game.gameDetails.description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[700],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),

          // Estadísticas del juego
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _buildGameStatChip(
                Icons.location_on,
                '${game.gameDetails.playerStats.cluesDiscovered}/${game.gameDetails.totalClues}',
                'Pistas',
              ),
              _buildGameStatChip(
                Icons.timer,
                game.gameDetails.completionTimeFormatted,
                'Tiempo',
              ),
              _buildGameStatChip(
                Icons.group,
                '${game.gameDetails.playerStats.totalParticipants}',
                'Jugadores',
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Fecha
          Text(
            'Completado: ${_formatDate(game.completedAt)}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameStatChip(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppConstants.primaryColor),
          const SizedBox(width: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Métodos auxiliares
  String _getPlayerTitle(PlayerStatsProvider statsProvider) {
    final wins = statsProvider.totalGamesWon;
    final totalGames = statsProvider.totalGamesPlayed;

    if (totalGames == 0) return 'Cazatesoros Novato';
    if (wins == 0 && totalGames > 0) return 'Explorador en Entrenamiento';
    if (wins < 3) return 'Explorador Principiante';
    if (wins < 10) return 'Cazatesoros Experimentado';
    if (wins < 25) return 'Maestro Explorador';
    return 'Leyenda del Tesoro';
  }

  int _getPlayerLevel(PlayerStatsProvider statsProvider) {
    final totalGames = statsProvider.totalGamesPlayed;
    final wins = statsProvider.totalGamesWon;

    // Nivel basado en participación y victorias
    final baseLevel = (totalGames / 3).floor() + 1;
    final bonusLevel = (wins / 2).floor();

    return baseLevel + bonusLevel;
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays}d atrás';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h atrás';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m atrás';
    } else {
      return 'Hace un momento';
    }
  }

  void _showSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Editar Perfil'),
              onTap: () {
                Navigator.pop(context);
                _showEditProfile(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text('Notificaciones'),
              onTap: () {
                Navigator.pop(context);
                _showNotificationSettings(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip),
              title: const Text('Privacidad'),
              onTap: () {
                Navigator.pop(context);
                _showPrivacySettings(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.help),
              title: const Text('Ayuda'),
              onTap: () {
                Navigator.pop(context);
                _showHelp(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showEditProfile(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Perfil'),
        content: const Text('Esta función estará disponible próximamente.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _showNotificationSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Configuración de Notificaciones'),
        content: const Text('Esta función estará disponible próximamente.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _showPrivacySettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Configuración de Privacidad'),
        content: const Text('Esta función estará disponible próximamente.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _showHelp(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ayuda'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('¿Cómo jugar?'),
            SizedBox(height: 8),
            Text('1. Únete o crea un juego'),
            Text('2. Busca pistas en el mapa'),
            Text('3. Llega a las ubicaciones marcadas'),
            Text('4. Resuelve los desafíos'),
            Text('5. ¡Encuentra el tesoro!'),
          ],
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
}