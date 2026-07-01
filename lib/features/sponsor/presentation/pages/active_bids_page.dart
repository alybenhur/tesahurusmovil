// lib/features/sponsor/presentation/pages/active_bids_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/models/sponsor_models.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../../auth/presentation/providers/user_provider.dart';
import '../providers/sponsor_provider.dart';
import '../widgets/active_bid_card.dart';
import '../widgets/update_bid_dialog.dart';

class ActiveBidsPage extends StatefulWidget {
  const ActiveBidsPage({super.key});

  @override
  State<ActiveBidsPage> createState() => _ActiveBidsPageState();
}

class _ActiveBidsPageState extends State<ActiveBidsPage> with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isInitialized = false;
  ActiveBidFilter _currentFilter = ActiveBidFilter.all;

  // Lista de filtros disponibles
  final List<ActiveBidFilter> _filters = [
    ActiveBidFilter.all,
    ActiveBidFilter.requireAttention,
    ActiveBidFilter.winning,
    ActiveBidFilter.losing,
    ActiveBidFilter.closingSoon,
    ActiveBidFilter.closed,
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _filters.length, vsync: this);
    _tabController.addListener(_onTabChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
    });
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();

    // Detener auto refresh al salir
    final sponsorProvider = context.read<SponsorProvider>();
    sponsorProvider.stopAutoRefresh();

    super.dispose();
  }

  void _onTabChanged() {
    setState(() {
      _currentFilter = _filters[_tabController.index];
    });
  }

  Future<void> _initializeData() async {
    if (!mounted) return;

    try {
      final userProvider = context.read<UserProvider>();
      final sponsorProvider = context.read<SponsorProvider>();

      if (userProvider.currentUser == null || userProvider.token == null) {
        if (mounted) {
          CustomSnackBar.showError(context, 'Usuario no autenticado');
          Navigator.of(context).pop();
        }
        return;
      }

      // Cargar pujas activas
      await sponsorProvider.loadActiveBids(
        userProvider.currentUser!.id,
        userProvider.token!,
      );

      // Cargar notificaciones
      await sponsorProvider.loadBidNotifications(
        userProvider.currentUser!.id,
        userProvider.token!,
        unreadOnly: true,
      );

      // Iniciar actualización automática
      sponsorProvider.startAutoRefresh(
        userProvider.currentUser!.id,
        userProvider.token!,
      );

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      print('❌ Error inicializando datos de pujas activas: $e');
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
    return Scaffold(
      appBar: _buildAppBar(),
      body: _isInitialized ? _buildBody() : _buildLoadingState(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Consumer<SponsorProvider>(
        builder: (context, sponsorProvider, child) {
          final stats = sponsorProvider.activeBidsStatistics;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Mis Subastas'),
              if (stats['total']! > 0) ...[
                Text(
                  '${stats['total']} ${stats['total'] == 1 ? 'puja activa' : 'pujas activas'}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            ],
          );
        },
      ),
      backgroundColor: AppConstants.primaryColor,
      foregroundColor: Colors.white,
      elevation: 0,
      actions: [
        // Badge de notificaciones
        Consumer<SponsorProvider>(
          builder: (context, sponsorProvider, child) {
            final unreadCount = sponsorProvider.unreadNotificationsCount;
            return Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () => _showNotifications(),
                  tooltip: 'Notificaciones',
                ),
                if (unreadCount > 0) ...[
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 14,
                        minHeight: 14,
                      ),
                      child: Text(
                        '$unreadCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),

        // Botón de actualizar
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: () => _refreshData(),
          tooltip: 'Actualizar datos',
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(48),
        child: Container(
          height: 48,
          child: Consumer<SponsorProvider>(
            builder: (context, sponsorProvider, child) {
              return TabBar(
                controller: _tabController,
                isScrollable: true,
                indicatorColor: Colors.white,
                indicatorWeight: 3,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                labelStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                tabs: _filters.map((filter) {
                  final count = sponsorProvider.getFilteredActiveBids(filter).length;
                  return Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(filter.icon, size: 16),
                        const SizedBox(width: 4),
                        Text(filter.displayName),
                        if (count > 0) ...[
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$count',
                              style: const TextStyle(fontSize: 10),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Cargando tus pujas activas...'),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return Consumer<SponsorProvider>(
      builder: (context, sponsorProvider, child) {
        if (sponsorProvider.isLoadingActiveBids) {
          return _buildLoadingState();
        }

        if (sponsorProvider.activeBidsErrorMessage != null) {
          return _buildErrorState(sponsorProvider.activeBidsErrorMessage!);
        }

        return Column(
          children: [
            // Header con estadísticas
            _buildStatsHeader(sponsorProvider),

            // Lista de pujas
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: _filters.map((filter) {
                  final filteredBids = sponsorProvider.getFilteredActiveBids(filter);
                  return _buildBidsList(filteredBids, filter);
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatsHeader(SponsorProvider sponsorProvider) {
    final stats = sponsorProvider.activeBidsStatistics;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Primera fila de estadísticas
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Total Invertido',
                  sponsorProvider.formattedTotalInvested,
                  Icons.account_balance_wallet,
                  Colors.blue,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  'Ganando',
                  '${stats['winning']}',
                  Icons.trending_up,
                  Colors.green,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  'Perdiendo',
                  '${stats['losing']}',
                  Icons.trending_down,
                  Colors.red,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Segunda fila
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Por Cerrar',
                  '${stats['closingSoon']}',
                  Icons.access_time,
                  Colors.orange,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  'Requieren Atención',
                  '${stats['requireAttention']}',
                  Icons.warning,
                  Colors.amber,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  'Cerradas',
                  '${stats['closed']}',
                  Icons.lock,
                  Colors.grey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildBidsList(List<ActiveBid> bids, ActiveBidFilter filter) {
    if (bids.isEmpty) {
      return _buildEmptyState(filter);
    }

    return RefreshIndicator(
      onRefresh: () => _refreshData(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: bids.length,
        itemBuilder: (context, index) {
          final bid = bids[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: ActiveBidCard(
              bid: bid,
              onUpdateBid: () => _showUpdateBidDialog(bid),
              onViewDetails: () => _showBidDetails(bid),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(ActiveBidFilter filter) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: filter.color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                filter.icon,
                size: 64,
                color: filter.color,
              ),
            ),
            const SizedBox(height: 24),

            Text(
              _getEmptyStateTitle(filter),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: filter.color,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),

            Text(
              _getEmptyStateMessage(filter),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            _buildEmptyStateActions(filter),
          ],
        ),
      ),
    );
  }

  String _getEmptyStateTitle(ActiveBidFilter filter) {
    switch (filter) {
      case ActiveBidFilter.all:
        return 'No tienes pujas activas';
      case ActiveBidFilter.winning:
        return 'No estás ganando ninguna puja';
      case ActiveBidFilter.losing:
        return 'No tienes pujas perdiendo';
      case ActiveBidFilter.closingSoon:
        return 'No hay pujas por cerrar pronto';
      case ActiveBidFilter.closed:
        return 'No hay pujas cerradas';
      case ActiveBidFilter.requireAttention:
        return 'Todas tus pujas están bien';
    }
  }

  String _getEmptyStateMessage(ActiveBidFilter filter) {
    switch (filter) {
      case ActiveBidFilter.all:
        return 'Cuando realices pujas en juegos, aparecerán aquí para que puedas gestionarlas y actualizarlas.';
      case ActiveBidFilter.winning:
        return 'Cuando tengas la puja más alta en alguna pista, aparecerá en esta sección.';
      case ActiveBidFilter.losing:
        return 'Perfecto! No tienes pujas que hayan sido superadas por otros sponsors.';
      case ActiveBidFilter.closingSoon:
        return 'No tienes pujas en subastas que cierren en las próximas 24 horas.';
      case ActiveBidFilter.closed:
        return 'Aquí aparecerán las pujas en subastas que ya hayan cerrado.';
      case ActiveBidFilter.requireAttention:
        return '¡Excelente! Todas tus pujas están en buen estado y no requieren atención inmediata.';
    }
  }

  Widget _buildEmptyStateActions(ActiveBidFilter filter) {
    switch (filter) {
      case ActiveBidFilter.all:
        return Column(
          children: [
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.primaryColor,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.search),
              label: const Text('Buscar Juegos Disponibles'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _refreshData(),
              icon: const Icon(Icons.refresh),
              label: const Text('Actualizar'),
            ),
          ],
        );

      case ActiveBidFilter.winning:
      case ActiveBidFilter.losing:
      case ActiveBidFilter.closingSoon:
      case ActiveBidFilter.requireAttention:
        return OutlinedButton.icon(
          onPressed: () => _tabController.animateTo(0), // Ir a "Todas"
          icon: const Icon(Icons.visibility),
          label: const Text('Ver Todas las Pujas'),
        );

      case ActiveBidFilter.closed:
        return OutlinedButton.icon(
          onPressed: () => _refreshData(),
          icon: const Icon(Icons.refresh),
          label: const Text('Actualizar'),
        );
    }
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[400],
            ),
            const SizedBox(height: 24),

            Text(
              'Error al cargar pujas',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.red[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),

            Text(
              error,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: () => _refreshData(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[600],
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  void _showUpdateBidDialog(ActiveBid bid) {
    showDialog(
      context: context,
      builder: (context) => UpdateBidDialog(
        bid: bid,
        onConfirm: (newAmount) => _updateBid(bid, newAmount),
      ),
    );
  }

  void _showBidDetails(ActiveBid bid) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildBidDetailsModal(bid),
    );
  }

  Widget _buildBidDetailsModal(ActiveBid bid) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppConstants.primaryColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bid.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        bid.clueInfo.title,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Estado de la puja
                  _buildDetailSection(
                    'Estado de la Puja',
                    Icons.info,
                    Column(
                      children: [
                        _buildDetailItem('Mi Puja', bid.sponsorBid.formattedAmount),
                        _buildDetailItem('Realizada', bid.sponsorBid.timeAgo),
                        _buildDetailItem('Estado', bid.bidStatusDescription),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Información de la subasta
                  _buildDetailSection(
                    'Estado de la Subasta',
                    Icons.gavel,
                    Column(
                      children: [
                        _buildDetailItem('Puja Más Alta', bid.auctionStatus.formattedCurrentHighestBid),
                        _buildDetailItem('Líder Actual', bid.auctionStatus.currentWinnerName),
                        _buildDetailItem('Próxima Puja Mínima', bid.auctionStatus.formattedNextMinimumBid),
                        _buildDetailItem('Cierre', bid.auctionStatus.formattedClosingDate),
                        _buildDetailItem('Tiempo Restante', bid.auctionStatus.formattedTimeRemaining),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Información del juego
                  _buildDetailSection(
                    'Información del Juego',
                    Icons.games,
                    Column(
                      children: [
                        _buildDetailItem('Juego', bid.name),
                        _buildDetailItem('Descripción', bid.description),
                        _buildDetailItem('Pista', bid.clueInfo.title),
                        _buildDetailItem('Descripción de Pista', bid.clueInfo.description),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Botones de acción
                  if (bid.canUpdateBid) ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _showUpdateBidDialog(bid);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange[600],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: const Icon(Icons.trending_up),
                        label: Text('Aumentar Puja - ${bid.formattedSuggestedBid}'),
                      ),
                    ),
                  ] else ...[
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: null,
                        icon: Icon(
                          bid.isWinning ? Icons.emoji_events : Icons.lock,
                        ),
                        label: Text(
                          bid.isWinning ? 'Estás Ganando' : 'Subasta Cerrada',
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailSection(String title, IconData icon, Widget content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppConstants.primaryColor),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          content,
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showNotifications() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildNotificationsModal(),
    );
  }

  Widget _buildNotificationsModal() {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Consumer<SponsorProvider>(
        builder: (context, sponsorProvider, child) {
          final notifications = sponsorProvider.bidNotifications;

          return Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Container(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    const Icon(Icons.notifications, color: AppConstants.primaryColor),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Notificaciones',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.primaryColor,
                        ),
                      ),
                    ),
                    if (sponsorProvider.unreadNotificationsCount > 0) ...[
                      TextButton(
                        onPressed: () => _markAllAsRead(),
                        child: const Text('Marcar todas como leídas'),
                      ),
                    ],
                  ],
                ),
              ),

              // Notifications list
              Expanded(
                child: notifications.isEmpty
                    ? const Center(
                  child: Text('No tienes notificaciones'),
                )
                    : ListView.builder(
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final notification = notifications[index];
                    return _buildNotificationItem(notification);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildNotificationItem(Map<String, dynamic> notification) {
    final isRead = notification['read'] ?? false;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isRead ? Colors.white : Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isRead ? Colors.grey[200]! : Colors.blue[200]!,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.notifications,
            color: isRead ? Colors.grey[400] : Colors.blue[600],
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification['title'] ?? 'Notificación',
                  style: TextStyle(
                    fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                if (notification['message'] != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    notification['message'],
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  notification['time'] ?? 'Hace un momento',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
          if (!isRead) ...[
            const SizedBox(width: 8),
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _updateBid(ActiveBid bid, int newAmount) async {
    final userProvider = context.read<UserProvider>();
    final sponsorProvider = context.read<SponsorProvider>();

    if (userProvider.currentUser == null || userProvider.token == null) {
      CustomSnackBar.showError(context, 'Usuario no autenticado');
      return;
    }

    try {
      final success = await sponsorProvider.updateActiveBid(
        gameId: bid.id,
        clueId: bid.clueInfo.id,
        sponsorId: userProvider.currentUser!.id,
        newAmount: newAmount,
        token: userProvider.token!,
        userId: userProvider.currentUser!.id,
      );

      if (success && mounted) {
        CustomSnackBar.showSuccess(context, '¡Puja actualizada exitosamente!');
      } else if (mounted) {
        final errorMessage = sponsorProvider.updateBidErrorMessage ?? 'Error al actualizar la puja';
        CustomSnackBar.showError(context, errorMessage);
      }
    } catch (e) {
      if (mounted) {
        CustomSnackBar.showError(context, 'Error inesperado: $e');
      }
    }
  }

  Future<void> _refreshData() async {
    final userProvider = context.read<UserProvider>();
    final sponsorProvider = context.read<SponsorProvider>();

    if (userProvider.currentUser != null && userProvider.token != null) {
      await Future.wait([
        sponsorProvider.refreshActiveBids(
          userProvider.currentUser!.id,
          userProvider.token!,
        ),
        sponsorProvider.loadBidNotifications(
          userProvider.currentUser!.id,
          userProvider.token!,
        ),
      ]);

      if (mounted) {
        CustomSnackBar.showSuccess(context, 'Datos actualizados correctamente');
      }
    }
  }

  Future<void> _markAllAsRead() async {
    final userProvider = context.read<UserProvider>();
    final sponsorProvider = context.read<SponsorProvider>();

    if (userProvider.currentUser == null || userProvider.token == null) return;

    final unreadIds = sponsorProvider.bidNotifications
        .where((n) => n['read'] == false)
        .map((n) => n['id']?.toString() ?? '')
        .where((id) => id.isNotEmpty)
        .toList();

    if (unreadIds.isNotEmpty) {
      await sponsorProvider.markNotificationsAsRead(
        unreadIds,
        userProvider.currentUser!.id,
        userProvider.token!,
      );
    }
  }
}