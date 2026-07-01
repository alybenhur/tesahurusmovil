// lib/shared/widgets/edit_sponsor_association_dialog.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart' as provider;
import '../models/game_sponsor_association_models.dart';
import '../models/clue_models.dart';
import '../services/clue_api_service.dart';
import '../services/game_sponsor_api_service.dart';
import '../../features/auth/presentation/providers/user_provider.dart';
import '../../core/constants/app_constants.dart';
import '../../features/admin/presentation/providers/game_sponsor_provider.dart';

class EditSponsorAssociationDialog extends StatefulWidget {
  final GameSponsorAssociation association;
  final String gameId;
  final Function(GameSponsorAssociation) onAssociationUpdated;

  const EditSponsorAssociationDialog({
    super.key,
    required this.association,
    required this.gameId,
    required this.onAssociationUpdated,
  });

  @override
  State<EditSponsorAssociationDialog> createState() => _EditSponsorAssociationDialogState();
}

class _EditSponsorAssociationDialogState extends State<EditSponsorAssociationDialog> {
  String? _selectedClueId;
  List<Clue> _availableClues = [];
  List<Clue> _allGameClues = [];
  Set<String> _associatedClueIds = <String>{}; // IDs de pistas ya asociadas a otros sponsors
  bool _isLoadingClues = true;
  bool _isSaving = false;
  String? _error;

  // Controllers y variables para monto
  final TextEditingController _amountController = TextEditingController();
  double? _sponsorshipAmount;
  String? _amountError;

