// lib/features/admin/presentation/pages/admin_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../game/presentation/providers/game_provider.dart';
import '../../../auth/presentation/providers/user_provider.dart';
import '../providers/sponsor_provider.dart';
import '../../../../shared/models/game_models.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../../../shared/widgets/confirmation_dialog.dart';
import 'create_game_page.dart';
import 'add_clue_page.dart';
import 'game_management_page.dart';
import 'sponsors_page.dart';
import 'create_sponsor_page.dart';
import '../widgets/create_auction_dialog.dart';
import '../../../../shared/models/auction_models.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({Key? key}) : super(key: key);

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> with TickerProviderStateMixin {
  late TabController _tabController;

  // Estados locales
  String _searchQuery = '';
  GameStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this); // ✅ Cambiado de 3 a 4

    // Cargar datos iniciales
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadInitialData() {
    final gameProvider = Provider.of<GamesProvider>(context, listen: false);
    final sponsorProvider = Provider.of<SponsorProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    // Inicializar SponsorProvider con UserProvider
    sponsorProvider.initialize(userProvider);

    // Cargar juegos del administrador
    gameProvider.loadGames(status: 'initial', adminId: userProvider.currentUserId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Administración'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          isScrollable: true, // ✅ Permitir scroll si las pestañas son muchas
          tabs: const [
            Tab(icon: Icon(Icons.games), text: 'Mis Juegos'),
            Tab(icon: Icon(Icons.business), text: 'Sponsors'), // ✅ Nueva pestaña
            Tab(icon: Icon(Icons.analytics), text: 'Estadísticas'),
            Tab(icon: Icon(Icons.settings), text: 'Configuración'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
            tooltip: 'Actualizar datos',
          ),
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'profile',
                child: ListTile(
                  leading: Icon(Icons.person),
                  title: Text('Mi Perfil'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'help',
                child: ListTile(
                  leading: Icon(Icons.help),
                  title: Text('Ayuda'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Cerrar Sesión'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer3<GameProvider, GamesProvider, SponsorProvider>( // ✅ Consumer3 para incluir SponsorProvider
        builder: (context, gameProvider, gamesProvider, sponsorProvider, child) {
          return TabBarView(
            controller: _tabController,
            children: [
              _buildMyGamesTab(gamesProvider, gameProvider),
              _buildSponsorsTab(sponsorProvider), // ✅ Nueva pestaña de sponsors
              _buildStatsTab(gameProvider),
              _buildSettingsTab(gameProvider),
            ],
          );
        },
      ),
      floatingActionButton: _buildFloatingActionButton(), // ✅ FAB contextual
    );
  }

  // ✅ FloatingActionButton contextual según la pestaña activa
  Widget _buildFloatingActionButton() {
    return AnimatedBuilder(
      animation: _tabController,
      builder: (context, child) {
        switch (_tabController.index) {
          case 0: // Pestaña de Juegos
            return FloatingActionButton.extended(
              onPressed: _createNewGame,
              icon: const Icon(Icons.add),
              label: const Text('Crear Juego'),
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
              heroTag: "create_game", // ✅ Evitar conflictos de hero
            );
          case 1: // Pestaña de Sponsors
            return FloatingActionButton.extended(
              onPressed: _createNewSponsor,
              icon: const Icon(Icons.add),
              label: const Text('Crear Sponsor'),
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
              heroTag: "create_sponsor", // ✅ Evitar conflictos de hero
            );
          default:
            return const SizedBox.shrink(); // No mostrar FAB en otras pestañas
        }
      },
    );
  }

  Widget _buildMyGamesTab(GamesProvider gameProvider, GameProvider solo) {
    return Column(
      children: [
        _buildSearchAndFilter(),
        Expanded(
          child: _buildGamesList(gameProvider, solo),
        ),
      ],
    );
  }

  // ✅ Nueva pestaña de Sponsors
  Widget _buildSponsorsTab(SponsorProvider sponsorProvider) {
    return const SponsorsPage();
  }

  Widget _buildSearchAndFilter() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[50],
      child: Column(
        children: [
          // Barra de búsqueda
          TextField(
            decoration: InputDecoration(
              hintText: 'Buscar juegos...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value.toLowerCase();
              });
            },
          ),
          const SizedBox(height: 12),

          // Filtros
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<GameStatus?>(
                  value: _selectedStatus,
                  decoration: InputDecoration(
                    labelText: 'Estado',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('Todos los estados'),
                    ),
                    ...GameStatus.values.map(
                          (status) => DropdownMenuItem(
                        value: status,
                        child: Text(_getStatusText(status)),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedStatus = value;
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: _clearFilters,
                icon: const Icon(Icons.clear),
                label: const Text('Limpiar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[600],
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGamesList(GamesProvider gameProvider,GameProvider gameonlyProvider ) {
    if (gameProvider.isLoading) {
      return const LoadingWidget(message: 'Cargando juegos...');
    }

    if (gameProvider.hasError) {
      return ErrorDisplayWidget(
        message: gameProvider.errorMessage ?? 'Error al cargar juegos',
        onRetry: _refreshData,
      );
    }

    final adminId = context.read<UserProvider>().currentUser?.id ?? '';
    final myGames = gameProvider.getGamesByAdmin(adminId);
    //final myGames = gameProvider.myGames;
    final filteredGames = _filterGames(myGames);

    if (filteredGames.isEmpty) {
      if (myGames.isEmpty) {
        return EmptyStateWidget(
          title: '¡Crea tu primer juego!',
          subtitle: 'No tienes juegos creados aún.\nComienza creando un emocionante juego de búsqueda del tesoro.',
          icon: Icons.games,
          actionText: 'Crear Juego',
          onAction: _createNewGame,
        );
      } else {
        return const EmptyStateWidget(
          title: 'No se encontraron juegos',
          subtitle: 'Prueba ajustando los filtros de búsqueda.',
          icon: Icons.search_off,
        );
      }
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filteredGames.length,
        itemBuilder: (context, index) {
          final game = filteredGames[index];
          return _buildGameCard(game, gameProvider);
        },
      ),
    );
  }

  Widget _buildGameCard(Game game, GamesProvider gameProvider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _viewGameDetails(game),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con título y estado
              Row(
                children: [
                  Expanded(
                    child: Text(
                      game.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _buildStatusChip(game.status),
                ],
              ),
              const SizedBox(height: 8),

              // Descripción
              Text(
                game.description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),

              // Información del juego
              Row(
                children: [
                  _buildInfoChip(
                    icon: Icons.people,
                    label: '${game.playerIds.length}/${game.maxPlayers}',
                    color: Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  _buildInfoChip(
                    icon: Icons.lightbulb,
                    label: '${game.clues?.length} pistas',
                    color: Colors.orange,
                  ),
                  const SizedBox(width: 8),
                  if (game.startedAt != null)
                    _buildInfoChip(
                      icon: Icons.access_time,
                      label: _formatDate(game.startedAt!),
                      color: Colors.green,
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Acciones
              Row(
                children: [
                  if (game.isWaiting && game.clues!.isNotEmpty)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _startGame(game, gameProvider),
                        icon: const Icon(Icons.play_arrow, size: 18),
                        label: const Text('Iniciar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  if (game.isWaiting && game.clues!.isNotEmpty) const SizedBox(width: 8),

                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _manageGame(game),
                      icon: const Icon(Icons.settings, size: 18),
                      label: const Text('Gestionar'),
                    ),
                  ),
                  const SizedBox(width: 8),

                  PopupMenuButton<String>(
                    onSelected: (action) => _handleGameAction(action, game, gameProvider),
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'add_clue',
                        child: ListTile(
                          leading: Icon(Icons.add_circle),
                          title: Text('Agregar Pistas'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      if (game.isWaiting)
                        const PopupMenuItem(
                          value: 'create_auction',
                          child: ListTile(
                            leading: Icon(Icons.gavel),
                            title: Text('Crear Subasta'),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      const PopupMenuItem(
                        value: 'view_qr',
                        child: ListTile(
                          leading: Icon(Icons.qr_code),
                          title: Text('Ver QR'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'duplicate',
                        child: ListTile(
                          leading: Icon(Icons.copy),
                          title: Text('Duplicar'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: ListTile(
                          leading: Icon(Icons.delete, color: Colors.red),
                          title: Text('Eliminar', style: TextStyle(color: Colors.red)),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                    child: const Icon(Icons.more_vert),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(GameStatus status) {
    Color color;
    String text;
    IconData icon;

    switch (status) {
      case GameStatus.waiting:
        color = Colors.orange;
        text = 'Esperando';
        icon = Icons.hourglass_empty;
        break;
      case GameStatus.active:
        color = Colors.green;
        text = 'Activo';
        icon = Icons.play_arrow;
        break;
      case GameStatus.completed:
        color = Colors.blue;
        text = 'Completado';
        icon = Icons.check_circle;
        break;
      case GameStatus.cancelled:
        color = Colors.red;
        text = 'Cancelado';
        icon = Icons.cancel;
        break;
      case GameStatus.paused:
        color = Colors.blue;
        text = 'Pausado';
        icon = Icons.check_circle;
        throw UnimplementedError();
    }

    return Chip(
      avatar: Icon(icon, size: 16, color: Colors.white),
      label: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
      backgroundColor: color,
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsTab(GameProvider gameProvider) {
    return const Center(
      child: Text(
        'Estadísticas\n(Próximamente)',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 18,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _buildSettingsTab(GameProvider gameProvider) {
    return const Center(
      child: Text(
        'Configuración\n(Próximamente)',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 18,
          color: Colors.grey,
        ),
      ),
    );
  }

  // Métodos de utilidad
  List<Game> _filterGames(List<Game> games) {
    return games.where((game) {
      // Filtro por búsqueda
      final matchesSearch = _searchQuery.isEmpty ||
          game.name.toLowerCase().contains(_searchQuery) ||
          game.description.toLowerCase().contains(_searchQuery);

      // Filtro por estado
      final matchesStatus = _selectedStatus == null || game.status == _selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  String _getStatusText(GameStatus status) {
    switch (status) {
      case GameStatus.waiting:
        return 'Esperando';
      case GameStatus.active:
        return 'Activo';
      case GameStatus.completed:
        return 'Completado';
      case GameStatus.cancelled:
        return 'Cancelado';
      case GameStatus.paused:
        return 'Pausado';

    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  // Métodos de acciones
  void _createNewGame() async {
    final result = await Navigator.of(context).push<Game>(
      MaterialPageRoute(
        builder: (context) => const CreateGamePage(),
      ),
    );

    if (result != null) {
      _refreshData();
    }
  }

  // ✅ Nuevo método para crear sponsors
  void _createNewSponsor() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const CreateSponsorPage(),
      ),
    );

    if (result != null) {
      _refreshData();
      if (mounted) {
        CustomSnackBar.showSuccess(
          context,
          'Sponsor creado exitosamente',
        );
      }
    }
  }

  void _createAuction(Game game) async {
    // Validar que el juego esté en estado "waiting"
    if (!game.isWaiting) {
      CustomSnackBar.showError(
        context,
        'Solo se pueden crear subastas para juegos en estado "Esperando"',
      );
      return;
    }

    // Mostrar el diálogo para crear la subasta
    final result = await showDialog<AuctionResponse>(
      context: context,
      barrierDismissible: false,
      builder: (context) => CreateAuctionDialog(game: game),
    );

    // Si se creó exitosamente la subasta, refrescar la lista
    if (result != null) {
      _refreshData();
    }
  }

  void _viewGameDetails(Game game) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => GameManagementPage(game: game),
      ),
    );
  }

  void _manageGame(Game game) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => GameManagementPage(game: game),
      ),
    );
  }

  void _startGame(Game game, GamesProvider gameProvider) async {
    debugPrint('🚀 Iniciando juego: ${game.id} - ${game.name}');

    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Iniciar Juego',
      message: '¿Estás seguro de que quieres iniciar "${game.name}"?\n\nUna vez iniciado, no podrás modificar las pistas.',
      confirmText: 'Iniciar',
      confirmColor: Colors.green,
      icon: Icons.play_arrow,
      onConfirm: () {},
    );
    debugPrint('📝 Diálogo confirmado: $confirmed');
    if (confirmed == true) {
      debugPrint('🚀 Se confirmo');
      final userProvider = context.read<UserProvider>();
      final adminId = userProvider.currentUserId;
      debugPrint(adminId);

      if (adminId != null) {
        debugPrint('📩 Enviando solicitud para iniciar juego: ${game.id}, adminId: $adminId');
        final result = await gameProvider.startGame(
          game.id!,
          userProvider.currentUserId!,
        );

        if (result) {
          debugPrint('✅ Juego iniciado exitosamente');
          // Forzar recarga de juegos para reflejar cambios en backend
          await gameProvider.loadGames(adminId: adminId);
          if (mounted) {
            CustomSnackBar.showSuccess(
              context,
              'Juego "${game.name}" iniciado exitosamente',
            );
          }
        } else {
          debugPrint('❌ Error al iniciar juego: ${gameProvider.errorMessage}');
          if (mounted) {
            CustomSnackBar.showError(
              context,
              gameProvider.errorMessage ?? 'Error al iniciar el juego',
            );
          }
        }
      } else {
        debugPrint('⚠️ adminId no definido');
        if (mounted) {
          CustomSnackBar.showError(
            context,
            'Error: No se encontró información del administrador',
          );
        }
      }
    }
    debugPrint('🏁 Finalizando flujo de iniciar juego');
    debugPrint('');
  }

  void _handleGameAction(String action, Game game, GamesProvider gameProvider) {
    switch (action) {
      case 'add_clue':
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => AddCluePage(
              gameId: game.id!,
              game: game,
            ),
          ),
        );
        break;
      case 'create_auction':
        _createAuction(game);
        break;
      case 'view_qr':
        _showQRCode(game);
        break;
      case 'duplicate':
        _duplicateGame(game, gameProvider);
        break;
      case 'delete':
        _deleteGame(game, gameProvider);
        break;
    }
  }

  void _showQRCode(Game game) {
    // TODO: Implementar mostrar QR del juego
    CustomSnackBar.showInfo(context, 'Función QR próximamente');
  }

  void _duplicateGame(Game game, GamesProvider gameProvider) {
    // TODO: Implementar duplicar juego
    CustomSnackBar.showInfo(context, 'Función duplicar próximamente');
  }

  void _deleteGame(Game game, GamesProvider gameProvider) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Eliminar Juego',
      message: '¿Estás seguro de que quieres eliminar "${game.name}"?\n\nEsta acción no se puede deshacer.',
      confirmText: 'Eliminar',
      confirmColor: Colors.red,
      icon: Icons.delete,
      onConfirm: () {},
    );

    if (confirmed == true) {
      final userProvider = context.read<UserProvider>();
      final result = await gameProvider.deleteGame(
        game.id!,
        userProvider.currentUserId!,
      );

      if (result) {
        CustomSnackBar.showSuccess(
          context,
          'Juego "${game.name}" eliminado exitosamente',
        );
      } else {
        CustomSnackBar.showError(
          context,
          'Error al eliminar el juego',
        );
      }
    }
  }

  void _clearFilters() {
    setState(() {
      _searchQuery = '';
      _selectedStatus = null;
    });
  }

  Future<void> _refreshData() async {
    final gameProvider = Provider.of<GamesProvider>(context, listen: false);
    final sponsorProvider = Provider.of<SponsorProvider>(context, listen: false);

    // Refrescar datos según la pestaña activa
    switch (_tabController.index) {
      case 0: // Juegos
        await gameProvider.loadGames();
        break;
      case 1: // Sponsors
        await sponsorProvider.refresh();
        break;
      default:
      // Refrescar ambos por defecto
        await Future.wait([
          gameProvider.loadGames(),
          sponsorProvider.refresh(),
        ]);
    }
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'profile':
      // TODO: Navegar a perfil
        CustomSnackBar.showInfo(context, 'Perfil próximamente');
        break;
      case 'help':
      // TODO: Mostrar ayuda
        CustomSnackBar.showInfo(context, 'Ayuda próximamente');
        break;
      case 'logout':
        _logout();
        break;
    }
  }

  void _logout() async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Cerrar Sesión',
      message: '¿Estás seguro de que quieres cerrar sesión?',
      confirmText: 'Cerrar Sesión',
      confirmColor: Colors.red,
      icon: Icons.logout,
      onConfirm: () {},
    );

    if (confirmed == true) {
      // TODO: Implementar logout
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }
}