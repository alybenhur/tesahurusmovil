// lib/features/admin/presentation/pages/sponsors_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sponsor_provider.dart';
import '../../../auth/presentation/providers/user_provider.dart';
import '../../../../shared/models/sponsor_models.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../../../shared/widgets/confirmation_dialog.dart';
import 'create_sponsor_page.dart';
import 'edit_sponsor_page.dart';

class SponsorsPage extends StatefulWidget {
  const SponsorsPage({Key? key}) : super(key: key);

  @override
  State<SponsorsPage> createState() => _SponsorsPageState();
}

class _SponsorsPageState extends State<SponsorsPage> {
  // Estados locales
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();

    // Cargar datos iniciales
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  void _loadInitialData() {
    final sponsorProvider = Provider.of<SponsorProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    // Inicializar SponsorProvider con UserProvider si no está conectado
    sponsorProvider.initialize(userProvider);

    // Cargar sponsors
    sponsorProvider.loadSponsors();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildSearchAndFilter(),
          Expanded(
            child: _buildSponsorsList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createNewSponsor,
        icon: const Icon(Icons.add),
        label: const Text('Crear Sponsor'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
    );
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
              hintText: 'Buscar sponsors...',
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
              final sponsorProvider = context.read<SponsorProvider>();
              sponsorProvider.searchSponsors(value);
            },
          ),
          const SizedBox(height: 12),

          // Botón limpiar búsqueda
          if (_searchQuery.isNotEmpty)
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _clearFilters,
                    icon: const Icon(Icons.clear),
                    label: const Text('Limpiar búsqueda'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[600],
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildSponsorsList() {
    return Consumer<SponsorProvider>(
      builder: (context, sponsorProvider, child) {
        if (sponsorProvider.isLoading) {
          return const LoadingWidget(message: 'Cargando sponsors...');
        }

        if (sponsorProvider.hasError) {
          return ErrorDisplayWidget(
            message: sponsorProvider.errorMessage ?? 'Error al cargar sponsors',
            onRetry: _refreshData,
          );
        }

        final sponsors = sponsorProvider.filteredSponsors;

        if (sponsors.isEmpty) {
          if (!sponsorProvider.hasSponsors) {
            return EmptyStateWidget(
              title: '¡Crea tu primer sponsor!',
              subtitle: 'No tienes sponsors registrados aún.\nComienza agregando empresas patrocinadoras.',
              icon: Icons.business,
              actionText: 'Crear Sponsor',
              onAction: _createNewSponsor,
            );
          } else {
            return const EmptyStateWidget(
              title: 'No se encontraron sponsors',
              subtitle: 'Prueba ajustando los filtros de búsqueda.',
              icon: Icons.search_off,
            );
          }
        }

        return RefreshIndicator(
          onRefresh: _refreshData,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sponsors.length,
            itemBuilder: (context, index) {
              final sponsor = sponsors[index];
              return _buildSponsorCard(sponsor, sponsorProvider);
            },
          ),
        );
      },
    );
  }

