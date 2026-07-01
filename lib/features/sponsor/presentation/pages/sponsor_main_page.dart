// lib/features/sponsor/presentation/pages/sponsor_main_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/models/user_models.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../../auth/presentation/providers/user_provider.dart';
import '../providers/sponsor_provider.dart';
import 'available_games_page.dart';
import 'active_bids_page.dart';

class SponsorMainPage extends StatefulWidget {
  const SponsorMainPage({super.key});

  @override
  State<SponsorMainPage> createState() => _SponsorMainPageState();
}

class _SponsorMainPageState extends State<SponsorMainPage> {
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
      final sponsorProvider = context.read<SponsorProvider>();

      // Verificar que el usuario estÃ© autenticado y sea sponsor
      if (userProvider.currentUser == null || userProvider.currentUser!.role != UserRole.sponsor) {
        if (mounted) {
          CustomSnackBar.showError(context, 'Acceso no autorizado');
          Navigator.of(context).pop();
        }
        return;
      }

      // Cargar datos en paralelo
      await Future.wait([
        // Cargar juegos disponibles
        sponsorProvider.loadAvailableGames(userProvider.currentUser!.id),

        // ðŸ†• NUEVO: Cargar pujas activas
        sponsorProvider.loadActiveBids(
          userProvider.currentUser!.id,
          userProvider.token ?? '',
        ),
      ]);

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      print('âŒ Error inicializando datos de sponsor: $e');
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
        appBar: AppBar(
          title: const Text('Sponsor Dashboard'),
          backgroundColor: AppConstants.primaryColor,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Cargando datos del sponsor...'),
            ],
          ),
        ),
      );
    }

    return Consumer2<UserProvider, SponsorProvider>(
      builder: (context, userProvider, sponsorProvider, child) {
        final currentUser = userProvider.currentUser;
        final sponsorInfo = sponsorProvider.sponsorInfo;
        final statistics = sponsorProvider.getGameStatistics();

        if (currentUser == null) {
          return const Scaffold(
            body: Center(child: Text('Cargando usuario...')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Consumer<SponsorProvider>(
              builder: (context, sponsorProvider, child) {
                final sponsorInfo = sponsorProvider.sponsorInfo;
                final urgentBids = sponsorProvider.bidsRequiringAttention.length;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Panel de ${sponsorInfo?.name ?? 'Sponsor'}'),
                    if (urgentBids > 0) ...[
                      Text(
                        '$urgentBids ${urgentBids == 1 ? 'puja requiere' : 'pujas requieren'} atenciÃ³n',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.normal,
                          color: Colors.white70,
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
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => _refreshData(),
                tooltip: 'Actualizar datos',
              ),
              // ðŸ†• NUEVO: Badge de pujas que requieren atenciÃ³n
              Consumer<SponsorProvider>(
                builder: (context, sponsorProvider, child) {
                  final urgentCount = sponsorProvider.bidsRequiringAttention.length;
                  return Stack(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.gavel),
                        onPressed: () => _navigateToActiveBids(),
                        tooltip: 'Mis Subastas',
                      ),
                      if (urgentCount > 0) ...[
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.all(Radius.circular(6)),
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 14,
                              minHeight: 14,
                            ),
                            child: Text(
                              urgentCount > 9 ? '9+' : '$urgentCount',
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
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () => _showComingSoon('Notificaciones'),
                tooltip: 'Notificaciones',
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
              child: sponsorProvider.isLoading
                  ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 16),
                    Text(
                      'Cargando informaciÃ³n...',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              )
                  : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header de bienvenida
                    _buildWelcomeHeader(sponsorInfo?.name ?? 'Sponsor'),
                    const SizedBox(height: 24),

                    // ðŸ†• ACTUALIZADO: EstadÃ­sticas mejoradas
                    _buildStatsSection(statistics),
                    const SizedBox(height: 24),

                    // Error message si existe
                    if (sponsorProvider.errorMessage != null) ...[
                      _buildErrorCard(sponsorProvider.errorMessage!),
                      const SizedBox(height: 24),
                    ],

                    // ðŸ†• NUEVO: Quick actions si hay errores de puja
                    if (sponsorProvider.bidErrorMessage != null) ...[
                      _buildBidErrorCard(sponsorProvider.bidErrorMessage!),
                      const SizedBox(height: 24),
                    ],

                    // Secciones principales
                    _buildMainActionsSection(),
                    const SizedBox(height: 24),

                    // ðŸ†• ACTUALIZADO: Resumen de oportunidades
                    if (sponsorProvider.hasGames) ...[
                      _buildOpportunitiesOverview(sponsorProvider, statistics),
                      const SizedBox(height: 24),
                    ],

                    // ðŸ†• NUEVO: SecciÃ³n de tendencias
                    _buildTrendsSection(statistics),
                    const SizedBox(height: 24),

                    // InformaciÃ³n adicional
                    _buildInfoSection(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWelcomeHeader(String sponsorName) {
    return Container(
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
                Icons.business,
                color: Colors.blue[600],
                size: 28,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Â¡Bienvenido, $sponsorName!',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppConstants.primaryColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Descubre oportunidades de patrocinio y participa en subastas de pistas colaborativas.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  // ðŸ†• ACTUALIZADO: EstadÃ­sticas mejoradas
  Widget _buildStatsSection(Map<String, dynamic> statistics) {
    return Column(
      children: [
        // Primera fila
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                'Juegos Disponibles',
                statistics['totalGames'].toString(),
                Icons.games,
                AppConstants.primaryColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                'Con Subastas',
                statistics['gamesWithAuction'].toString(),
                Icons.gavel,
                AppConstants.accentColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Segunda fila
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                'Pistas Totales',
                statistics['totalClues'].toString(),
                Icons.lightbulb,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                'Pujas Activas',
                statistics['totalActiveBids'].toString(),
                Icons.monetization_on,
                Colors.green,
              ),
            ),
          ],
        ),
      ],
    );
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
          Icon(icon, color: color, size: 28),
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

  // ðŸ†• NUEVO: Card para errores de puja
  Widget _buildBidErrorCard(String error) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.warning, color: Colors.orange[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Error en Puja',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange[600],
                  ),
                ),
                Text(
                  error,
                  style: TextStyle(color: Colors.orange[600]),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              context.read<SponsorProvider>().clearData();
              _refreshData();
            },
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildMainActionsSection() {
    return Consumer<SponsorProvider>(
      builder: (context, sponsorProvider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Acciones Principales',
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
              childAspectRatio: 1.1,
              children: [
                _buildActionCard(
                  context,
                  'Juegos Disponibles',
                  'Ver y participar',
                  Icons.games,
                  AppConstants.primaryColor,
                      () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AvailableGamesPage(),
                    ),
                  ),
                ),
                // ðŸ†• ACTUALIZADO: NavegaciÃ³n real a Mis Subastas
                _buildActionCardWithBadge(
                  context,
                  'Mis Subastas',
                  'Gestionar pujas activas',
                  Icons.gavel,
                  AppConstants.accentColor,
                      () => _navigateToActiveBids(),
                  badgeCount: sponsorProvider.totalActiveBids,
                  urgentBadge: sponsorProvider.bidsRequiringAttention.isNotEmpty,
                ),
                _buildActionCard(
                  context,
                  'Mis Patrocinios',
                  'Patrocinios confirmados',
                  Icons.handshake,
                  AppConstants.secondaryColor,
                      () => _showComingSoon('Mis Patrocinios'),
                ),
                _buildActionCard(
                  context,
                  'Mi Perfil',
                  'ConfiguraciÃ³n',
                  Icons.business_center,
                  Colors.green,
                      () => _showComingSoon('Mi Perfil'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildActionCardWithBadge(
      BuildContext context,
      String title,
      String subtitle,
      IconData icon,
      Color color,
      VoidCallback onTap,
      {
        int badgeCount = 0,
        bool urgentBadge = false,
      }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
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
        child: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 32),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                    fontSize: 11,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),

            // Badge de notificaciÃ³n
            if (badgeCount > 0) ...[
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: urgentBadge ? Colors.red : color,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 20,
                    minHeight: 20,
                  ),
                  child: Text(
                    badgeCount > 99 ? '99+' : '$badgeCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],

            // Indicador de urgencia
            if (urgentBadge) ...[
              Positioned(
                top: 4,
                left: 4,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.flash_on,
                    color: Colors.white,
                    size: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // ðŸ†• ACTUALIZADO: Overview de oportunidades mejorado
  Widget _buildOpportunitiesOverview(SponsorProvider sponsorProvider, Map<String, dynamic> statistics) {
    return Container(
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
                Icons.insights,
                color: Colors.green[600],
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                'Resumen de Oportunidades',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppConstants.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Grid de oportunidades
          Row(
            children: [
              Expanded(
                child: _buildOpportunityColumn(
                  'Con Pujas',
                  statistics['gamesWithBids'].toString(),
                  'juegos con competencia',
                  Colors.orange,
                ),
              ),
              Expanded(
                child: _buildOpportunityColumn(
                  'Sin Pujas',
                  statistics['gamesWithoutBids'].toString(),
                  'primeras oportunidades',
                  Colors.green,
                ),
              ),
              Expanded(
                child: _buildOpportunityColumn(
                  'Pistas',
                  statistics['totalClues'].toString(),
                  'pistas disponibles',
                  Colors.blue,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AvailableGamesPage(),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: const Icon(Icons.visibility),
              label: const Text('Explorar Oportunidades'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOpportunityColumn(String label, String value, String subtitle, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
            fontSize: 10,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // ðŸ†• NUEVO: SecciÃ³n de tendencias
  Widget _buildTrendsSection(Map<String, dynamic> statistics) {
    final hasHighActivity = statistics['totalActiveBids'] > 5;
    final hasLowCompetition = statistics['gamesWithoutBids'] > statistics['gamesWithBids'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.purple[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.purple[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.trending_up, color: Colors.purple[600]),
              const SizedBox(width: 8),
              Text(
                'Insights y Tendencias',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.purple[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (hasLowCompetition) ...[
            _buildInsightItem(
              Icons.star,
              'Baja Competencia',
              'Hay ${statistics['gamesWithoutBids']} juegos sin pujas - Â¡excelente oportunidad!',
              Colors.green,
            ),
            const SizedBox(height: 8),
          ],

          if (hasHighActivity) ...[
            _buildInsightItem(
              Icons.trending_up,
              'Alta Actividad',
              'Mercado activo con ${statistics['totalActiveBids']} pujas en curso',
              Colors.orange,
            ),
            const SizedBox(height: 8),
          ],

          _buildInsightItem(
            Icons.lightbulb,
            'RecomendaciÃ³n',
            hasLowCompetition
                ? 'Considera hacer pujas en juegos sin competencia'
                : 'Revisa los juegos con menor actividad para mejores oportunidades',
            Colors.blue,
          ),
        ],
      ),
    );
  }

  Widget _buildInsightItem(IconData icon, String title, String description, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: color,
                  fontSize: 12,
                ),
              ),
              Text(
                description,
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildErrorCard(String error) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.error, color: Colors.red[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              error,
              style: TextStyle(color: Colors.red[600]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info, color: Colors.blue[600]),
              const SizedBox(width: 8),
              Text(
                'InformaciÃ³n del Sistema',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Los juegos mostrados son aquellos donde aÃºn no has participado. Una vez que realices una puja, el juego se moverÃ¡ a "Mis Subastas" donde podrÃ¡s gestionar tu participaciÃ³n.',
            style: TextStyle(color: Colors.blue[700]),
          ),
        ],
      ),
    );
  }

  Future<void> _navigateToActiveBids() async {
    final userProvider = context.read<UserProvider>();
    final sponsorProvider = context.read<SponsorProvider>();

    if (userProvider.currentUser == null || userProvider.token == null) {
      CustomSnackBar.showError(context, 'Usuario no autenticado');
      return;
    }

    try {
      // Pre-cargar pujas activas si no estÃ¡n cargadas
      if (sponsorProvider.activeBidsResponse == null) {
        // Mostrar indicador de carga
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        );

        await sponsorProvider.loadActiveBids(
          userProvider.currentUser!.id,
          userProvider.token!,
        );

        // Cerrar indicador de carga
        if (mounted) Navigator.pop(context);
      }

      // Navegar a la pÃ¡gina
      if (mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ActiveBidsPage(),
          ),
        );

        // Actualizar datos al regresar
        _refreshData();
      }
    } catch (e) {
      // Cerrar indicador de carga si estÃ¡ abierto
      if (mounted && Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      if (mounted) {
        CustomSnackBar.showError(context, 'Error al cargar pujas: $e');
      }
    }
  }


  Future<void> _refreshData() async {
    final userProvider = context.read<UserProvider>();
    final sponsorProvider = context.read<SponsorProvider>();

    if (userProvider.currentUser != null) {
      await Future.wait([
        sponsorProvider.refreshAvailableGames(userProvider.currentUser!.id),

        // ðŸ†• NUEVO: Refrescar pujas activas
        if (userProvider.token != null)
          sponsorProvider.refreshActiveBids(
            userProvider.currentUser!.id,
            userProvider.token!,
          ),
      ]);

      if (mounted) {
        CustomSnackBar.showSuccess(context, 'Datos actualizados correctamente');
      }
    }
  }


  void _showComingSoon(String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.construction, color: Colors.orange[600]),
            const SizedBox(width: 8),
            Text(feature),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('La funcionalidad "$feature" estarÃ¡ disponible prÃ³ximamente.'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'Mientras tanto, puedes explorar los juegos disponibles y realizar pujas.',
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
            child: const Text('Entendido'),
          ),
          if (feature == 'Mis Subastas') ...[
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AvailableGamesPage(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Ver Disponibles'),
            ),
          ],
        ],
      ),
    );
  }
}