  @override
  void initState() {
    super.initState();
    _selectedClueId = widget.association.clueId; // Pista actualmente asociada

    // Inicializar monto actual
    _sponsorshipAmount = widget.association.sponsorshipAmount;
    if (_sponsorshipAmount != null) {
      _amountController.text = _formatCurrency(_sponsorshipAmount!);
    }

    _loadGameClues();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _loadGameClues() async {
    try {
      setState(() {
        _isLoadingClues = true;
        _error = null;
      });

      final userProvider = provider.Provider.of<UserProvider>(context, listen: false);

      if (!userProvider.isAuthenticated || userProvider.token == null) {
        setState(() {
          _error = 'No autenticado';
          _isLoadingClues = false;
        });
        return;
      }

      // Cargar pistas del juego
      final cluesResponse = await ClueApiService.getGameClues(
        widget.gameId,
        token: userProvider.token!,
      );

      if (cluesResponse.success && cluesResponse.data != null) {
        _allGameClues = cluesResponse.data!;

        // Cargar asociaciones de sponsors existentes
        await _loadExistingAssociations(userProvider.token!);

        _filterAvailableClues();

        setState(() {
          _isLoadingClues = false;
        });
      } else {
        setState(() {
          _error = cluesResponse.message ?? 'Error al cargar pistas';
          _isLoadingClues = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error de conexión: $e';
        _isLoadingClues = false;
      });
    }
  }

  /// Cargar asociaciones existentes de sponsors para marcar pistas ya asociadas
  Future<void> _loadExistingAssociations(String token) async {
    try {
      print('Cargando asociaciones existentes para juego ${widget.gameId}');

      final associations = await GameSponsorApiService.getGameSponsors(widget.gameId, token);

      // Crear set de pistas ya asociadas, excluyendo la del sponsor actual
      _associatedClueIds = associations
          .where((association) =>
      association.clueId != null &&
          association.sponsorId != widget.association.sponsorId)
          .map((association) => association.clueId!)
          .toSet();

      print('Pistas ya asociadas: ${_associatedClueIds.length}');
      print('IDs: ${_associatedClueIds.join(", ")}');

    } catch (e) {
      print('Error cargando asociaciones existentes: $e');
      // No lanzar error, continuar sin marcar pistas asociadas
      _associatedClueIds = <String>{};
    }
  }

  void _filterAvailableClues() {
    // Incluir todas las pistas del juego (no filtrar por disponibilidad)
    // El filtrado visual se hará en la UI
    _availableClues = _allGameClues.where((clue) {
      // Filtrar pistas colaborativas
      if (_isCollaborativeClue(clue)) {
        return false;
      }
      return true;
    }).toList();

    // Ordenar por order
    _availableClues.sort((a, b) => (a.order ?? 0).compareTo(b.order ?? 0));

    print('Pistas filtradas: ${_availableClues.length}/${_allGameClues.length}');
    print('Colaborativas excluidas: ${_allGameClues.length - _availableClues.length}');
  }

  /// Verificar si una pista es colaborativa
  bool _isCollaborativeClue(Clue clue) {
    return clue.isCollaborative ?? false;
  }

  /// Verificar si una pista está asociada a otro sponsor
  bool _isClueAssociated(String? clueId) {
    if (clueId == null) return false;
    return _associatedClueIds.contains(clueId);
  }

  /// Verificar si una pista puede ser seleccionada
  bool _canSelectClue(Clue clue) {
    // No se puede seleccionar si está asociada a otro sponsor
    if (_isClueAssociated(clue.id)) {
      return false;
    }

    // No se puede seleccionar si es colaborativa
    if (_isCollaborativeClue(clue)) {
      return false;
    }

    return true;
  }

  /// Obtener el subtítulo apropiado para una pista
  String _getClueSubtitle(Clue clue) {
    if (_isCollaborativeClue(clue)) {
      return 'Pista colaborativa';
    }

    if (_isClueAssociated(clue.id)) {
      return 'Ya asociada a otro sponsor';
    }

    return clue.description;
  }

  /// Obtener el color de texto apropiado para una pista
  Color? _getClueTextColor(Clue clue) {
    if (!_canSelectClue(clue)) {
      return Colors.grey;
    }
    return null; // Color por defecto
  }

  /// Obtener el color de fondo apropiado para una pista
  Color? _getClueTileColor(Clue clue) {
    if (!_canSelectClue(clue)) {
      return Colors.grey[100];
    }
    return null; // Color por defecto
  }

  /// Formatear monto como moneda COP
  String _formatCurrency(double amount) {
    return '\$${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (match) => '${match[1]}.')} COP';
  }

  /// Parsear string de moneda a double
  double? _parseCurrency(String text) {
    try {
      // Remover símbolos de moneda y espacios
      String cleanText = text
          .replaceAll('\$', '')
          .replaceAll('COP', '')
          .replaceAll('.', '')
          .replaceAll(',', '')
          .trim();

      if (cleanText.isEmpty) return null;

      return double.parse(cleanText);
    } catch (e) {
      return null;
    }
  }

  /// Validar monto de patrocinio
  String? _validateAmount(String value) {
    if (value.trim().isEmpty) {
      return null; // El monto es opcional
    }

    final amount = _parseCurrency(value);
    if (amount == null) {
      return 'Formato de monto inválido';
    }

    if (amount < 0) {
      return 'El monto debe ser mayor o igual a 0';
    }

    if (amount > 999999999) {
      return 'El monto es demasiado alto';
    }

    return null;
  }

  /// Manejar cambios en el campo de monto
  void _onAmountChanged(String value) {
    setState(() {
      _amountError = _validateAmount(value);
      if (_amountError == null) {
        _sponsorshipAmount = _parseCurrency(value);
      }
    });
  }

  Future<void> _saveChanges() async {
    // Validar monto antes de continuar
    final amountValidation = _validateAmount(_amountController.text);
    if (amountValidation != null) {
      setState(() {
        _amountError = amountValidation;
      });
      return;
    }

    try {
      setState(() {
        _isSaving = true;
        _error = null;
        _amountError = null;
      });

      final userProvider = provider.Provider.of<UserProvider>(context, listen: false);

      // Crear request de actualización
      final updateRequest = UpdateGameSponsorAssociationRequest(
        clueId: _selectedClueId, // null para sponsor general
        sponsorshipAmount: _sponsorshipAmount, // Incluir monto
      );

      final updatedAssociation = await GameSponsorApiService.updateAssociation(
        widget.gameId,
        widget.association.sponsorId,
        updateRequest,
        //userProvider.token!,  // Cambiado de 'token:' a posicional
      );

      // Llamar callback con la asociación actualizada
      widget.onAssociationUpdated(updatedAssociation);

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      setState(() {
        _error = 'Error de conexión: $e';
        _isSaving = false;
      });
    }
  }

  bool get _hasChanges {
    final clueChanged = _selectedClueId != widget.association.clueId;
    final amountChanged = _sponsorshipAmount != widget.association.sponsorshipAmount;
    return clueChanged || amountChanged;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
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
                    IconData(
                      widget.association.sponsorshipType.iconCodePoint,
                      fontFamily: 'MaterialIcons',
                    ),
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Editar Asociación de Sponsor',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'ID: ${widget.association.sponsorId}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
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

            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Información del sponsor
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Color(widget.association.sponsorshipType.colorValue).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  widget.association.sponsorshipType.displayName,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(widget.association.sponsorshipType.colorValue),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                widget.association.isGeneralSponsorship ? 'Sponsor General' : 'Sponsor de Pista',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          if (widget.association.sponsorshipDescription != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              widget.association.sponsorshipDescription!,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ],
                          // Mostrar monto actual si existe
                          if (widget.association.sponsorshipAmount != null) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.green[50],
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.attach_money, size: 16, color: Colors.green[700]),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Monto actual: ${_formatCurrency(widget.association.sponsorshipAmount!)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.green[700],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Selector de pista
                    Text(
                      'Asociar a Pista',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    if (_isLoadingClues)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (_error != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red[300]!),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error, color: Colors.red[700], size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _error!,
                                style: TextStyle(color: Colors.red[700]),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Expanded(
                        child: Column(
                          children: [
                            // Opción "Sin pista asociada"
                            RadioListTile<String?>(
                              title: const Text('Sin pista asociada (Sponsor General)'),
                              subtitle: const Text('El sponsor aparecerá de forma general en el juego'),
                              value: null,
                              groupValue: _selectedClueId,
                              onChanged: (value) {
                                setState(() {
                                  _selectedClueId = value;
                                });
                              },
                            ),

                            const Divider(),

                            // Lista de pistas disponibles
                            Expanded(
                              child: ListView.builder(
                                itemCount: _availableClues.length,
                                itemBuilder: (context, index) {
                                  final clue = _availableClues[index];
                                  final canSelect = _canSelectClue(clue);

                                  return Container(
                                    margin: const EdgeInsets.symmetric(vertical: 2),
                                    decoration: BoxDecoration(
                                      color: _getClueTileColor(clue),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: RadioListTile<String?>(
                                      title: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '${clue.order}. ${clue.title}',
                                              style: TextStyle(
                                                color: _getClueTextColor(clue),
                                                fontWeight: canSelect ? FontWeight.normal : FontWeight.w300,
                                              ),
                                            ),
                                          ),
                                          // Icono visual para pistas no disponibles
                                          if (!canSelect) ...[
                                            const SizedBox(width: 8),
                                            Icon(
                                              _isCollaborativeClue(clue) ? Icons.people : Icons.lock,
                                              color: Colors.grey[600],
                                              size: 16,
                                            ),
                                          ],
                                        ],
                                      ),
                                      subtitle: Text(
                                        _getClueSubtitle(clue),
                                        style: TextStyle(
                                          color: canSelect ? null : Colors.grey[600],
                                          fontStyle: canSelect ? FontStyle.normal : FontStyle.italic,
                                        ),
                                      ),
                                      value: clue.id,
                                      groupValue: _selectedClueId,
                                      onChanged: canSelect ? (value) {
                                        setState(() {
                                          _selectedClueId = value;
                                        });
                                      } : null,
                                      // Personalizar colores del radio button
                                      activeColor: AppConstants.primaryColor,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 20),

                    // Campo de monto de patrocinio
                    Text(
                      'Monto de Patrocinio',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    TextFormField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Monto en COP',
                        hintText: '\$0 COP',
                        prefixIcon: const Icon(Icons.attach_money),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        errorText: _amountError,
                        suffixText: 'COP',
                        helperText: 'Opcional - Deja vacío si no aplica',
                      ),
                      onChanged: _onAmountChanged,
                      inputFormatters: [
                        // Permitir solo números
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Footer con botones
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
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isSaving || !_hasChanges ? null : _saveChanges,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: _isSaving
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                        : const Text('Guardar Cambios'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}