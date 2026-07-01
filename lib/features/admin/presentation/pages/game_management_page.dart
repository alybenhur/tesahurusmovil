import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as provider;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/models/game_models.dart';
import '../../../game/presentation/providers/game_provider.dart';
import 'package:flutter/services.dart';
import 'qr_print_page.dart';
import '../../../../shared/models/clue_models.dart';
import '../../../../shared/services/clue_api_service.dart';
import '../../../../shared/widgets/unified_clue_dialog.dart';
import '../../../../features/auth/presentation/providers/user_provider.dart';
// âœ… IMPORTS para Sponsors
import '../../../../shared/models/game_sponsor_association_models.dart';
import '../../../../shared/services/game_sponsor_api_service.dart';
import '../../../../shared/services/sponsor_api_service.dart'; // ðŸ†• NUEVO IMPORT
import '../providers/game_sponsor_provider.dart';
import '../../../../shared/widgets/add_sponsor_to_game_dialog.dart';
import '../../../../shared/widgets/edit_clue_dialog.dart';
import '../../../../shared/widgets/edit_sponsor_association_dialog.dart';

class GameManagementPage extends ConsumerStatefulWidget {
  final Game game;

  const GameManagementPage({
    super.key,
    required this.game,
  });

  @override
  ConsumerState<GameManagementPage> createState() => _GameManagementPageState();
}

