import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/models/sponsor_models.dart';
import '../../../../shared/models/game_sponsor_association_models.dart';
import '../../../../shared/widgets/custom_snackbar.dart';
import '../../../auth/presentation/providers/user_provider.dart';
import '../providers/game_sponsor_provider.dart';
import '../providers/sponsor_provider.dart';

class AssignSponsorToGamePage extends StatefulWidget {
  final String gameId;
  final String gameName;

  const AssignSponsorToGamePage({
    super.key,
    required this.gameId,
    required this.gameName,
  });

  @override
  State<AssignSponsorToGamePage> createState() => _AssignSponsorToGamePageState();
}

class _AssignSponsorToGamePageState extends State<AssignSponsorToGamePage> {
  Sponsor? _selectedSponsor;
  SponsorshipType _selectedType = SponsorshipType.prize;
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAvailableSponsors();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadAvailableSponsors() async {
    final gameSponsorProvider = context.read<GameSponsorProvider>();
    await gameSponsorProvider.getAvailableSponsorsForGame(widget.gameId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Asignar Sponsor'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer<GameSponsorProvider>(
        builder: (context, gameSponsorProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Información del juego
                _buildGameInfo(),
                const SizedBox(height: 24),

                // Seleccionar sponsor
                _buildSponsorSelector(gameSponsorProvider),
                const SizedBox(height: 24),

                // Tipo de patrocinio
                _buildSponsorshipTypeSelector(),
                const SizedBox(height: 24),

                // Monto del patrocinio
                _buildAmountField(),
                const SizedBox(height: 24),

                // Descripción
                _buildDescriptionField(),
                const SizedBox(height: 32),

                // Botón de asignar
                _buildAssignButton(gameSponsorProvider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildGameInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppConstants.primaryColor, AppConstants.accentColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.games,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Juego',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.gameName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSponsorSelector(GameSponsorProvider gameSponsorProvider) {
    return FutureBuilder<List<Sponsor>>(
      future: gameSponsorProvider.getAvailableSponsorsForGame(widget.gameId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        final sponsors = snapshot.data ?? [];

        if (sponsors.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                const Icon(Icons.warning_amber, color: Colors.orange, size: 48),
                const SizedBox(height: 8),
                const Text(
                  'No hay sponsors disponibles',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Todos los sponsors ya están asignados a este juego',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Seleccionar Sponsor',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<Sponsor>(
                  isExpanded: true,
                  value: _selectedSponsor,
                  hint: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('Selecciona un sponsor'),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  items: sponsors.map((sponsor) {
                    return DropdownMenuItem<Sponsor>(
                      value: sponsor,
                      child: Row(
                        children: [
                          if (sponsor.logo.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                sponsor.logo,
                                width: 40,
                                height: 40,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                      width: 40,
                                      height: 40,
                                      color: Colors.grey[300],
                                      child: const Icon(Icons.business, size: 20),
                                    ),
                              ),
                            )
                          else
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppConstants.primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.business,
                                color: AppConstants.primaryColor,
                                size: 20,
                              ),
                            ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sponsor.nombreEmpresa,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'NIT: ${sponsor.nit}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (Sponsor? sponsor) {
                    setState(() {
                      _selectedSponsor = sponsor;
                    });
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSponsorshipTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tipo de Patrocinio',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: SponsorshipType.values.map((type) {
            final isSelected = _selectedType == type;
            return ChoiceChip(
              label: Text(_getSponsorshipTypeLabel(type)),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() {
                    _selectedType = type;
                  });
                }
              },
              selectedColor: AppConstants.primaryColor,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: Colors.blue[700], size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _getSponsorshipTypeDescription(_selectedType),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue[700],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAmountField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Monto del Patrocinio (Opcional)',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _amountController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'Ej: 1000000',
            prefixIcon: const Icon(Icons.attach_money),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Descripción (Opcional)',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _descriptionController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Detalles adicionales del patrocinio...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
        ),
      ],
    );
  }

  Widget _buildAssignButton(GameSponsorProvider gameSponsorProvider) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading || _selectedSponsor == null
            ? null
            : () => _assignSponsor(gameSponsorProvider),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppConstants.primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        )
            : const Text(
          'Asignar Sponsor',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Future<void> _assignSponsor(GameSponsorProvider gameSponsorProvider) async {
    if (_selectedSponsor == null) {
      CustomSnackBar.showError(context, 'Debes seleccionar un sponsor');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final amount = _amountController.text.trim().isNotEmpty
          ? double.tryParse(_amountController.text.trim())
          : null;

      final request = CreateGameSponsorAssociationRequest(
        gameId: widget.gameId,
        sponsorId: _selectedSponsor!.id ?? '',
        sponsorshipType: _selectedType,
        sponsorshipAmount: amount,
        sponsorshipDescription: _descriptionController.text.trim().isNotEmpty
            ? _descriptionController.text.trim()
            : null,
      );

      final success = await gameSponsorProvider.createAssociation(
        widget.gameId,
        request,
      );

      if (mounted) {
        if (success) {
          CustomSnackBar.showSuccess(
            context,
            'Sponsor asignado exitosamente',
          );
          Navigator.pop(context, true);
        } else {
          CustomSnackBar.showError(
            context,
            gameSponsorProvider.errorMessage ?? 'Error al asignar sponsor',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        CustomSnackBar.showError(context, 'Error: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _getSponsorshipTypeLabel(SponsorshipType type) {
    switch (type) {
      case SponsorshipType.main:
        return 'Principal';
      case SponsorshipType.secondary:
        return 'Secundario';
      case SponsorshipType.media:
        return 'Multimedia';
      case SponsorshipType.prize:
        return 'Premio';
    }
  }

  String _getSponsorshipTypeDescription(SponsorshipType type) {
    switch (type) {
      case SponsorshipType.main:
        return 'Sponsor principal del juego con máxima visibilidad';
      case SponsorshipType.secondary:
        return 'Sponsor secundario con visibilidad moderada';
      case SponsorshipType.media:
        return 'Patrocinio de contenido multimedia';
      case SponsorshipType.prize:
        return 'Patrocinio de premios del juego';
    }
  }
}