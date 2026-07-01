// lib/shared/widgets/unified_clue_dialog.dart
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../../shared/models/clue_models.dart';
import '../../shared/widgets/location_picker_dialog.dart';

class UnifiedClueDialog extends StatefulWidget {
  final Function(CreateClueRequest) onSave;
  final String? gameId; // Para usar desde gestionar juego
  final int? currentCluesCount; // Para asignar orden correcto

  const UnifiedClueDialog({
    Key? key,
    required this.onSave,
    this.gameId,
    this.currentCluesCount,
  }) : super(key: key);

  @override
  State<UnifiedClueDialog> createState() => _UnifiedClueDialogState();
}

class _UnifiedClueDialogState extends State<UnifiedClueDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _hintController = TextEditingController();
  final _answerController = TextEditingController();

  // Configuración de la pista (todos los campos de ambas interfaces)
  ClueType _selectedClueType = ClueType.qr;
  LatLng? _selectedLocation;
  String? _generatedClueId;
  int _difficultyLevel = 1;
  int _pointsReward = 10;
  bool _isOptional = false;

  @override
  void initState() {
    super.initState();
    _generateNewClueId();
  }

  void _generateNewClueId() {
    setState(() {
      _generatedClueId = CreateClueRequest.generateUniqueClueId();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _hintController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.psychology, color: Theme.of(context).primaryColor),
          const SizedBox(width: 8),
          const Text('Agregar Pista'),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: MediaQuery.of(context).size.height * 0.8, // Altura fija para scroll
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ✅ ID ÚNICO GENERADO
                _buildClueIdSection(),
                const SizedBox(height: 16),

                // ✅ INFORMACIÓN BÁSICA
                _buildBasicInfoSection(),
                const SizedBox(height: 16),

                // ✅ TIPO DE PISTA (del diálogo original)
                _buildClueTypeSection(),
                const SizedBox(height: 16),

                // ✅ UBICACIÓN (igual en ambos)
                _buildLocationSection(),
                const SizedBox(height: 16),

                // ✅ CONFIGURACIÓN AVANZADA (de AddCluePage)
                _buildAdvancedSettingsSection(),
                const SizedBox(height: 16),

                // ✅ INFORMACIÓN ADICIONAL
                _buildAdditionalInfoSection(),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _saveClue,
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
          ),
          child: const Text('Agregar Pista'),
        ),
      ],
    );
  }

  Widget _buildClueIdSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.purple[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.purple[200]!),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.qr_code, color: Colors.purple[700], size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'ID único de la pista',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.purple[700],
                  ),
                ),
              ),
              InkWell(
                onTap: _generateNewClueId,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.purple[100],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(
                    Icons.refresh,
                    size: 16,
                    color: Colors.purple[700],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              _generatedClueId ?? 'Generando...',
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Este código se usará para generar el QR único de la pista',
            style: TextStyle(
              fontSize: 11,
              color: Colors.purple[600],
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Column(
      children: [
        // Título
        TextFormField(
          controller: _titleController,
          decoration: InputDecoration(
            labelText: 'Título de la Pista *',
            hintText: 'Ej: El árbol centenario',
            prefixIcon: const Icon(Icons.title),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'El título es requerido';
            }
            if (value.trim().length < 3) {
              return 'El título debe tener al menos 3 caracteres';
            }
            return null;
          },
          maxLength: 100,
        ),
        const SizedBox(height: 16),

        // Descripción
        TextFormField(
          controller: _descriptionController,
          decoration: InputDecoration(
            labelText: 'Descripción *',
            hintText: 'Describe qué deben buscar los jugadores...',
            prefixIcon: const Icon(Icons.description),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          maxLines: 3,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'La descripción es requerida';
            }
            if (value.trim().length < 10) {
              return 'La descripción debe tener al menos 10 caracteres';
            }
            return null;
          },
          maxLength: 300,
        ),
      ],
    );
  }

  Widget _buildClueTypeSection() {
    return DropdownButtonFormField<ClueType>(
      value: _selectedClueType,
      decoration: InputDecoration(
        labelText: 'Tipo de Pista',
        prefixIcon: const Icon(Icons.category),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      items: ClueType.values.map((type) {
        String label;
        IconData icon;

        switch (type) {
          case ClueType.qr:
            label = 'Código QR';
            icon = Icons.qr_code;
            break;
          case ClueType.location:
            label = 'Ubicación';
            icon = Icons.location_on;
            break;
          case ClueType.riddle:
            label = 'Adivinanza';
            icon = Icons.quiz;
            break;
          case ClueType.photo:
            label = 'Foto';
            icon = Icons.photo_camera;
            break;
          case ClueType.text:
            label = 'Texto';
            icon = Icons.text_fields;
            break;
          case ClueType.multiple_choice:
            label = 'Opción múltiple';
            icon = Icons.radio_button_checked;
            break;
        }

        return DropdownMenuItem(
          value: type,
          child: Row(
            children: [
              Icon(icon, size: 16),
              const SizedBox(width: 8),
              Text(label),
            ],
          ),
        );
      }).toList(),
      onChanged: (ClueType? value) {
        if (value != null) {
          setState(() {
            _selectedClueType = value;
          });
        }
      },
    );
  }

  Widget _buildLocationSection() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              Icons.location_on,
              color: _selectedLocation != null
                  ? Colors.green[700]
                  : Colors.grey[600],
            ),
            title: Text(
              _selectedLocation != null
                  ? 'Ubicación seleccionada'
                  : 'Seleccionar ubicación en el mapa',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: _selectedLocation != null
                    ? Colors.green[700]
                    : Colors.grey[700],
              ),
            ),
            subtitle: _selectedLocation != null
                ? Text(
              'Lat: ${_selectedLocation!.latitude.toStringAsFixed(6)}\n'
                  'Lng: ${_selectedLocation!.longitude.toStringAsFixed(6)}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.green[600],
              ),
            )
                : const Text(
              'La ubicación ayudará a los jugadores a encontrar la pista',
              style: TextStyle(fontSize: 12),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_selectedLocation != null)
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _selectedLocation = null;
                      });
                    },
                    icon: const Icon(Icons.clear, color: Colors.red),
                    tooltip: 'Limpiar ubicación',
                  ),
                IconButton(
                  onPressed: _openLocationPicker,
                  icon: Icon(
                    _selectedLocation != null
                        ? Icons.edit_location
                        : Icons.add_location,
                    color: Theme.of(context).primaryColor,
                  ),
                  tooltip: _selectedLocation != null
                      ? 'Cambiar ubicación'
                      : 'Seleccionar ubicación',
                ),
              ],
            ),
            onTap: _openLocationPicker,
          ),
        ],
      ),
    );
  }

  Widget _buildAdvancedSettingsSection() {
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
              Icon(Icons.settings, color: Colors.blue[700]),
              const SizedBox(width: 8),
              Text(
                'Configuración Avanzada',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Nivel de dificultad
          Row(
            children: [
              const Icon(Icons.star, color: Colors.amber),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dificultad: $_difficultyLevel/5',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      _getDifficultyText(_difficultyLevel),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: _getDifficultyColor(_difficultyLevel),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Slider(
            value: _difficultyLevel.toDouble(),
            min: 1,
            max: 5,
            divisions: 4,
            label: _getDifficultyText(_difficultyLevel),
            onChanged: (value) {
              setState(() {
                _difficultyLevel = value.round();
              });
            },
          ),
          const SizedBox(height: 16),

          // Puntos de recompensa
          Row(
            children: [
              const Icon(Icons.stars, color: Colors.purple),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Puntos de recompensa: $_pointsReward',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      'Puntos que ganarán los jugadores',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Slider(
            value: _pointsReward.toDouble(),
            min: 5,
            max: 50,
            divisions: 9,
            label: '$_pointsReward puntos',
            onChanged: (value) {
              setState(() {
                _pointsReward = value.round();
              });
            },
          ),
          const SizedBox(height: 16),

          // Pista opcional
          SwitchListTile(
            title: const Text('Pista opcional'),
            subtitle: const Text('Los jugadores pueden saltarse esta pista'),
            value: _isOptional,
            onChanged: (value) {
              setState(() {
                _isOptional = value;
              });
            },
            secondary: const Icon(Icons.skip_next),
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalInfoSection() {
    return Column(
      children: [
        // Pista/Ayuda adicional
        TextFormField(
          controller: _hintController,
          decoration: InputDecoration(
            labelText: 'Pista/Ayuda (Opcional)',
            hintText: 'Una ayuda adicional para los jugadores...',
            prefixIcon: const Icon(Icons.help_outline),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          maxLines: 2,
          maxLength: 200,
        ),
        const SizedBox(height: 16),

        // Código/Respuesta
        TextFormField(
          controller: _answerController,
          decoration: InputDecoration(
            labelText: 'Código/Respuesta',
            hintText: 'Código QR o respuesta esperada',
            prefixIcon: const Icon(Icons.qr_code),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'El código/respuesta es requerido';
            }
            return null;
          },
          maxLength: 50,
        ),
      ],
    );
  }

  String _getDifficultyText(int level) {
    switch (level) {
      case 1: return 'Muy fácil';
      case 2: return 'Fácil';
      case 3: return 'Medio';
      case 4: return 'Difícil';
      case 5: return 'Muy difícil';
      default: return 'Medio';
    }
  }

  Color _getDifficultyColor(int level) {
    switch (level) {
      case 1: return Colors.green;
      case 2: return Colors.lightGreen;
      case 3: return Colors.orange;
      case 4: return Colors.deepOrange;
      case 5: return Colors.red;
      default: return Colors.orange;
    }
  }

  Future<void> _openLocationPicker() async {
    final result = await showDialog<LatLng>(
      context: context,
      builder: (context) => LocationPickerDialog(
        initialLocation: _selectedLocation,
        title: 'Ubicación de "${_titleController.text.isEmpty ? 'la pista' : _titleController.text}"',
      ),
    );

    if (result != null) {
      setState(() {
        _selectedLocation = result;
      });
    }
  }

  void _saveClue() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validar ubicación si es requerida
    if (_selectedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.error, color: Colors.white),
              SizedBox(width: 8),
              Text('Por favor selecciona una ubicación en el mapa'),
            ],
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final clue = CreateClueRequest(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      idPista: _generatedClueId!,
      type: _selectedClueType,
      answer: _answerController.text.trim(),
      pointsValue: _pointsReward,
      order: widget.currentCluesCount ?? 0,
      latitude: _selectedLocation?.latitude,
      longitude: _selectedLocation?.longitude,
      // ✅ CORREGIDO: Convertir String a List<String> para hints
      hints: _hintController.text.trim().isEmpty
          ? null
          : [_hintController.text.trim()],
      // Campos adicionales que podrían existir en tu modelo
      // difficultyLevel: _difficultyLevel,  // Comentado si no existe en el modelo
      // isOptional: _isOptional,           // Comentado si no existe en el modelo
    );

    widget.onSave(clue);
    Navigator.of(context).pop();
  }
}