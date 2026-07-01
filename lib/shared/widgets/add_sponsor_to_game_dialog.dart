import 'package:flutter/material.dart';
import 'package:provider/provider.dart' as provider;
import '../../../core/constants/app_constants.dart';
import '../../../shared/models/sponsor_models.dart';
import '../../../shared/models/clue_models.dart';
import '../../../shared/models/game_sponsor_association_models.dart';
import '../../../shared/services/game_sponsor_api_service.dart';
import '../../../features/admin/presentation/providers/game_sponsor_provider.dart';
import '../../features/auth/presentation/providers/user_provider.dart';

class AddSponsorToGameDialog extends StatefulWidget {
  final String gameId;
  final BuildContext parentContext;
  final Function(GameSponsorAssociation)? onSponsorAdded;

  const AddSponsorToGameDialog({
    super.key,
    required this.gameId,
    required this.parentContext,
    this.onSponsorAdded,
  });

  @override
  State<AddSponsorToGameDialog> createState() => _AddSponsorToGameDialogState();
}

class _AddSponsorToGameDialogState extends State<AddSponsorToGameDialog> {
  final PageController _pageController = PageController();
  int _currentStep = 0;

  bool _isLoadingSponsors = true;
  bool _isLoadingClues = true;
  bool _isSubmitting = false;

  List<Sponsor> _availableSponsors = [];
  List<Clue> _collaborativeClues = [];
  List<GameSponsorAssociation> _existingAssociations = [];
  String? _errorMessage;

  final TextEditingController _searchController = TextEditingController();
  List<Sponsor> _filteredSponsors = [];

