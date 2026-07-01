// lib/features/game/presentation/pages/home_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // ✅ CORREGIDO: Usar provider tradicional
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/models/clue_models.dart';
import '../../../admin/presentation/pages/admin_page.dart';
import '../../../../shared/models/game_models.dart';
import '../../../auth/presentation/providers/user_provider.dart';
import '../../../game/presentation/providers/game_provider.dart';
import '../../../map/presentation/pages/map_page.dart';
import '../../../player/presentation/pages/player_my_games_page.dart';
import '../../../player/presentation/pages/profile_page.dart';
import '../../../player/presentation/pages/player_game_list_page.dart';
import '../../../sponsor/presentation/pages/sponsor_main_page.dart';
import '../../../sponsor/presentation/providers/sponsor_provider.dart' as sponsor_dashboard;
import 'qr_scanner_page.dart';
import '../../../../shared/models/user_models.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../../player/presentation/providers/player_stats_provider.dart';

// ✅ CORREGIDO: Cambiar de ConsumerStatefulWidget a StatefulWidget
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

// ✅ CORREGIDO: Cambiar de ConsumerState a State
class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
    });
  }

  Future<void> _initializeData() async {
    if (!mounted) return;

    try {
      final userProvider = context.read<UserProvider>();
      final gamesProvider = context.read<GamesProvider>();
      final activeGamesProvider = context.read<ActiveGamesProvider>();
      final playerStatsProvider = context.read<PlayerStatsProvider>();
      final sponsorProvider = context.read<sponsor_dashboard.SponsorProvider>();

      // Inicializar UserProvider si no hay usuario actual
      if (userProvider.currentUser == null) {
        await userProvider.initialize();
      }

      final currentUser = userProvider.currentUser;
      if (currentUser == null) return;

      // Cargar datos según el rol específico
      switch (currentUser.role) {
        case UserRole.admin:
          print('🔧 Inicializando datos para admin: ${currentUser.id}');
          await gamesProvider.loadGames(adminId: currentUser.id);
          break;

        case UserRole.player:
          print('🎮 Inicializando datos para jugador: ${currentUser.id}');
          await activeGamesProvider.loadActiveGames();
          await playerStatsProvider.loadPlayerWins(currentUser.id);
          break;

        case UserRole.sponsor:
          print('💼 Inicializando datos para sponsor: ${currentUser.id}');
          await sponsorProvider.loadAvailableGames(currentUser.id);
          break;

        case UserRole.moderator:
          print('👮 Inicializando datos para moderator');
          await activeGamesProvider.loadActiveGames();
          break;
      }

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      print('❌ Error inicializando datos: $e');
      if (mounted) {
        CustomSnackBar.showError(context, 'Error al cargar datos: $e');
        setState(() {
          _isInitialized = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Cargando datos...'),
            ],
          ),
        ),
      );
    }

    // ✅ CORREGIDO: Usar Consumer de provider tradicional
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final currentUser = userProvider.currentUser;

        if (currentUser == null) {
          return const Scaffold(
            body: Center(child: Text('Cargando usuario...')),
          );
        }

        // Construir páginas según el rol
        final List<Widget> pages = _buildPagesForRole(currentUser.role);

        // Para administradores, iniciar en el tab "Admin" si está disponible
        if (currentUser.role == UserRole.admin && _currentIndex == 0) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            setState(() {
              _currentIndex = pages.length - 2; // Índice del tab Admin
            });
          });
        }

        return Scaffold(
          body: IndexedStack(
            index: _currentIndex,
            children: pages,
          ),
          bottomNavigationBar: _buildBottomNavigationBar(currentUser.role),
        );
      },
    );
  }

  // Construir páginas según el rol
  List<Widget> _buildPagesForRole(UserRole role) {
    switch (role) {
      case UserRole.sponsor:
        return [
          const SponsorMainPage(), // Página principal de sponsor
          const MapPage(),         // Mapa (opcional para sponsors)
          const ProfilePage(),     // Perfil
        ];

      case UserRole.admin:
        return [
          GameDashboard(isAdmin: true),
          const MapPage(),
          const AdminPage(),
          const ProfilePage(),
        ];

      case UserRole.player:
      case UserRole.moderator:
      default:
        return [
          GameDashboard(isAdmin: false),
          const MapPage(),
          const ProfilePage(),
        ];
    }
  }

  // Construir BottomNavigationBar según el rol
  BottomNavigationBar _buildBottomNavigationBar(UserRole role) {
    List<BottomNavigationBarItem> items;

    switch (role) {
      case UserRole.sponsor:
        items = [
          const BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Mapa',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ];
        break;

      case UserRole.admin:
        items = [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Panel',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Mapa',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.admin_panel_settings),
            label: 'Admin',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ];
        break;

      case UserRole.player:
      case UserRole.moderator:
      default:
        items = [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Inicio',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Mapa',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ];
        break;
    }

    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index) => setState(() => _currentIndex = index),
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: AppConstants.primaryColor,
      unselectedItemColor: Colors.grey[600],
      items: items,
    );
  }
}