  Widget _buildSponsorCard(Sponsor sponsor, SponsorProvider sponsorProvider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _viewSponsorDetails(sponsor),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con logo y nombre de empresa
              Row(
                children: [
                  // Logo del sponsor
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        sponsor.logo,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[100],
                            child: Icon(
                              Icons.business,
                              color: Colors.grey[400],
                              size: 30,
                            ),
                          );
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            color: Colors.grey[100],
                            child: Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                value: loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                    : null,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Información principal
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sponsor.nombreEmpresa,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'NIT: ${sponsor.nit}',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Representante legal
              Row(
                children: [
                  Icon(Icons.person, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      sponsor.representanteLegal,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Información de contacto
              Row(
                children: [
                  _buildInfoChip(
                    icon: Icons.phone,
                    label: sponsor.celular,
                    color: Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildInfoChip(
                      icon: Icons.email,
                      label: sponsor.correo,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Fecha de creación si está disponible
              if (sponsor.createdAt != null) ...[
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 14, color: Colors.grey[500]),
                    const SizedBox(width: 4),
                    Text(
                      'Creado: ${_formatDate(sponsor.createdAt!)}',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],

              // Acciones
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _editSponsor(sponsor),
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text('Editar'),
                    ),
                  ),
                  const SizedBox(width: 8),

                  PopupMenuButton<String>(
                    onSelected: (action) => _handleSponsorAction(action, sponsor, sponsorProvider),
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'view',
                        child: ListTile(
                          leading: Icon(Icons.visibility),
                          title: Text('Ver Detalles'),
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
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // Métodos de utilidad
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  // Métodos de acciones
  void _createNewSponsor() async {
    final result = await Navigator.of(context).push<Sponsor>(
      MaterialPageRoute(
        builder: (context) => const CreateSponsorPage(),
      ),
    );

    if (result != null) {
      _refreshData();
      if (mounted) {
        CustomSnackBar.showSuccess(
          context,
          'Sponsor "${result.nombreEmpresa}" creado exitosamente',
        );
      }
    }
  }

  void _viewSponsorDetails(Sponsor sponsor) {
    // TODO: Crear página de detalles del sponsor o mostrar modal
    showDialog(
      context: context,
      builder: (context) => _buildSponsorDetailsDialog(sponsor),
    );
  }

  void _editSponsor(Sponsor sponsor) async {
    final result = await Navigator.of(context).push<Sponsor>(
      MaterialPageRoute(
        builder: (context) => EditSponsorPage(sponsor: sponsor),
      ),
    );

    if (result != null) {
      _refreshData();
      if (mounted) {
        CustomSnackBar.showSuccess(
          context,
          'Sponsor "${result.nombreEmpresa}" actualizado exitosamente',
        );
      }
    }
  }

  void _handleSponsorAction(String action, Sponsor sponsor, SponsorProvider sponsorProvider) {
    switch (action) {
      case 'view':
        _viewSponsorDetails(sponsor);
        break;
      case 'duplicate':
        _duplicateSponsor(sponsor);
        break;
      case 'delete':
        _deleteSponsor(sponsor, sponsorProvider);
        break;
    }
  }

  void _duplicateSponsor(Sponsor sponsor) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreateSponsorPage(sponsorToDuplicate: sponsor),
      ),
    );
  }

  void _deleteSponsor(Sponsor sponsor, SponsorProvider sponsorProvider) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Eliminar Sponsor',
      message: '¿Estás seguro de que quieres eliminar "${sponsor.nombreEmpresa}"?\n\nEsta acción no se puede deshacer.',
      confirmText: 'Eliminar',
      confirmColor: Colors.red,
      icon: Icons.delete,
      onConfirm: () {},
    );

    if (confirmed == true) {
      final success = await sponsorProvider.deleteSponsor(sponsor.id!);

      if (mounted) {
        if (success) {
          CustomSnackBar.showSuccess(
            context,
            'Sponsor "${sponsor.nombreEmpresa}" eliminado exitosamente',
          );
        } else {
          CustomSnackBar.showError(
            context,
            sponsorProvider.errorMessage ?? 'Error al eliminar el sponsor',
          );
        }
      }
    }
  }

  Widget _buildSponsorDetailsDialog(Sponsor sponsor) {
    return AlertDialog(
      title: Text(sponsor.nombreEmpresa),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Logo
            Center(
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    sponsor.logo,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[100],
                        child: Icon(
                          Icons.business,
                          color: Colors.grey[400],
                          size: 50,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Información
            _buildDetailRow('NIT', sponsor.nit),
            _buildDetailRow('Empresa', sponsor.nombreEmpresa),
            _buildDetailRow('Representante Legal', sponsor.representanteLegal),
            _buildDetailRow('Celular', sponsor.celular),
            _buildDetailRow('Correo', sponsor.correo),

            if (sponsor.createdAt != null)
              _buildDetailRow('Fecha de Creación', _formatDate(sponsor.createdAt!)),

            if (sponsor.updatedAt != null)
              _buildDetailRow('Última Actualización', _formatDate(sponsor.updatedAt!)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cerrar'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            _editSponsor(sponsor);
          },
          child: const Text('Editar'),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  void _clearFilters() {
    setState(() {
      _searchQuery = '';
    });
    final sponsorProvider = context.read<SponsorProvider>();
    sponsorProvider.clearSearch();
  }

  Future<void> _refreshData() async {
    final sponsorProvider = Provider.of<SponsorProvider>(context, listen: false);
    await sponsorProvider.refresh();
  }
}