  Sponsor? _selectedSponsor;
  bool _isGeneralSponsor = true;
  Clue? _selectedClue;
  SponsorshipType _sponsorshipType = SponsorshipType.prize;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _searchController.addListener(_filterSponsors);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    try {
      setState(() {
        _isLoadingSponsors = true;
        _isLoadingClues = true;
        _errorMessage = null;
      });

      final sponsorProvider = provider.Provider.of<GameSponsorProvider>(widget.parentContext, listen: false);
      final userProvider = provider.Provider.of<UserProvider>(widget.parentContext, listen: false);

      sponsorProvider.initialize(userProvider);

      final futures = await Future.wait([
        sponsorProvider.getAvailableSponsorsForGame(widget.gameId),
        sponsorProvider.getCollaborativeClues(widget.gameId),
        sponsorProvider.loadGameAssociations(widget.gameId),
      ]);

      setState(() {
        _availableSponsors = futures[0] as List<Sponsor>;
        _collaborativeClues = futures[1] as List<Clue>;
        _existingAssociations = sponsorProvider.getGameAssociations(widget.gameId);
        _filteredSponsors = _availableSponsors;
        _isLoadingSponsors = false;
        _isLoadingClues = false;
      });

      _filterAvailableSponsors();

    } catch (e) {
      setState(() {
        _errorMessage = 'Error al cargar datos: $e';
        _isLoadingSponsors = false;
        _isLoadingClues = false;
      });
    }
  }

  void _filterAvailableSponsors() {
    final associatedSponsorIds = _existingAssociations.map((a) => a.sponsorId).toSet();
    final availableSponsors = _availableSponsors.where((sponsor) =>
    !associatedSponsorIds.contains(sponsor.id)
    ).toList();

    setState(() {
      _availableSponsors = availableSponsors;
      _filteredSponsors = availableSponsors;
    });
  }

  void _filterSponsors() {
    final search = _searchController.text.toLowerCase();
    setState(() {
      if (search.isEmpty) {
        _filteredSponsors = _availableSponsors;
      } else {
        _filteredSponsors = _availableSponsors.where((sponsor) {
          return sponsor.nombreEmpresa.toLowerCase().contains(search) ||
              sponsor.nit.toLowerCase().contains(search) ||
              sponsor.representanteLegal.toLowerCase().contains(search);
        }).toList();
      }
    });
  }

  List<Clue> get _availableCollaborativeClues {
    final sponsoredClueIds = _existingAssociations
        .where((a) => a.isClueSponsorship)
        .map((a) => a.clueId)
        .toSet();

    return _collaborativeClues.where((clue) =>
    !sponsoredClueIds.contains(clue.id)
    ).toList();
  }

  Future<void> _submitSponsorAssociation() async {
    if (_selectedSponsor == null) {
      _showError('Debe seleccionar un sponsor');
      return;
    }

    if (!_isGeneralSponsor && _selectedClue == null) {
      _showError('Debe seleccionar una pista colaborativa');
      return;
    }

    try {
      setState(() {
        _isSubmitting = true;
      });

      final sponsorProvider = provider.Provider.of<GameSponsorProvider>(widget.parentContext, listen: false);
      bool success;

      // ✅ CORRECCIÓN: Usar createAssociation con gameId incluido en el request
      final request = CreateGameSponsorAssociationRequest(
        gameId: widget.gameId,
        sponsorId: _selectedSponsor!.id!,
        clueId: !_isGeneralSponsor && _selectedClue != null ? _selectedClue!.id : null,
        sponsorshipType: _sponsorshipType,
        sponsorshipAmount: _amountController.text.isNotEmpty
            ? double.tryParse(_amountController.text)
            : null,
        sponsorshipDescription: _descriptionController.text.isNotEmpty
            ? _descriptionController.text.trim()
            : null,
      );

      success = await sponsorProvider.createAssociation(widget.gameId, request);

      if (success) {
        await sponsorProvider.loadGameAssociations(widget.gameId);
        final newAssociations = sponsorProvider.getGameAssociations(widget.gameId);
        final newAssociation = newAssociations.firstWhere(
              (a) => a.sponsorId == _selectedSponsor!.id,
        );

        if (widget.onSponsorAdded != null) {
          widget.onSponsorAdded!(newAssociation);
        }

        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(widget.parentContext).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Sponsor "${_selectedSponsor!.nombreEmpresa}" ${_isGeneralSponsor ? "agregado" : "asignado a pista"} exitosamente',
                    ),
                  ),
                ],
              ),
              backgroundColor: AppConstants.successColor,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      } else {
        _showError(sponsorProvider.errorMessage ?? 'Error al agregar sponsor');
      }

    } catch (e) {
      _showError('Error de conexión: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _nextStep() {
    if (_currentStep < 3) {
      setState(() {
        _currentStep++;
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  bool _canProceedFromCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _selectedSponsor != null;
      case 1:
        return true;
      case 2:
        return _isGeneralSponsor || _selectedClue != null;
      case 3:
        return true;
      default:
        return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppConstants.primaryColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.business,
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Agregar Sponsor al Juego',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Paso ${_currentStep + 1} de 4',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            LinearProgressIndicator(
              value: (_currentStep + 1) / 4,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(AppConstants.primaryColor),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildSponsorSelectionStep(),
                  _buildAssociationTypeStep(),
                  _buildClueSelectionStep(),
                  _buildDetailsStep(),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _currentStep > 0 ? _previousStep : null,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.arrow_back, size: 16),
                        const SizedBox(width: 4),
                        Text('Anterior'),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _canProceedFromCurrentStep() && !_isSubmitting
                        ? (_currentStep == 3 ? _submitSponsorAssociation : _nextStep)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                        : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_currentStep == 3 ? 'Agregar Sponsor' : 'Siguiente'),
                        const SizedBox(width: 4),
                        Icon(
                          _currentStep == 3 ? Icons.check : Icons.arrow_forward,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Los métodos de construcción de UI continúan igual...
  Widget _buildSponsorSelectionStep() {
    if (_isLoadingSponsors) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Cargando sponsors disponibles...'),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(
              'Error al cargar sponsors',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadInitialData,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (_availableSponsors.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.business_center, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No hay sponsors disponibles',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Todos los sponsors ya están asociados a este juego',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Seleccionar Sponsor',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Elige el sponsor que deseas asociar al juego',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Buscar por empresa, NIT o representante...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _filteredSponsors.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 48, color: Colors.grey[400]),
                  const SizedBox(height: 8),
                  Text(
                    'No se encontraron sponsors',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            )
                : ListView.builder(
              itemCount: _filteredSponsors.length,
              itemBuilder: (context, index) {
                final sponsor = _filteredSponsors[index];
                final isSelected = _selectedSponsor?.id == sponsor.id;

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _selectedSponsor = sponsor;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: isSelected
                            ? Border.all(color: AppConstants.primaryColor, width: 2)
                            : null,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: AppConstants.primaryColor.withOpacity(0.1),
                            child: Text(
                              _getSponsorInitials(sponsor.nombreEmpresa),
                              style: TextStyle(
                                color: AppConstants.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sponsor.nombreEmpresa,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'NIT: ${sponsor.nit}',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Icon(
                              Icons.check_circle,
                              color: AppConstants.primaryColor,
                              size: 24,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssociationTypeStep() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tipo de Asociación',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 32),
          Card(
            child: RadioListTile<bool>(
              value: true,
              groupValue: _isGeneralSponsor,
              onChanged: (value) {
                setState(() {
                  _isGeneralSponsor = value!;
                  _selectedClue = null;
                });
              },
              title: const Text(
                'Sponsor General',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text(
                'El sponsor estará asociado al juego en general',
              ),
              secondary: Icon(
                Icons.public,
                color: _isGeneralSponsor ? AppConstants.primaryColor : Colors.grey,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: RadioListTile<bool>(
              value: false,
              groupValue: _isGeneralSponsor,
              onChanged: _availableCollaborativeClues.isNotEmpty
                  ? (value) {
                setState(() {
                  _isGeneralSponsor = value!;
                  _selectedClue = null;
                });
              }
                  : null,
              title: const Text(
                'Sponsor de Pista Colaborativa',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                _availableCollaborativeClues.isNotEmpty
                    ? 'El sponsor estará asociado a una pista específica'
                    : 'No hay pistas colaborativas disponibles',
              ),
              secondary: Icon(
                Icons.location_on,
                color: !_isGeneralSponsor && _availableCollaborativeClues.isNotEmpty
                    ? AppConstants.primaryColor
                    : Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClueSelectionStep() {
    if (_isGeneralSponsor) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.public, size: 64, color: AppConstants.primaryColor),
            const SizedBox(height: 16),
            Text(
              'Sponsor General Seleccionado',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppConstants.primaryColor,
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Seleccionar Pista Colaborativa',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          if (_availableCollaborativeClues.isEmpty)
            Center(
              child: Column(
                children: [
                  Icon(Icons.location_off, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text('No hay pistas disponibles'),
                ],
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                itemCount: _availableCollaborativeClues.length,
                itemBuilder: (context, index) {
                  final clue = _availableCollaborativeClues[index];
                  final isSelected = _selectedClue?.id == clue.id;

                  return Card(
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _selectedClue = clue;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: isSelected
                              ? Border.all(color: AppConstants.primaryColor, width: 2)
                              : null,
                        ),
                        child: Row(
                          children: [
                            Container(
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
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                clue.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (isSelected)
                              Icon(
                                Icons.check_circle,
                                color: AppConstants.primaryColor,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailsStep() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Detalles del Patrocinio',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tipo de Patrocinio'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: SponsorshipType.values.map((type) {
                      return FilterChip(
                        label: Text(type.displayName),
                        selected: _sponsorshipType == type,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _sponsorshipType = type;
                            });
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  Text('Monto (Opcional)'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'Ej: 1000000',
                      prefixText: '\$ ',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Descripción (Opcional)'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _descriptionController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Detalles del patrocinio...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getSponsorInitials(String nombreEmpresa) {
    final words = nombreEmpresa.split(' ');
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    return words[0].substring(0, 1).toUpperCase();
  }
}