// lib/features/sponsor/presentation/pages/sponsorship_history_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/models/sponsor_history_models.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../../auth/presentation/providers/user_provider.dart';
import '../providers/sponsor_provider.dart';

class SponsorshipHistoryPage extends StatefulWidget {
  const SponsorshipHistoryPage({super.key});

  @override
  State<SponsorshipHistoryPage> createState() => _SponsorshipHistoryPageState();
}

class _SponsorshipHistoryPageState extends State<SponsorshipHistoryPage> {
  bool _isInitialized = false;


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
    });
  }

  @override
  void dispose() {

    super.dispose();
  }

  Future<void> _initializeData() async {
    if (!mounted) return;

    try {
      final userProvider = context.read<UserProvider>();
      final sponsorProvider = context.read<SponsorProvider>();

      // Verificar que el usuario esté autenticado y sea sponsor
      if (userProvider.currentUser == null || userProvider.token == null) {
        if (mounted) {
          CustomSnackBar.showError(context, 'Usuario no autenticado');
          Navigator.of(context).pop();
        }
        return;
      }

      // Cargar historial de patrocinios
      await sponsorProvider.loadSponsorHistory(
        userProvider.currentUser!.id,
        userProvider.token!,
      );

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Error inicializando historial de patrocinios: $e');
      if (mounted) {
        CustomSnackBar.showError(context, 'Error al cargar historial: $e');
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
        appBar: AppBar(
          title: const Text('Mis Patrocinios'),
          backgroundColor: AppConstants.primaryColor,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Cargando historial de patrocinios...'),
            ],
          ),
        ),
      );
    }

    return Consumer<SponsorProvider>(
      builder: (context, sponsorProvider, child) {
        if (sponsorProvider.isLoadingHistory) {
          return Scaffold(
            appBar: _buildAppBar(sponsorProvider),
            body: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Cargando historial...'),
                ],
              ),
            ),
          );
        }

        if (sponsorProvider.historyErrorMessage != null) {
          return Scaffold(
            appBar: _buildAppBar(sponsorProvider),
            body: _buildErrorState(sponsorProvider),
          );
        }

        if (!sponsorProvider.hasHistory) {
          return Scaffold(
            appBar: _buildAppBar(sponsorProvider),
            body: _buildEmptyState(),
          );
        }

        return Scaffold(
          appBar: _buildAppBar(sponsorProvider),
          body: Column(
            children: [
              // Header con estadísticas
              _buildStatsHeader(sponsorProvider),

              // Barra de búsqueda y filtros


              // Lista de participaciones
              Expanded(
                child: _buildParticipationsList(sponsorProvider),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _refreshData(),
            backgroundColor: AppConstants.primaryColor,
            child: const Icon(Icons.refresh, color: Colors.white),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(SponsorProvider sponsorProvider) {
    final totalGames = sponsorProvider.totalHistoryGames;

    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Mis Patrocinios'),
          if (totalGames > 0)
            Text(
              '$totalGames ${totalGames == 1 ? 'juego patrocinado' : 'juegos patrocinados'}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.normal,
                color: Colors.white70,
              ),
            ),
        ],
      ),
      backgroundColor: AppConstants.primaryColor,
      foregroundColor: Colors.white,
      elevation: 0,
      actions: [

        IconButton(
          icon: const Icon(Icons.download),
          onPressed: () => _showExportDialog(sponsorProvider),
          tooltip: 'Exportar',
        ),
      ],
    );
  }

  Widget _buildStatsHeader(SponsorProvider sponsorProvider) {
    final stats = sponsorProvider.getHistoryStatistics();
    final metrics = sponsorProvider.calculatePerformanceMetrics();
    final acquisitionStats = sponsorProvider.getAcquisitionStatistics(); // NUEVO

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppConstants.primaryColor, AppConstants.accentColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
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
        children: [
          // Fila principal de estadísticas
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Total Invertido',
                  sponsorProvider.formattedTotalSponsorshipAmount,
                  Icons.monetization_on,
                  Colors.white,
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.white.withOpacity(0.3),
              ),
              Expanded(
                child: _buildStatItem(
                  'Desbloqueos',
                  '${stats['totalUnlocks']}',
                  Icons.lock_open,
                  Colors.white,
                ),
              ),
              Container(
                width: 1,
                height: 40,
                color: Colors.white.withOpacity(0.3),
              ),
              Expanded(
                child: _buildStatItem(
                  'ROI',
                  '${metrics['roi'].toStringAsFixed(1)}%',
                  Icons.trending_up,
                  Colors.white,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // NUEVA: Fila de métodos de adquisición
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Directos',
                  '${acquisitionStats['directAssignments']['count']}',
                  Icons.assignment,
                  Colors.white70,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  'Subastas',
                  '${acquisitionStats['auctionWins']['count']}',
                  Icons.gavel,
                  Colors.white70,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  'Híbridos',
                  '${acquisitionStats['hybrid']['count']}',
                  Icons.merge_type,
                  Colors.white70,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 11,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
/*
  Widget _buildSearchAndFilters(SponsorProvider sponsorProvider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          // Barra de búsqueda (sin cambios)
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Buscar por nombre de juego...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _searchQuery = '';
                  });
                },
              )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey[100],
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),

          const SizedBox(height: 8),

          // ACTUALIZADO: Chips de filtros con nuevas opciones
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip(
                  'Todos',
                  sponsorProvider.currentHistoryFilter == SponsorshipHistoryFilter.all,
                      () => sponsorProvider.setHistoryFilter(SponsorshipHistoryFilter.all),
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  'Activos',
                  sponsorProvider.currentHistoryFilter == SponsorshipHistoryFilter.active,
                      () => sponsorProvider.setHistoryFilter(SponsorshipHistoryFilter.active),
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  'Colaborativas',
                  sponsorProvider.currentHistoryFilter == SponsorshipHistoryFilter.collaborative,
                      () => sponsorProvider.setHistoryFilter(SponsorshipHistoryFilter.collaborative),
                ),
                const SizedBox(width: 8),
                // NUEVO: Filtros por método de adquisición
                _buildFilterChip(
                  'Solo Directos',
                  sponsorProvider.currentHistoryFilter == SponsorshipHistoryFilter.directOnly,
                      () => sponsorProvider.setHistoryFilter(SponsorshipHistoryFilter.directOnly),
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  'Solo Subastas',
                  sponsorProvider.currentHistoryFilter == SponsorshipHistoryFilter.auctionOnly,
                      () => sponsorProvider.setHistoryFilter(SponsorshipHistoryFilter.auctionOnly),
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  'Híbridos',
                  sponsorProvider.currentHistoryFilter == SponsorshipHistoryFilter.hybrid,
                      () => sponsorProvider.setHistoryFilter(SponsorshipHistoryFilter.hybrid),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => _showSortDialog(sponsorProvider),
                  icon: const Icon(Icons.sort),
                  tooltip: 'Ordenar',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }*/

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: AppConstants.primaryColor.withOpacity(0.2),
      checkmarkColor: AppConstants.primaryColor,
      labelStyle: TextStyle(
        color: isSelected ? AppConstants.primaryColor : Colors.grey[700],
        fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
      ),
    );
  }

  Widget _buildParticipationsList(SponsorProvider sponsorProvider) {
    List<GameParticipation> participations;

    participations = sponsorProvider.gameParticipations;

    if (participations.isEmpty) {
      return _buildNoResultsState();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: participations.length,
      itemBuilder: (context, index) {
        final participation = participations[index];
        return _buildParticipationCard(participation);
      },
    );
  }

  Widget _buildParticipationCard(GameParticipation participation) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _showParticipationDetails(participation),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header del juego
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          participation.gameName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          participation.formattedDate,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildStatusChip(participation),
                      const SizedBox(height: 4),
                      Text(
                        participation.formattedAmount,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // NUEVO: Información de método de adquisición
              if (participation.sponsorshipDescription != null || participation.hasDirectAssignment || participation.hasAuctionWin)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _getAcquisitionIcon(participation),
                            size: 16,
                            color: Colors.blue[700],
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Método: ${participation.acquisitionMethodsDisplay}',
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: Colors.blue[700],
                            ),
                          ),
                        ],
                      ),
                      if (participation.sponsorshipDescription != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          participation.sponsorshipDescription!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue[600],
                          ),
                        ),
                      ] else if (participation.isHybridAcquisition) ...[
                        const SizedBox(height: 4),
                        Text(
                          participation.detailedAmountInfo,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue[600],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

              // Información de la pista
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          participation.isCollaborative ? Icons.group_work : Icons.lightbulb,
                          size: 16,
                          color: participation.isCollaborative ? Colors.orange : Colors.blue,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            participation.clueTitle,
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        _buildInfoChip(
                          'Orden ${participation.clueOrder + 1}',
                          Icons.format_list_numbered,
                          Colors.grey,
                        ),
                        _buildInfoChip(
                          participation.clueTypeDisplay,
                          Icons.category,
                          Colors.blue,
                        ),
                        _buildInfoChip(
                          participation.sponsorshipTypeDisplay,
                          Icons.star,
                          _getSponsorshipColor(participation.sponsorshipType),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Estadísticas de rendimiento
              Row(
                children: [
                  Expanded(
                    child: _buildMetricItem(
                      'Desbloqueos',
                      '${participation.totalUnlocks}',
                      Icons.lock_open,
                    ),
                  ),
                  Expanded(
                    child: _buildMetricItem(
                      'ROI',
                      participation.formattedRoi,
                      Icons.trending_up,
                    ),
                  ),
                  Expanded(
                    child: _buildMetricItem(
                      'Estado',
                      participation.efficiencyStatus,
                      Icons.analytics,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getAcquisitionIcon(GameParticipation participation) {
    if (participation.isHybridAcquisition) {
      return Icons.merge_type;
    } else if (participation.isDirectOnly) {
      return Icons.assignment;
    } else if (participation.isAuctionOnly) {
      return Icons.gavel;
    } else {
      return Icons.help_outline;
    }
  }



  Widget _buildStatusChip(GameParticipation participation) {
    Color color;
    String text = participation.gameStatusDisplay;

    if (participation.isGameActive) {
      color = Colors.green;
    } else if (participation.isGameWaiting) {
      color = Colors.orange;
    } else if (participation.isGameCompleted) {
      color = Colors.blue;
    } else {
      color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildInfoChip(String text, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Color _getSponsorshipColor(String type) {
    switch (type.toLowerCase()) {
      case 'main':
        return Colors.purple;
      case 'secondary':
        return Colors.orange;
      case 'media':
        return Colors.green;
      case 'prize':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Aún no hay patrocinios',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Cuando participes en juegos, tu historial aparecerá aquí',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            icon: const Icon(Icons.games),
            label: const Text('Explorar Juegos'),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 60,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No se encontraron resultados',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No hay participaciones disponibles',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 16),

        ],
      ),
    );
  }

  Widget _buildErrorState(SponsorProvider sponsorProvider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 80,
            color: Colors.red[300],
          ),
          const SizedBox(height: 16),
          Text(
            'Error al cargar historial',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.red[700],
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              sponsorProvider.historyErrorMessage ?? 'Error desconocido',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _refreshData(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.primaryColor,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  void _showParticipationDetails(GameParticipation participation) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(participation.gameName),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Pista', participation.clueTitle),
              _buildDetailRow('Fecha de creación', participation.formattedDate),
              _buildDetailRow('Estado del juego', participation.gameStatusDisplay),
              _buildDetailRow('Tipo de pista', participation.clueTypeDisplay),
              _buildDetailRow('Tipo de patrocinio', participation.sponsorshipTypeDisplay),

              // NUEVA SECCIÓN: Información de adquisición
              const SizedBox(height: 16),
              Text(
                'Información de Adquisición',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppConstants.primaryColor,
                ),
              ),
              const SizedBox(height: 8),
              _buildDetailRow('Método', participation.acquisitionMethodsDisplay),
              _buildDetailRow('Monto total', participation.formattedAmount),

              if (participation.sponsorshipDescription != null)
                _buildDetailRow('Descripción', participation.sponsorshipDescription!),

              // Detalles de asignación directa
              if (participation.hasDirectAssignment) ...[
                const SizedBox(height: 12),
                Text(
                  'Asignación Directa',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.green[700],
                  ),
                ),
                _buildDetailRow('Monto directo', participation.directAssignment!.formattedAmount),
                _buildDetailRow('Desbloqueos directos', '${participation.directAssignment!.totalUnlocks}'),
                _buildDetailRow('ROI directo', participation.directAssignment!.formattedRoi),
              ],

              // Detalles de subasta ganada
              if (participation.hasAuctionWin) ...[
                const SizedBox(height: 12),
                Text(
                  'Subasta Ganada',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.orange[700],
                  ),
                ),
                _buildDetailRow('Monto subasta', participation.auctionWin!.formattedAmount),
                _buildDetailRow('Fecha de cierre', participation.auctionWin!.formattedClosingDate),
                _buildDetailRow('Estado subasta', participation.auctionWin!.auctionStatusDisplay),
                _buildDetailRow('ID subasta', participation.auctionWin!.auctionId),
              ],

              const SizedBox(height: 16),
              Text(
                'Rendimiento',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppConstants.primaryColor,
                ),
              ),
              const SizedBox(height: 8),
              _buildDetailRow('Desbloqueos totales', '${participation.totalUnlocks}'),
              _buildDetailRow('ROI total', participation.formattedRoi),
              _buildDetailRow('Eficiencia', participation.efficiencyStatus),
            ],
          ),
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  void _showFiltersBottomSheet(SponsorProvider sponsorProvider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Filtros',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Filtros por tipo de historial
                        _buildFilterSection(
                          'Tipo de Patrocinio',
                          [
                            _buildFilterOption('Todos', SponsorshipHistoryFilter.all, sponsorProvider),
                            _buildFilterOption('Activos', SponsorshipHistoryFilter.active, sponsorProvider),
                            _buildFilterOption('Inactivos', SponsorshipHistoryFilter.inactive, sponsorProvider),
                            _buildFilterOption('Colaborativas', SponsorshipHistoryFilter.collaborative, sponsorProvider),
                            _buildFilterOption('Principal', SponsorshipHistoryFilter.main, sponsorProvider),
                            _buildFilterOption('Secundario', SponsorshipHistoryFilter.secondary, sponsorProvider),
                          ],
                        ),

                        _buildFilterSection(
                          'Método de Adquisición',
                          [
                            _buildFilterOption('Solo Asignación Directa', SponsorshipHistoryFilter.directOnly, sponsorProvider),
                            _buildFilterOption('Solo Subasta Ganada', SponsorshipHistoryFilter.auctionOnly, sponsorProvider),
                            _buildFilterOption('Híbrido (Ambos)', SponsorshipHistoryFilter.hybrid, sponsorProvider),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Filtros por estado del juego
                        _buildFilterSection(
                          'Estado del Juego',
                          [
                            _buildGameStatusOption('Todos', GameStatusFilter.all, sponsorProvider),
                            _buildGameStatusOption('Activos', GameStatusFilter.active, sponsorProvider),
                            _buildGameStatusOption('En espera', GameStatusFilter.waiting, sponsorProvider),
                            _buildGameStatusOption('Completados', GameStatusFilter.completed, sponsorProvider),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          sponsorProvider.clearHistoryFilters();
                          Navigator.pop(context);
                        },
                        child: const Text('Limpiar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstants.primaryColor,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Aplicar'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterSection(String title, List<Widget> options) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 12),
        ...options,
      ],
    );
  }

  Widget _buildFilterOption(String title, SponsorshipHistoryFilter filter, SponsorProvider sponsorProvider) {
    return RadioListTile<SponsorshipHistoryFilter>(
      title: Text(title),
      value: filter,
      groupValue: sponsorProvider.currentHistoryFilter,
      onChanged: (value) {
        if (value != null) {
          sponsorProvider.setHistoryFilter(value);
        }
      },
      activeColor: AppConstants.primaryColor,
    );
  }

  Widget _buildGameStatusOption(String title, GameStatusFilter filter, SponsorProvider sponsorProvider) {
    return RadioListTile<GameStatusFilter>(
      title: Text(title),
      value: filter,
      groupValue: sponsorProvider.currentGameStatusFilter,
      onChanged: (value) {
        if (value != null) {
          sponsorProvider.setGameStatusFilter(value);
        }
      },
      activeColor: AppConstants.primaryColor,
    );
  }

  void _showSortDialog(SponsorProvider sponsorProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ordenar por'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildSortOption('Fecha (más reciente)', SponsorshipHistorySort.dateDesc, sponsorProvider),
            _buildSortOption('Fecha (más antigua)', SponsorshipHistorySort.dateAsc, sponsorProvider),
            _buildSortOption('Monto (mayor)', SponsorshipHistorySort.amountDesc, sponsorProvider),
            _buildSortOption('Monto (menor)', SponsorshipHistorySort.amountAsc, sponsorProvider),
            _buildSortOption('Nombre A-Z', SponsorshipHistorySort.gameNameAsc, sponsorProvider),
            _buildSortOption('Nombre Z-A', SponsorshipHistorySort.gameNameDesc, sponsorProvider),
            _buildSortOption('Más desbloqueos', SponsorshipHistorySort.unlocksDesc, sponsorProvider),
            _buildSortOption('Menos desbloqueos', SponsorshipHistorySort.unlocksAsc, sponsorProvider),
            // NUEVAS OPCIONES:
            _buildSortOption('Método A-Z', SponsorshipHistorySort.acquisitionMethodAsc, sponsorProvider),
            _buildSortOption('Método Z-A', SponsorshipHistorySort.acquisitionMethodDesc, sponsorProvider),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  Widget _buildSortOption(String title, SponsorshipHistorySort sort, SponsorProvider sponsorProvider) {
    return RadioListTile<SponsorshipHistorySort>(
      title: Text(title),
      value: sort,
      groupValue: sponsorProvider.currentHistorySort,
      onChanged: (value) {
        if (value != null) {
          sponsorProvider.setHistorySort(value);
          Navigator.pop(context);
        }
      },
      activeColor: AppConstants.primaryColor,
    );
  }

  void _showExportDialog(SponsorProvider sponsorProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exportar Historial'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Selecciona el formato para exportar tu historial de patrocinios:'),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.table_chart),
              title: const Text('CSV'),
              subtitle: const Text('Para análisis en Excel'),
              onTap: () => _exportHistory('csv', sponsorProvider),
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf),
              title: const Text('PDF'),
              subtitle: const Text('Documento imprimible'),
              onTap: () => _exportHistory('pdf', sponsorProvider),
            ),
            ListTile(
              leading: const Icon(Icons.grid_on),
              title: const Text('Excel'),
              subtitle: const Text('Hoja de cálculo completa'),
              onTap: () => _exportHistory('excel', sponsorProvider),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportHistory(String format, SponsorProvider sponsorProvider) async {
    Navigator.pop(context);

    try {
      final userProvider = context.read<UserProvider>();
      if (userProvider.currentUser == null || userProvider.token == null) {
        CustomSnackBar.showError(context, 'Usuario no autenticado');
        return;
      }

      CustomSnackBar.showInfo(context, 'Preparando exportación...');

      final exportData = await sponsorProvider.exportHistory(
        userProvider.currentUser!.id,
        userProvider.token!,
        format: format,
      );

      if (exportData != null) {
        CustomSnackBar.showSuccess(context, 'Historial exportado exitosamente');
        // Aquí podrías abrir la URL de descarga o manejar el archivo según tu implementación
        if (exportData['downloadUrl'] != null) {
          debugPrint('URL de descarga: ${exportData['downloadUrl']}');
          // Implementar descarga según tu plataforma
        }
      } else {
        CustomSnackBar.showError(context, 'Error al exportar el historial');
      }
    } catch (e) {
      CustomSnackBar.showError(context, 'Error al exportar: $e');
    }
  }

  Future<void> _refreshData() async {
    final userProvider = context.read<UserProvider>();
    final sponsorProvider = context.read<SponsorProvider>();

    if (userProvider.currentUser != null && userProvider.token != null) {
      try {
        await sponsorProvider.refreshSponsorHistory(
          userProvider.currentUser!.id,
          userProvider.token!,
        );

        if (mounted) {
          CustomSnackBar.showSuccess(context, 'Historial actualizado correctamente');
        }
      } catch (e) {
        if (mounted) {
          CustomSnackBar.showError(context, 'Error al actualizar: $e');
        }
      }
    }
  }
}