class _GameManagementPageState extends ConsumerState<GameManagementPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Clue> _gameClues = [];
  bool _isLoadingClues = true;
  String? _cluesError;

  // âœ… Estados para sponsors
  bool _isLoadingSponsors = false;
  String? _sponsorsError;

  @override
  void initState() {
    super.initState();
    // âœ… TabController dinÃ¡mico
    final tabCount = widget.game.status == GameStatus.waiting ? 4 : 3;
    _tabController = TabController(length: tabCount, vsync: this);
    _loadGameClues();

    // âœ… Cargar sponsors si el juego estÃ¡ en waiting
    if (widget.game.status == GameStatus.waiting) {
      _loadGameSponsors();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  bool _checkAuthentication(UserProvider userProvider) {
    if (!userProvider.isAuthenticated || userProvider.token == null) {
      setState(() {
        _cluesError = 'Necesitas iniciar sesiÃ³n para acceder a las pistas';
        _isLoadingClues = false;
      });
      return false;
    }
    return true;
  }

  // âœ… Cargar sponsors del juego
  Future<void> _loadGameSponsors() async {
    if (widget.game.id == null) {
      setState(() {
        _isLoadingSponsors = false;
        _sponsorsError = 'ID del juego no disponible';
      });
      return;
    }

    try {
      setState(() {
        _isLoadingSponsors = true;
        _sponsorsError = null;
      });

      final userProvider = provider.Provider.of<UserProvider>(context, listen: false);
      final sponsorProvider = provider.Provider.of<GameSponsorProvider>(context, listen: false);

      // Inicializar el provider
      sponsorProvider.initialize(userProvider);

      final success = await sponsorProvider.loadGameAssociations(widget.game.id!);

      setState(() {
        _isLoadingSponsors = false;
        if (!success && sponsorProvider.hasError) {
          _sponsorsError = sponsorProvider.errorMessage;
        }
      });

    } catch (e) {
      setState(() {
        _sponsorsError = 'Error de conexiÃ³n: $e';
        _isLoadingSponsors = false;
      });
    }
  }

  Future<void> _loadGameClues() async {
    if (widget.game.id == null) {
      setState(() {
        _isLoadingClues = false;
        _cluesError = 'ID del juego no disponible';
      });
      return;
    }

    print('ðŸ”„ Loading clues for game: ${widget.game.id}');

    try {
      setState(() {
        _isLoadingClues = true;
        _cluesError = null;
      });

      final userProvider = provider.Provider.of<UserProvider>(context, listen: false);
      final response = await ClueApiService.getGameClues(widget.game.id!, token: userProvider.token!);

      if (response.success && response.data != null) {
        setState(() {
          _gameClues = response.data!;
          _isLoadingClues = false;
        });

        print('âœ… Loaded ${_gameClues.length} clues successfully');
        for (int i = 0; i < _gameClues.length; i++) {
          print('  Clue $i: ${_gameClues[i].title} (Order: ${_gameClues[i].order})');
        }
      } else {
        setState(() {
          _cluesError = response.message ?? 'Error al cargar pistas';
          _isLoadingClues = false;
        });

        print('âŒ Error loading clues: ${response.message}');
      }
    } catch (e) {
      setState(() {
        _cluesError = 'Error de conexiÃ³n: $e';
        _isLoadingClues = false;
      });

      print('âŒ Exception loading clues: $e');
    }
  }

  Future<void> _reloadGameClues() async {
    await _loadGameClues();
  }

  // âœ… Recargar sponsors
  Future<void> _reloadGameSponsors() async {
    await _loadGameSponsors();
  }

  // âœ… Mostrar diÃ¡logo para agregar sponsor
  void _showAddSponsorDialog() {
    final gameId = widget.game.id;
    if (gameId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: ID del juego no disponible'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false, // Prevenir cierre accidental
      builder: (context) => AddSponsorToGameDialog(
        gameId: gameId,
        parentContext: context,
        onSponsorAdded: (association) async {
          // Recargar la lista de sponsors cuando se agregue uno nuevo
          await _reloadGameSponsors();
        },
      ),
    );
  }

  // âœ… MÃ©todo para eliminar una asociaciÃ³n de sponsor
  Future<void> _deleteAssociation(GameSponsorAssociation association) async {
    if (widget.game.id == null || association.sponsorId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: IDs no disponibles'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Eliminar AsociaciÃ³n de Sponsor'),
        content: Text('Â¿EstÃ¡s seguro de que quieres eliminar la asociaciÃ³n con este sponsor? Esta acciÃ³n no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      setState(() {
        _isLoadingSponsors = true;
      });

      final sponsorProvider = provider.Provider.of<GameSponsorProvider>(context, listen: false);
      final success = await sponsorProvider.removeSponsorFromGame(widget.game.id!, association.sponsorId);

      if (success) {
        await _reloadGameSponsors();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white),
                  const SizedBox(width: 8),
                  Text('AsociaciÃ³n de sponsor eliminada exitosamente'),
                ],
              ),
              backgroundColor: AppConstants.successColor,
            ),
          );
        }
      } else {
        setState(() {
          _isLoadingSponsors = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al eliminar asociaciÃ³n: ${sponsorProvider.errorMessage ?? 'Error desconocido'}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isLoadingSponsors = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error de conexiÃ³n: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // âœ… MÃ©todo para eliminar una pista
  Future<void> _deleteClue(Clue clue) async {
    if (widget.game.id == null || clue.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: IDs no disponibles'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Eliminar Pista "${clue.title}"'),
        content: const Text('Â¿EstÃ¡s seguro de que quieres eliminar esta pista? Esta acciÃ³n no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      setState(() {
        _isLoadingClues = true;
      });

      final userProvider = provider.Provider.of<UserProvider>(context, listen: false);
      final response = await ClueApiService.deleteGameClue(
          widget.game.id!,
          clue.id!,
          adminId: widget.game.adminId,
          token: userProvider.token!
      );

      if (response.success) {
        await _reloadGameClues();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white),
                  const SizedBox(width: 8),
                  Text('Pista "${clue.title}" eliminada exitosamente'),
                ],
              ),
              backgroundColor: AppConstants.successColor,
            ),
          );
        }
      } else {
        setState(() {
          _isLoadingClues = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al eliminar pista: ${response.message}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _isLoadingClues = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error de conexiÃ³n: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // âœ… Tabs dinÃ¡micos
    final List<Tab> tabs = [
      const Tab(text: 'Pistas', icon: Icon(Icons.location_on)),
      const Tab(text: 'Mapa', icon: Icon(Icons.map)),
      const Tab(text: 'Jugadores', icon: Icon(Icons.people)),
    ];

    // âœ… Agregar pestaÃ±a Sponsors si el juego estÃ¡ en waiting
    if (widget.game.status == GameStatus.waiting) {
      tabs.add(const Tab(text: 'Sponsors', icon: Icon(Icons.business)));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.game.name ?? 'Sin nombre'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          // âœ… Scrollable cuando hay 4 pestaÃ±as
          isScrollable: widget.game.status == GameStatus.waiting,
          tabs: tabs,
        ),
        actions: [
          if (widget.game.status == GameStatus.waiting)
            PopupMenuButton<String>(
              onSelected: (value) => _handleGameAction(context, widget.game, value),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'start',
                  child: Row(
                    children: [
                      Icon(Icons.play_arrow),
                      SizedBox(width: 8),
                      Text('Iniciar Juego'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit),
                      SizedBox(width: 8),
                      Text('Editar'),
                    ],
                  ),
                ),
              ],
            ),
          IconButton(
            onPressed: _reloadGameClues,
            icon: const Icon(Icons.refresh),
            tooltip: 'Recargar pistas',
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: _buildTabViews(),
      ),
      // âœ… FloatingActionButton contextual
      floatingActionButton: _buildContextualFAB(),
    );
  }

  // âœ… Construir vistas de pestaÃ±as dinÃ¡micamente
  List<Widget> _buildTabViews() {
    final List<Widget> views = [
      _buildCluesTab(),
      _buildMapTab(),
      _buildPlayersTab(widget.game),
    ];

    // âœ… Agregar vista de sponsors si el juego estÃ¡ en waiting
    if (widget.game.status == GameStatus.waiting) {
      views.add(_buildSponsorsTab());
    }

    return views;
  }

  // âœ… CORREGIDO: FloatingActionButton contextual segÃºn pestaÃ±a activa
  Widget? _buildContextualFAB() {
    final currentIndex = _tabController.index;

    // PestaÃ±a Pistas (Ã­ndice 0) - ðŸ†• CORREGIDO: Ahora agrega pistas correctamente
    if (currentIndex == 0) {
      return FloatingActionButton(
        onPressed: () {
          final gameId = widget.game.id;
          if (gameId != null) {
            showDialog(
              context: context,
              builder: (context) => UnifiedClueDialog(
                gameId: gameId,
                currentCluesCount: _gameClues.length,
                onSave: (clue) async {
                  await _reloadGameClues();
                },
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Error: ID del juego no disponible'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        backgroundColor: AppConstants.primaryColor,
        child: const Icon(Icons.add, color: Colors.white), // ðŸ†• CORREGIDO: color blanco
      );
    }

    // âœ… PestaÃ±a Sponsors (Ã­ndice 3 cuando game.status == waiting)
    if (widget.game.status == GameStatus.waiting && currentIndex == 3) {
      return FloatingActionButton.extended(
        onPressed: () => _showAddSponsorDialog(),
        backgroundColor: AppConstants.accentColor,
        icon: const Icon(Icons.business, color: Colors.white),
        label: const Text('Agregar Sponsor', style: TextStyle(color: Colors.white)),
      );
    }

    // Para Mapa y Jugadores, no mostrar FAB
    return null;
  }

  // ðŸ†• NUEVO: Construir pestaÃ±a de Sponsors (REEMPLAZADO con asociaciones enriquecidas)
  Widget _buildSponsorsTab() {
    return provider.Consumer<GameSponsorProvider>(
      builder: (context, sponsorProvider, child) {
        return RefreshIndicator(
          onRefresh: _reloadGameSponsors,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header informativo
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppConstants.accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Sponsors Asociados',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (_isLoadingSponsors)
                              Row(
                                children: [
                                  SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.grey[600]!,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Cargando sponsors...',
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              )
                            else
                            // ðŸ†• NUEVO: Mostrar contador con asociaciones enriquecidas
                              FutureBuilder<List<GameSponsorAssociationInfo>>(
                                future: sponsorProvider.getEnrichedGameAssociations(widget.game.id ?? ''),
                                builder: (context, snapshot) {
                                  final count = snapshot.data?.length ?? sponsorProvider.getGameAssociations(widget.game.id ?? '').length;
                                  return Text(
                                    '$count sponsors asociados',
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.business,
                        size: 32,
                        color: AppConstants.accentColor,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Error state
                if (_sponsorsError != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error, color: Colors.red[700]),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Error al cargar sponsors',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red[700],
                                ),
                              ),
                              Text(
                                _sponsorsError!,
                                style: TextStyle(color: Colors.red[600]),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: _reloadGameSponsors,
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),

                if (_sponsorsError != null) const SizedBox(height: 16),

                // ðŸ†• NUEVO: Content con asociaciones enriquecidas
                Expanded(
                  child: _isLoadingSponsors
                      ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Cargando sponsors del juego...'),
                      ],
                    ),
                  )
                      : FutureBuilder<List<GameSponsorAssociationInfo>>(
                    future: sponsorProvider.getEnrichedGameAssociations(widget.game.id ?? ''),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 16),
                              Text('Cargando informaciÃ³n de sponsors...'),
                            ],
                          ),
                        );
                      }

                      final enrichedAssociations = snapshot.data ?? [];

                      if (enrichedAssociations.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.business_center,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No hay sponsors asociados',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Asocia sponsors para apoyar tu juego',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey[500],
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () => _showAddSponsorDialog(),
                                icon: const Icon(Icons.business),
                                label: const Text('Agregar Primer Sponsor'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppConstants.accentColor,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: enrichedAssociations.length,
                        itemBuilder: (context, index) {
                          final enrichedAssociation = enrichedAssociations[index];
                          return _buildEnrichedSponsorAssociationCard(enrichedAssociation);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ðŸ†• NUEVO: Construir card de asociaciÃ³n de sponsor enriquecida (REEMPLAZA _buildSponsorAssociationCard)
  Widget _buildEnrichedSponsorAssociationCard(GameSponsorAssociationInfo info) {
    final association = info.association;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Color(association.sponsorshipType.colorValue).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            IconData(association.sponsorshipType.iconCodePoint, fontFamily: 'MaterialIcons'),
            color: Color(association.sponsorshipType.colorValue),
          ),
        ),
        // ðŸ†• CAMBIO PRINCIPAL: Mostrar nombre del sponsor en lugar del ID
        title: Text(
          info.sponsorName ?? association.sponsorId,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            // ðŸ†• Indicar visualmente si se estÃ¡ mostrando el ID como fallback
            color: info.sponsorName != null ? Colors.black : Colors.grey[600],
          ),
        ),
        // ðŸ†• MEJORADO: Subtitle mÃ¡s informativo
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            // Mostrar ID del sponsor de forma discreta si tenemos el nombre
            if (info.sponsorName != null)
              Text(
                'ID: ${association.sponsorId}',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[500],
                  fontFamily: 'monospace',
                ),
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                // Chip de tipo de patrocinio
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Color(association.sponsorshipType.colorValue).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        IconData(association.sponsorshipType.iconCodePoint, fontFamily: 'MaterialIcons'),
                        size: 12,
                        color: Color(association.sponsorshipType.colorValue),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        association.sponsorshipType.displayName,
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(association.sponsorshipType.colorValue),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Chip de tipo de asociaciÃ³n
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: association.isGeneralSponsorship ? Colors.blue[100] : Colors.green[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    info.associationType, // Usa el mÃ©todo de GameSponsorAssociationInfo
                    style: TextStyle(
                      fontSize: 10,
                      color: association.isGeneralSponsorship ? Colors.blue[700] : Colors.green[700],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${association.totalUnlocks} desbloqueos',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ðŸ†• InformaciÃ³n adicional del sponsor si estÃ¡ disponible
                if (info.sponsorName != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.business, color: Colors.blue[700], size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Empresa: ${info.sponsorName}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue[700],
                                ),
                              ),
                              Text(
                                'ID: ${association.sponsorId}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.blue[600],
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (association.sponsorshipDescription != null) ...[
                            Text(
                              'DescripciÃ³n:',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(association.sponsorshipDescription!),
                            const SizedBox(height: 8),
                          ],
                          if (association.sponsorshipAmount != null) ...[
                            Text(
                              'Monto:',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text('\$${association.sponsorshipAmount!.toStringAsFixed(2)}'),
                            const SizedBox(height: 8),
                          ],
                          Text(
                            'Estado:',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Row(
                            children: [
                              Icon(
                                association.isActive ? Icons.check_circle : Icons.cancel,
                                size: 16,
                                color: association.isActive ? Colors.green : Colors.red,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                association.isActive ? 'Activo' : 'Inactivo',
                                style: TextStyle(
                                  color: association.isActive ? Colors.green : Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _editSponsorAssociation(info.association),
                          icon: const Icon(Icons.edit, size: 16),
                          label: const Text('Editar'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppConstants.primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: () => _deleteAssociation(association),
                          icon: const Icon(Icons.delete, size: 16),
                          label: const Text('Eliminar'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (association.unlockedFor.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Desbloqueado por:',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: association.unlockedFor.map((unlock) {
                      return Chip(
                        label: Text(
                          unlock.playerId,
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor: AppConstants.successColor.withOpacity(0.1),
                        side: BorderSide(color: AppConstants.successColor),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _isCollaborativeClue(Clue clue) {
    // El campo isCollaborative existe en el modelo Clue
    return clue.isCollaborative ?? false;
  }


  /// Mostrar diÃ¡logo para editar asociaciÃ³n de sponsor
  void _editSponsorAssociation(GameSponsorAssociation association) {
    final gameId = widget.game.id;
    if (gameId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: ID del juego no disponible'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false, // Prevenir cierre accidental
      builder: (context) => EditSponsorAssociationDialog(
        association: association,
        gameId: gameId,
        onAssociationUpdated: (updatedAssociation) async {
          // Recargar la lista de sponsors cuando se actualice la asociaciÃ³n
          await _reloadGameSponsors();

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.white),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                          updatedAssociation.clueId != null
                              ? 'Sponsor asociado a pista exitosamente'
                              : 'Sponsor convertido a general exitosamente'
                      ),
                    ),
                  ],
                ),
                backgroundColor: AppConstants.successColor,
                duration: const Duration(seconds: 3),
              ),
            );
          }
        },
      ),
    );
  }


  // ðŸ†• OPCIONAL: MÃ©todo para limpiar cache de sponsors
  void _clearSponsorCache() {
    final sponsorProvider = provider.Provider.of<GameSponsorProvider>(context, listen: false);
    sponsorProvider.clearSponsorCache();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Cache de sponsors limpiado'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Widget _buildCluesTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppConstants.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pistas Configuradas',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (_isLoadingClues)
                        Row(
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.grey[600]!,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Cargando pistas...',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        )
                      else
                        Text(
                          '${_gameClues.length} pistas creadas',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(
                  Icons.emoji_events,
                  size: 32,
                  color: AppConstants.secondaryColor,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_cluesError != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.error, color: Colors.red[700]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Error al cargar pistas',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red[700],
                          ),
                        ),
                        Text(
                          _cluesError!,
                          style: TextStyle(color: Colors.red[600]),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: _reloadGameClues,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          if (_cluesError != null) const SizedBox(height: 16),
          Expanded(
            child: _isLoadingClues
                ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Cargando pistas del juego...'),
                ],
              ),
            )
                : _gameClues.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.location_off,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No hay pistas configuradas',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Agrega pistas para que los jugadores puedan buscar tesoros',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[500],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => UnifiedClueDialog(
                          gameId: widget.game.id,
                          currentCluesCount: 0,
                          onSave: (clue) async {
                            await _reloadGameClues();
                          },
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Agregar Primera Pista'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            )
                : ListView.builder(
              itemCount: _gameClues.length,
              itemBuilder: (context, index) {
                final clue = _gameClues[index];
                return _buildClueCard(clue, widget.game);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapTab() {
    return FlutterMap(
      options: MapOptions(
        initialCenter: AppConstants.monteriaCenter,
        initialZoom: 15.0,
        minZoom: 10.0,
        maxZoom: 18.0,
      ),
      children: [
        TileLayer(
          urlTemplate: AppConstants.mapTileUrl,
          userAgentPackageName: 'com.example.treasure_hunt_monteria',
        ),
        MarkerLayer(
          markers: _gameClues.map((clue) {
            Color markerColor;
            switch (clue.status) {
              case ClueStatus.hidden:
                markerColor = Colors.grey;
                break;
              case ClueStatus.discovered:
                markerColor = AppConstants.secondaryColor;
                break;
              case ClueStatus.revealed:
                markerColor = AppConstants.successColor;
                break;

              case ClueStatus.active:
                markerColor = Colors.green;
                break;
              case ClueStatus.inactive:
                markerColor = Colors.orange;
                break;
              case ClueStatus.draft:
                markerColor = Colors.blue;
                break;
            }

            return Marker(
              point: clue.location != null
                  ? LatLng(clue.location!.latitude, clue.location!.longitude)
                  : AppConstants.monteriaCenter,
              child: GestureDetector(
                onTap: () => _showClueDetails(clue, widget.game),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: markerColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Text(
                    '${clue.order}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  /*Widget _buildClueCard(Clue clue, Game currentGame) {
    Color statusColor;
    IconData statusIcon;
    String statusText;

    switch (clue.status) {
      case ClueStatus.hidden:
        statusColor = Colors.grey;
        statusIcon = Icons.visibility_off;
        statusText = 'Oculta';
        break;
      case ClueStatus.discovered:
        statusColor = AppConstants.secondaryColor;
        statusIcon = Icons.search;
        statusText = 'Descubierta';
        break;
      case ClueStatus.revealed:
        statusColor = AppConstants.successColor;
        statusIcon = Icons.visibility;
        statusText = 'Revelada';
        break;
      case ClueStatus.active:
        statusColor = Colors.green;
        statusIcon = Icons.play_arrow;
        statusText = 'Activa';
        break;
      case ClueStatus.inactive:
        statusColor = Colors.orange;
        statusIcon = Icons.pause;
        statusText = 'Inactiva';
        break;
      case ClueStatus.draft:
        statusColor = Colors.blue;
        statusIcon = Icons.edit;
        statusText = 'Borrador';
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppConstants.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${clue.order}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppConstants.primaryColor,
            ),
          ),
        ),
        title: Text(
          clue.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(clue.description),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 12, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 10,
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pista:',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(clue.hint ?? 'Sin pista disponible'),
                          const SizedBox(height: 8),
                          Text(
                            'UbicaciÃ³n:',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            clue.location != null
                                ? '${clue.location!.latitude.toStringAsFixed(4)}, ${clue.location!.longitude.toStringAsFixed(4)}'
                                : 'Sin ubicaciÃ³n definida',
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'CÃ³digo QR:',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          clue.id != null && clue.id!.isNotEmpty
                              ? Text(
                            'ID: ${clue.id}',
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              color: Colors.purple,
                            ),
                          )
                              : const Text(
                            'Sin cÃ³digo QR disponible',
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      children: [
                        clue.id != null && clue.id!.isNotEmpty
                            ? Column(
                          children: [
                            QrImageView(
                              data: clue.id!,
                              version: QrVersions.auto,
                              size: 80.0,
                              backgroundColor: Colors.white,
                              padding: const EdgeInsets.all(4),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'ID: ${clue.id}',
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12,
                                color: Colors.purple,
                              ),
                            ),
                          ],
                        )
                            : Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.qr_code_2,
                            color: Colors.grey,
                            size: 40,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: clue.id != null && clue.id!.isNotEmpty
                              ? () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => QRPrintPage(
                                clue: clue,
                                game: currentGame,
                              ),
                            ),
                          )
                              : null,
                          icon: const Icon(Icons.print, size: 16),
                          label: const Text('Imprimir QR'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppConstants.accentColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                        if (currentGame.status == GameStatus.waiting) ...[
                          const SizedBox(height: 8),
                          ElevatedButton.icon(
                            onPressed: () => _deleteClue(clue),
                            icon: const Icon(Icons.delete, size: 16),
                            label: const Text('Eliminar'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                if (clue.discoveredBy != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppConstants.successColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.person,
                          size: 16,
                          color: AppConstants.successColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Descubierta por: ${clue.discoveredBy}',
                          style: TextStyle(
                            color: AppConstants.successColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }*/

  Widget _buildClueCard(Clue clue, Game currentGame) {
    Color statusColor;
    IconData statusIcon;
    String statusText;

    switch (clue.status) {
      case ClueStatus.hidden:
        statusColor = Colors.grey;
        statusIcon = Icons.visibility_off;
        statusText = 'Oculta';
        break;
      case ClueStatus.discovered:
        statusColor = AppConstants.secondaryColor;
        statusIcon = Icons.search;
        statusText = 'Descubierta';
        break;
      case ClueStatus.revealed:
        statusColor = AppConstants.successColor;
        statusIcon = Icons.visibility;
        statusText = 'Revelada';
        break;
      case ClueStatus.active:
        statusColor = Colors.green;
        statusIcon = Icons.play_arrow;
        statusText = 'Activa';
        break;
      case ClueStatus.inactive:
        statusColor = Colors.orange;
        statusIcon = Icons.pause;
        statusText = 'Inactiva';
        break;
      case ClueStatus.draft:
        statusColor = Colors.blue;
        statusIcon = Icons.edit;
        statusText = 'Borrador';
        break;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppConstants.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${clue.order}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppConstants.primaryColor,
            ),
          ),
        ),
        title: Text(
          clue.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(clue.description),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 12, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 10,
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pista:',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(clue.hint ?? 'Sin pista disponible'),
                          const SizedBox(height: 8),
                          Text(
                            'UbicaciÃ³n:',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            clue.location != null
                                ? '${clue.location!.latitude.toStringAsFixed(4)}, ${clue.location!.longitude.toStringAsFixed(4)}'
                                : 'Sin ubicaciÃ³n definida',
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'CÃ³digo QR:',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          clue.id != null && clue.id!.isNotEmpty
                              ? Text(
                            'ID: ${clue.id}',
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              color: Colors.purple,
                            ),
                          )
                              : const Text(
                            'Sin cÃ³digo QR disponible',
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      children: [
                        clue.id != null && clue.id!.isNotEmpty
                            ? Column(
                          children: [
                            QrImageView(
                              data: clue.id!,
                              version: QrVersions.auto,
                              size: 80.0,
                              backgroundColor: Colors.white,
                              padding: const EdgeInsets.all(4),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'ID: ${clue.id}',
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12,
                                color: Colors.purple,
                              ),
                            ),
                          ],
                        )
                            : Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.qr_code_2,
                            color: Colors.grey,
                            size: 40,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: clue.id != null && clue.id!.isNotEmpty
                              ? () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => QRPrintPage(
                                clue: clue,
                                game: currentGame,
                              ),
                            ),
                          )
                              : null,
                          icon: const Icon(Icons.print, size: 16),
                          label: const Text('Imprimir QR'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppConstants.accentColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                        // === NUEVO BOTÃ“N EDITAR ===
                        if (currentGame.status == GameStatus.waiting) ...[
                          const SizedBox(height: 8),
                          ElevatedButton.icon(
                            onPressed: () => _editClue(clue),
                            icon: const Icon(Icons.edit, size: 16),
                            label: const Text('Editar'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppConstants.primaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton.icon(
                            onPressed: () => _deleteClue(clue),
                            icon: const Icon(Icons.delete, size: 16),
                            label: const Text('Eliminar'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                if (clue.discoveredBy != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppConstants.successColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.person,
                          size: 16,
                          color: AppConstants.successColor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Descubierta por: ${clue.discoveredBy}',
                          style: TextStyle(
                            color: AppConstants.successColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayersTab(Game game) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppConstants.accentColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Jugadores Registrados',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${game.playerIds.length}/${game.maxPlayers} jugadores',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.people,
                  size: 32,
                  color: AppConstants.accentColor,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: game.playerIds.length,
              itemBuilder: (context, index) {
                final playerId = game.playerIds[index];
                final isAdmin = playerId == game.adminId;

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isAdmin
                          ? AppConstants.primaryColor
                          : AppConstants.accentColor,
                      child: Icon(
                        isAdmin ? Icons.admin_panel_settings : Icons.person,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      playerId,
                      style: TextStyle(
                        fontWeight: isAdmin ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    subtitle: Text(isAdmin ? 'Administrador' : 'Jugador'),
                    trailing: isAdmin
                        ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppConstants.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'ADMIN',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.primaryColor,
                        ),
                      ),
                    )
                        : null,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showClueDetails(Clue clue, Game currentGame) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Pista ${clue.order}: ${clue.title}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('DescripciÃ³n: ${clue.description}'),
            const SizedBox(height: 8),
            Text('Pista: ${clue.hint}'),
            const SizedBox(height: 8),
            Text('UbicaciÃ³n: ${clue.location?.latitude.toStringAsFixed(4)}, ${clue.location?.longitude.toStringAsFixed(4)}'),
            const SizedBox(height: 8),
            Text('Radio: ${clue.radius}m'),
            const SizedBox(height: 8),
            Text('Estado: ${_getClueStatusText(clue.status)}'),
            if (clue.discoveredBy != null) ...[
              const SizedBox(height: 8),
              Text('Descubierta por: ${clue.discoveredBy}'),
              Text('Fecha: ${clue.discoveredAt?.toString().substring(0, 16) ?? 'N/A'}'),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
          if (clue.status == ClueStatus.hidden)
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => QRPrintPage(
                      clue: clue,
                      game: currentGame,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.primaryColor,
              ),
              icon: const Icon(Icons.print),
              label: const Text('Imprimir QR'),
            ),
          if (currentGame.status == GameStatus.waiting)
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _editClue(clue);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.primaryColor,
              ),
              icon: const Icon(Icons.edit),
              label: const Text('Editar'),
            ),
          if (currentGame.status == GameStatus.waiting)
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _deleteClue(clue);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              icon: const Icon(Icons.delete),
              label: const Text('Eliminar'),
            ),
        ],
        /*  actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
          if (clue.status == ClueStatus.hidden)
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => QRPrintPage(
                      clue: clue,
                      game: currentGame,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.primaryColor,
              ),
              icon: const Icon(Icons.print),
              label: const Text('Imprimir QR'),
            ),
          if (currentGame.status == GameStatus.waiting)
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _deleteClue(clue);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              icon: const Icon(Icons.delete),
              label: const Text('Eliminar'),
            ),
        ],*/
      ),
    );
  }

  String _getClueStatusText(ClueStatus status) {
    switch (status) {
      case ClueStatus.hidden:
        return 'Oculta';
      case ClueStatus.discovered:
        return 'Descubierta';
      case ClueStatus.revealed:
        return 'Revelada';
      case ClueStatus.active:
        return 'Activa';
      case ClueStatus.inactive:
        return 'Inactiva';
      case ClueStatus.draft:
        return 'Borrador';
    }
  }


  // Agregar este mÃ©todo a game_management_page.dart
// (despuÃ©s del mÃ©todo _deleteClue existente)

  Future<void> _editClue(Clue clue) async {
    print('ðŸš€ _editClue llamado para: ${clue.title}');

    if (widget.game.id == null || clue.id == null) {
      print('âŒ Error: IDs no disponibles - gameId: ${widget.game.id}, clueId: ${clue.id}');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: IDs no disponibles'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    print('ðŸ“ Abriendo EditClueDialog... ${clue}');
    print('  - Game ID: ${widget.game.id}');
    print('  - Clue ID: ${clue.id}');
    print('  - Clue title: ${clue.title}');
    print('  - Clue location: ${clue.location}');
    print('  - Clue latitude: ${clue.latitude}');
    print('  - Clue longitude: ${clue.longitude}');

    try {
      showDialog(
        context: context,
        barrierDismissible: false, // Prevenir cierre accidental por cambios sin guardar
        builder: (context) {
          print('ðŸ—ï¸ Construyendo EditClueDialog...');
          return EditClueDialog(
            clue: clue,
            gameId: widget.game.id!,
            onClueUpdated: (updatedClue) async {
              print('âœ… Pista actualizada callback: ${updatedClue.title}');
              // Recargar la lista de pistas cuando se actualice una
              await _reloadGameClues();

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        const Icon(Icons.check_circle, color: Colors.white),
                        const SizedBox(width: 8),
                        Text('Pista "${updatedClue.title}" actualizada exitosamente'),
                      ],
                    ),
                    backgroundColor: AppConstants.successColor,
                    duration: const Duration(seconds: 3),
                  ),
                );
              }
            },
          );
        },
      );
    } catch (e) {
      print('ðŸ’¥ Error creando dialog: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error abriendo editor: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }


  void _handleGameAction(BuildContext context, Game game, String action) {
    switch (action) {
      case 'start':
        if (_gameClues.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Debes agregar al menos una pista antes de iniciar el juego'),
              backgroundColor: Colors.orange,
            ),
          );
          return;
        }

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Iniciar Juego'),
            content: Text('Â¿EstÃ¡s seguro de que quieres iniciar "${game.name}"?\n\nUna vez iniciado, los jugadores podrÃ¡n ver la primera pista.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () {
                  final gamesProvider = provider.Provider.of<GamesProvider>(context, listen: false);
                  final gameId = game.id;

                  if (gameId != null) {
                    gamesProvider.startGame(gameId, 'ADMIN_ID_AQUI');
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Â¡Juego "${game.name ?? 'Sin nombre'}" iniciado!'),
                        backgroundColor: AppConstants.successColor,
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Error: ID del juego no disponible'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.successColor,
                ),
                child: const Text('Iniciar'),
              ),
            ],
          ),
        );
        break;
      case 'edit':
        _showEditGameDialog(context, game);
        break;
    }
  }

  void _showEditGameDialog(BuildContext context, Game game) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Juego'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Opciones de ediciÃ³n:'),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Editar informaciÃ³n bÃ¡sica'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('FunciÃ³n de editar informaciÃ³n prÃ³ximamente'),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Gestionar jugadores'),
              onTap: () {
                Navigator.pop(context);
                _showPlayersManagement(context, game);
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('ConfiguraciÃ³n avanzada'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('ConfiguraciÃ³n avanzada prÃ³ximamente'),
                  ),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _showPlayersManagement(BuildContext context, Game game) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Gestionar Jugadores'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Jugadores actuales: ${game.playerIds.length}/${game.maxPlayers}'),
            const SizedBox(height: 16),
            ...game.playerIds.map((playerId) {
              final isAdmin = playerId == game.adminId;
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: isAdmin
                      ? AppConstants.primaryColor
                      : AppConstants.accentColor,
                  child: Icon(
                    isAdmin ? Icons.admin_panel_settings : Icons.person,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                title: Text(playerId),
                subtitle: Text(isAdmin ? 'Administrador' : 'Jugador'),
                trailing: !isAdmin
                    ? IconButton(
                  icon: const Icon(Icons.remove_circle, color: Colors.red),
                  onPressed: () => _removePlayer(context, game, playerId),
                )
                    : null,
              );
            }).toList(),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _removePlayer(BuildContext context, Game game, String playerId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover Jugador'),
        content: Text('Â¿EstÃ¡s seguro de que quieres remover a $playerId del juego?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Jugador $playerId removido del juego'),
                  backgroundColor: AppConstants.successColor,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
  }
}