// ✅ CORREGIDO: Cambiar de ConsumerWidget a StatelessWidget
class GameDashboard extends StatelessWidget {
  final bool isAdmin;

  const GameDashboard({super.key, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    // ✅ CORREGIDO: Usar Consumer de provider tradicional
    return Consumer4<GamesProvider, UserProvider, GameProvider, PlayerStatsProvider>(
      builder: (context, gamesProvider, userProvider, gameProvider, playerStatsProvider, child) {
        final currentUser = userProvider.currentUser;
        final currentGame = gameProvider.game;

        if (currentUser == null) {
          return const Scaffold(
            body: Center(child: Text('Cargando usuario...')),
          );
        }

        // Verificación para sponsor
        if (currentUser.role == UserRole.sponsor) {
          // Si por alguna razón un sponsor llega aquí, mostrar mensaje
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.business, size: 64, color: AppConstants.primaryColor),
                  SizedBox(height: 16),
                  Text('Redirigiendo al dashboard de sponsor...'),
                ],
              ),
            ),
          );
        }

        if (isAdmin) {
          // Para administradores, mostrar mensaje para usar el tab Admin
          return Scaffold(
            appBar: AppBar(
              title: const Text('Panel de Administrador'),
              backgroundColor: AppConstants.primaryColor,
              foregroundColor: Colors.white,
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.admin_panel_settings, size: 64, color: AppConstants.primaryColor),
                    const SizedBox(height: 16),
                    Text(
                      'Gestión de Juegos',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppConstants.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Por favor, usa el panel de administración para gestionar tus juegos.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.grey[700],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => _navigateToTab(context, 2),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConstants.primaryColor,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Ir al Panel de Admin'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // Lógica para jugadores
        final games = gamesProvider.games;
        final userGames = games
            .where((game) =>
        game.playerIds.contains(currentUser.id) &&
            game.status == GameStatus.active)
            .toList();
        final availableGames = games
            .where((game) =>
        game.status == GameStatus.active &&
            !game.playerIds.contains(currentUser.id) &&
            game.availableSlots > 0)
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Treasure Hunt Montería'),
            backgroundColor: AppConstants.primaryColor,
            foregroundColor: Colors.white,
            elevation: 0,
            actions: [
              if (currentGame != null)
                IconButton(
                  icon: const Icon(Icons.qr_code_scanner),
                  onPressed: () {
                    if (currentGame.id == null) {
                      CustomSnackBar.showError(
                        context,
                        'El juego activo no tiene un ID válido. Selecciona otro juego.',
                      );
                      return;
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => QRScannerPage(
                          gameId: currentGame.id!,
                          gameName: currentGame.name ?? 'Juego sin nombre',
                        ),
                      ),
                    );
                  },
                ),
            ],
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
                stops: [0.0, 0.3],
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Bienvenida
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.waving_hand,
                                color: Colors.amber[600],
                                size: 28,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                '¡Bienvenido, ${currentUser.name ?? 'Invitado'}!',
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppConstants.primaryColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            currentGame != null
                                ? 'Tienes un juego activo: ${currentGame.name ?? 'Sin nombre'}. ¡Ve a buscar pistas!'
                                : 'Explora Montería y descubre tesoros ocultos en la ciudad',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Estadísticas rápidas
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            context,
                            'Juegos ganados',
                            playerStatsProvider.totalWins.toString(),
                            Icons.emoji_events,
                            AppConstants.secondaryColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Juego actual si existe
                    if (currentGame != null) ...[
                      _buildCurrentGameSection(context, currentGame),
                      const SizedBox(height: 24),
                    ],

                    // Juegos activos del usuario
                    if (userGames.isNotEmpty) ...[
                      Text(
                        'Mis Juegos Activos',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppConstants.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...userGames.map((game) => _buildGameCard(context, game, true)),
                      const SizedBox(height: 24),
                    ],

                    // Juegos disponibles para unirse
                    if (availableGames.isNotEmpty) ...[
                      Text(
                        'Juegos Disponibles',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppConstants.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...availableGames.map((game) => _buildGameCard(context, game, false)),
                    ],

                    // Opciones para jugadores
                    const SizedBox(height: 24),
                    Text(
                      'Opciones de Jugador',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppConstants.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.9,
                      children: [
                        _buildActionCard(
                          context,
                          'Juegos Disponibles',
                          'Ver y unirse a juegos activos',
                          Icons.games,
                          AppConstants.primaryColor,
                              () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PlayerGameListPage(),
                            ),
                          ),
                        ),
                        _buildActionCard(
                          context,
                          'Mis Juegos',
                          'Ver progreso en juegos unidos',
                          Icons.track_changes,
                          AppConstants.secondaryColor,
                              () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const PlayerMyGamesPage(),
                            ),
                          ),
                        ),
                        _buildActionCard(
                          context,
                          'Escanear QR',
                          'Busca códigos QR de pistas',
                          Icons.qr_code_scanner,
                          AppConstants.accentColor,
                              () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => QRScannerPage(),
                              ),
                            );
                          },
                        ),
                        _buildActionCard(
                          context,
                          'Ver Mapa',
                          'Explora la zona de juego',
                          Icons.map,
                          Colors.green,
                              () => _navigateToTab(context, 1),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Botón para tutorial
                    Center(
                      child: OutlinedButton(
                        onPressed: () => _showTutorial(context),
                        child: const Text('Ver Tutorial'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCurrentGameSection(BuildContext context, Game game) {
    return Consumer<GamesProvider>(
      builder: (context, gameProvider, child) {
        final visibleClues = gameProvider.getVisibleCluesForGame(game.id ?? '');
        final nextClue = visibleClues
            .where((clue) => clue.status == ClueStatus.hidden)
            .isNotEmpty
            ? visibleClues.where((clue) => clue.status == ClueStatus.hidden).first
            : null;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppConstants.successColor,
                AppConstants.successColor.withOpacity(0.8),
              ],
            ),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.play_circle,
                    color: Colors.white,
                    size: 28,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Juego Activo: ${game.name ?? 'Sin nombre'}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (nextClue != null) ...[
                const Text(
                  'Próxima pista:',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  nextClue.hint ?? 'Sin pista disponible',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          if (game.id == null) {
                            CustomSnackBar.showError(
                              context,
                              'El juego no tiene un ID válido. Selecciona otro juego.',
                            );
                            return;
                          }
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => QRScannerPage(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppConstants.successColor,
                        ),
                        icon: const Icon(Icons.qr_code_scanner),
                        label: const Text('Escanear QR'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _navigateToTab(context, 1),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white),
                        ),
                        icon: const Icon(Icons.map),
                        label: const Text('Ver Mapa'),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                const Text(
                  '¡Felicidades! Has encontrado todas las pistas disponibles.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildGameCard(BuildContext context, Game game, bool isParticipating) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isParticipating
                ? AppConstants.successColor.withOpacity(0.1)
                : AppConstants.accentColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            isParticipating ? Icons.play_circle : Icons.group_add,
            color: isParticipating
                ? AppConstants.successColor
                : AppConstants.accentColor,
          ),
        ),
        title: Text(
          game.name ?? 'Juego sin nombre',
          style: const TextStyle(fontWeight: FontWeight.bold),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              game.description ?? 'Sin descripción',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 12,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.people, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      '${game.playerIds.length}/${game.maxPlayers}',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.location_on, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      '${game.clues?.length ?? 0} pistas',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        trailing: isParticipating
            ? ElevatedButton(
          onPressed: () {
            if (game.id == null) {
              CustomSnackBar.showError(
                context,
                'El juego no tiene un ID válido. Selecciona otro juego.',
              );
              return;
            }
            context.read<GameProvider>().setCurrentGame(game);
            _navigateToTab(context, 1);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppConstants.successColor,
            foregroundColor: Colors.white,
          ),
          child: const Text('Jugar'),
        )
            : OutlinedButton(
          onPressed: () => _joinGame(context, game),
          child: const Text('Unirse'),
        ),
      ),
    );
  }

  void _navigateToTab(BuildContext context, int tabIndex) {
    final homeState = context.findAncestorStateOfType<_HomePageState>();
    if (homeState != null && homeState.mounted) {
      homeState.setState(() {
        homeState._currentIndex = tabIndex;
      });
    }
  }

  Widget _buildStatCard(
      BuildContext context, String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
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
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(
      BuildContext context,
      String title,
      String subtitle,
      IconData icon,
      Color color,
      VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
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
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Flexible(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 4),
            Flexible(
              child: Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                  fontSize: 11,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _joinGame(BuildContext context, Game game) {
    if (game.id == null) {
      CustomSnackBar.showError(
        context,
        'El juego no tiene un ID válido. Selecciona otro juego.',
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Unirse a "${game.name ?? 'Juego sin nombre'}"'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(game.description ?? 'Sin descripción'),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.people, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text('${game.playerIds.length}/${game.maxPlayers} jugadores'),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text('${game.clues?.length ?? 0} pistas para descubrir'),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final currentUser = context.read<UserProvider>().currentUser;
              if (currentUser == null) {
                Navigator.pop(context);
                CustomSnackBar.showError(context, 'Usuario no autenticado');
                return;
              }

              final joinRequest = JoinGameRequest(
                playerName: currentUser.name ?? 'Invitado',
                playerId: currentUser.id,
              );

              final result = await context.read<GamesProvider>().joinGame(
                game.id!,
                joinRequest,
              );

              if (result.success && context.mounted) {
                if (result.data != null) {
                  context.read<GameProvider>().setCurrentGame(result.data!);
                }
                Navigator.pop(context);
                CustomSnackBar.showSuccess(
                  context,
                  result.message ?? 'Te has unido a "${game.name ?? 'Juego sin nombre'}"',
                );
                if (result.firstClue != null && result.firstClue!.id != null) {
                  CustomSnackBar.showSuccess(
                    context,
                    'Primera pista revelada: ${result.firstClue!.title ?? 'Sin título'}',
                  );
                  context.read<GamesProvider>().updateClue(result.firstClue!);
                } else {
                  CustomSnackBar.showWarning(
                    context,
                    'No se encontró la primera pista para este juego',
                  );
                }
              } else if (context.mounted) {
                Navigator.pop(context);
                CustomSnackBar.showError(
                  context,
                  result.message ?? 'Error al unirse al juego',
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryColor,
            ),
            child: const Text('Unirse'),
          ),
        ],
      ),
    );
  }

  void _showTutorial(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tutorial de Treasure Hunt'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('Bienvenido a Treasure Hunt Montería. Sigue estos pasos para jugar:'),
              SizedBox(height: 8),
              Text('1. Únete a un juego desde la sección "Juegos Disponibles".'),
              Text('2. Revisa las pistas disponibles en la sección "Juego Activo".'),
              Text('3. Usa el escáner QR para encontrar y validar pistas.'),
              Text('4. Explora el mapa para localizar las pistas en la ciudad.'),
              Text('5. Gana puntos y completa el juego descubriendo todas las pistas.'),
              SizedBox(height: 8),
              Text('¡Diviértete explorando Montería!'),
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
}