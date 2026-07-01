// admin/presentation/pages/add_clue_page.dart - VERSIÓN CORREGIDA CON TOKEN
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart'; // ✅ AGREGADO
import '../../../../shared/models/clue_models.dart';
import '../../../../shared/models/game_models.dart';
import '../../../../shared/services/clue_api_service.dart';
import '../../../../shared/models/api_response.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../../../../features/auth/presentation/providers/user_provider.dart'; // ✅ AGREGADO

class AddCluePage extends StatefulWidget {
  final String gameId;
  final Game? game;
  final String? adminId;
  final Clue? clueToEdit;

  const AddCluePage({
    Key? key,
    required this.gameId,
    this.game,
    this.adminId,
    this.clueToEdit,
  }) : super(key: key);

  @override
  _AddCluePageState createState() => _AddCluePageState();
}

class _AddCluePageState extends State<AddCluePage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _hintController = TextEditingController();
  final _answerController = TextEditingController();
  final _pointsController = TextEditingController();
  final _rangeController = TextEditingController();
  final _orderController = TextEditingController();

  ClueType _selectedType = ClueType.qr;
  bool _isLoading = false;
  String? _errorMessage;

  // 🔥 CONFIGURACIÓN COLABORATIVA - CAMPOS PRINCIPALES
  bool _isCollaborative = false;
  int _requiredPlayers = 2;
  int _collaborativeTimeLimit = 120; // en segundos

  // Ubicación
  double? _latitude;
  double? _longitude;

  String? get _adminId => widget.adminId ?? widget.game?.createdBy ?? 'admin';

  @override
  void initState() {
    super.initState();
    if (widget.clueToEdit != null) {
      _loadClueData();
    }

    // Valores por defecto
    _pointsController.text = '10';
    _orderController.text = '1';
    _rangeController.text = '50';
  }


  bool _checkAuthentication(UserProvider userProvider) {
    if (!userProvider.isAuthenticated || userProvider.token == null) {
      setState(() {
        _errorMessage = 'Necesitas iniciar sesión para crear pistas';
        _isLoading = false;
      });
      return false;
    }
    return true;
  }

  void _loadClueData() {
    final clue = widget.clueToEdit!;
    _titleController.text = clue.title;
    _descriptionController.text = clue.description;
    _hintController.text = clue.hint ?? '';
    _answerController.text = clue.answer ?? '';
    _pointsController.text = clue.pointsValue?.toString() ?? '';
    _rangeController.text = clue.range?.toString() ?? '';
    _orderController.text = clue.order.toString();
    _selectedType = clue.type;
    _latitude = clue.latitude;
    _longitude = clue.longitude;

    // 🔥 CARGAR DATOS COLABORATIVOS
    _isCollaborative = clue.isCollaborative ?? false;
    _requiredPlayers = clue.requiredPlayers ?? 2;
    _collaborativeTimeLimit = ((clue.collaborativeTimeLimit ?? 120000) / 1000).round();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _hintController.dispose();
    _answerController.dispose();
    _pointsController.dispose();
    _rangeController.dispose();
    _orderController.dispose();
    super.dispose();
  }

  // ✅ NUEVO: Verificar autenticación
 /* bool _checkAuthentication(UserProvider userProvider) {
    if (!userProvider.isAuthenticated || userProvider.token == null) {
      setState(() {
        _errorMessage = 'Necesitas iniciar sesión para crear pistas';
        _isLoading = false;
      });
      return false;
    }
    return true;
  }*/

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.clueToEdit != null ? 'Editar Pista' : 'Agregar Pista'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: _showHelpDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingWidget(message: 'Guardando pista...')
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Mostrar errores si los hay
              if (_errorMessage != null) _buildErrorMessage(),

              // 1. Información básica
              _buildSectionTitle('📝 Información Básica'),
              _buildBasicInfoSection(),
              const SizedBox(height: 24),

              // 2. Tipo de pista
              _buildSectionTitle('🎯 Tipo de Pista'),
              _buildClueTypeSection(),
              const SizedBox(height: 24),

              // 🔥 3. SECCIÓN COLABORATIVA - SIEMPRE VISIBLE
              _buildSectionTitle('👥 Configuración Colaborativa'),
              _buildCollaborativeSection(),
              const SizedBox(height: 24),

              // 4. Configuración específica según tipo
              if (_selectedType == ClueType.location) ...[
                _buildSectionTitle('📍 Configuración de Ubicación'),
                _buildLocationSection(),
                const SizedBox(height: 24),
              ],

              if (_selectedType == ClueType.riddle || _selectedType == ClueType.text) ...[
                _buildSectionTitle('💡 Respuesta'),
                _buildAnswerSection(),
                const SizedBox(height: 24),
              ],

              // 5. Configuración adicional
              _buildSectionTitle('⚙️ Configuración Adicional'),
              _buildAdditionalConfigSection(),
              const SizedBox(height: 32),

              // 6. Botones de acción
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        border: Border.all(color: Colors.red.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade600),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _errorMessage!,
              style: TextStyle(color: Colors.red.shade800),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.deepPurple,
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Título de la pista *',
                hintText: 'Ej: Encuentra la fuente antigua',
                prefixIcon: Icon(Icons.title),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El título es requerido';
                }
                if (value.trim().length < 3) {
                  return 'El título debe tener al menos 3 caracteres';
                }
                if (value.trim().length > 100) {
                  return 'El título no puede exceder 100 caracteres';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Descripción *',
                hintText: 'Describe la pista o la tarea a realizar',
                prefixIcon: Icon(Icons.description),
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'La descripción es requerida';
                }
                if (value.trim().length < 10) {
                  return 'La descripción debe tener al menos 10 caracteres';
                }
                if (value.trim().length > 500) {
                  return 'La descripción no puede exceder 500 caracteres';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _hintController,
              decoration: const InputDecoration(
                labelText: 'Pista adicional (opcional)',
                hintText: 'Una pista que ayude a los jugadores',
                prefixIcon: Icon(Icons.lightbulb_outline),
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClueTypeSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Selecciona el tipo de pista:',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ClueType.values.map((type) {
                return ChoiceChip(
                  label: Text(_getClueTypeText(type)),
                  selected: _selectedType == type,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedType = type;
                      });
                    }
                  },
                  avatar: Icon(_getClueTypeIcon(type), size: 18),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Text(
              _getClueTypeDescription(_selectedType),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔥 SECCIÓN COLABORATIVA - IMPLEMENTACIÓN COMPLETA Y VISIBLE
  Widget _buildCollaborativeSection() {
    return Card(
      elevation: 2,
      color: _isCollaborative ? Colors.purple.shade50 : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header con switch principal
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _isCollaborative ? Colors.purple.shade100 : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _isCollaborative ? Colors.purple.shade300 : Colors.grey.shade300,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _isCollaborative ? Icons.group : Icons.person,
                    color: _isCollaborative ? Colors.purple.shade700 : Colors.grey.shade600,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pista Colaborativa',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _isCollaborative ? Colors.purple.shade700 : Colors.grey.shade700,
                          ),
                        ),
                        Text(
                          _isCollaborative
                              ? 'Esta pista requiere múltiples jugadores trabajando juntos'
                              : 'Pista individual - un solo jugador puede completarla',
                          style: TextStyle(
                            fontSize: 14,
                            color: _isCollaborative ? Colors.purple.shade600 : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _isCollaborative,
                    onChanged: (value) {
                      setState(() {
                        _isCollaborative = value;
                        print('🔥 Switch colaborativo cambiado a: $_isCollaborative');
                      });
                    },
                    activeColor: Colors.purple.shade600,
                  ),
                ],
              ),
            ),

            // Configuración colaborativa (solo visible cuando está activado)
            if (_isCollaborative) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),

              // Número de jugadores requeridos
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.purple.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.purple.shade200),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.groups, color: Colors.purple),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Jugadores Requeridos',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                'Cantidad de jugadores que deben escanear la pista al mismo tiempo',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 80,
                          child: DropdownButtonFormField<int>(
                            value: _requiredPlayers,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            ),
                            items: List.generate(19, (index) => index + 2)
                                .map((players) => DropdownMenuItem(
                              value: players,
                              child: Text('$players'),
                            ))
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _requiredPlayers = value;
                                  print('🔥 Jugadores requeridos: $_requiredPlayers');
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Tiempo límite colaborativo
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.timer, color: Colors.orange),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Tiempo Límite',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                'Tiempo máximo para que todos los jugadores escaneen',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 100,
                          child: DropdownButtonFormField<int>(
                            value: _collaborativeTimeLimit,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            ),
                            items: [30, 45, 60, 90, 120, 180, 240, 300, 420, 600]
                                .map((seconds) => DropdownMenuItem(
                              value: seconds,
                              child: Text(_formatTimeLimit(seconds)),
                            ))
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _collaborativeTimeLimit = value;
                                  print('🔥 Tiempo límite: $_collaborativeTimeLimit segundos');
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Resumen de configuración colaborativa
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue.shade600),
                        const SizedBox(width: 8),
                        const Text(
                          'Resumen Colaborativo',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Se necesitan $_requiredPlayers jugadores escaneando en ${_formatTimeLimit(_collaborativeTimeLimit)} para descubrir esta pista.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.blue.shade800,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Si no se completa a tiempo, la pista se reinicia y todos deben escanear nuevamente.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade600,
                        fontStyle: FontStyle.italic,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],

            // Información cuando no está activado
            if (!_isCollaborative) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    Icon(Icons.person, color: Colors.grey.shade600),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Activa la opción colaborativa para requerir múltiples jugadores.',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLocationSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Latitud',
                      prefixIcon: Icon(Icons.location_on),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      _latitude = double.tryParse(value);
                    },
                    initialValue: _latitude?.toString(),
                    validator: (value) {
                      if (_selectedType == ClueType.location) {
                        if (value == null || value.isEmpty) {
                          return 'Latitud requerida';
                        }
                        final lat = double.tryParse(value);
                        if (lat == null || lat < -90 || lat > 90) {
                          return 'Latitud inválida';
                        }
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Longitud',
                      prefixIcon: Icon(Icons.location_on),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      _longitude = double.tryParse(value);
                    },
                    initialValue: _longitude?.toString(),
                    validator: (value) {
                      if (_selectedType == ClueType.location) {
                        if (value == null || value.isEmpty) {
                          return 'Longitud requerida';
                        }
                        final lng = double.tryParse(value);
                        if (lng == null || lng < -180 || lng > 180) {
                          return 'Longitud inválida';
                        }
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _rangeController,
              decoration: const InputDecoration(
                labelText: 'Radio de detección (metros)',
                hintText: 'Ej: 50',
                prefixIcon: Icon(Icons.radio_button_unchecked),
                border: OutlineInputBorder(),
                suffixText: 'm',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  final range = double.tryParse(value);
                  if (range == null || range < 1 || range > 1000) {
                    return 'El radio debe estar entre 1 y 1000 metros';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _selectLocationOnMap,
              icon: const Icon(Icons.map),
              label: const Text('Seleccionar en mapa'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: TextFormField(
          controller: _answerController,
          decoration: const InputDecoration(
            labelText: 'Respuesta correcta',
            hintText: 'Respuesta que deben ingresar los jugadores',
            prefixIcon: Icon(Icons.quiz),
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (_selectedType == ClueType.riddle || _selectedType == ClueType.text) {
              if (value == null || value.trim().isEmpty) {
                return 'La respuesta es requerida para este tipo de pista';
              }
            }
            return null;
          },
        ),
      ),
    );
  }

  Widget _buildAdditionalConfigSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _pointsController,
                    decoration: const InputDecoration(
                      labelText: 'Puntos',
                      hintText: 'Ej: 10',
                      prefixIcon: Icon(Icons.star),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value != null && value.isNotEmpty) {
                        final points = int.tryParse(value);
                        if (points == null || points < 1 || points > 100) {
                          return 'Los puntos deben estar entre 1 y 100';
                        }
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _orderController,
                    decoration: const InputDecoration(
                      labelText: 'Orden',
                      hintText: 'Ej: 1',
                      prefixIcon: Icon(Icons.format_list_numbered),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'El orden es requerido';
                      }
                      final order = int.tryParse(value);
                      if (order == null || order < 0) {
                        return 'El orden debe ser mayor o igual a 0';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.cancel),
            label: const Text('Cancelar'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _saveClue,
            icon: const Icon(Icons.save),
            label: Text(widget.clueToEdit != null ? 'Actualizar' : 'Crear Pista'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    );
  }

  // 🔥 MÉTODOS HELPER PARA PISTAS COLABORATIVAS
  String _formatTimeLimit(int seconds) {
    if (seconds < 60) {
      return '${seconds}s';
    } else if (seconds < 3600) {
      final minutes = seconds ~/ 60;
      final remainingSeconds = seconds % 60;
      if (remainingSeconds == 0) {
        return '${minutes}m';
      } else {
        return '${minutes}m ${remainingSeconds}s';
      }
    } else {
      final hours = seconds ~/ 3600;
      final remainingMinutes = (seconds % 3600) ~/ 60;
      if (remainingMinutes == 0) {
        return '${hours}h';
      } else {
        return '${hours}h ${remainingMinutes}m';
      }
    }
  }

  String _getClueTypeText(ClueType type) {
    switch (type) {
      case ClueType.qr:
        return 'Código QR';
      case ClueType.location:
        return 'Ubicación';
      case ClueType.riddle:
        return 'Adivinanza';
      case ClueType.photo:
        return 'Fotografía';
      case ClueType.text:
        return 'Texto';
      case ClueType.multiple_choice:
        return 'Opción múltiple';
    }
  }

  IconData _getClueTypeIcon(ClueType type) {
    switch (type) {
      case ClueType.qr:
        return Icons.qr_code;
      case ClueType.location:
        return Icons.location_on;
      case ClueType.riddle:
        return Icons.quiz;
      case ClueType.photo:
        return Icons.photo_camera;
      case ClueType.text:
        return Icons.text_fields;
      case ClueType.multiple_choice:
        return Icons.radio_button_checked;
    }
  }

  String _getClueTypeDescription(ClueType type) {
    switch (type) {
      case ClueType.qr:
        return 'Los jugadores deben escanear un código QR específico';
      case ClueType.location:
        return 'Los jugadores deben llegar a una ubicación específica';
      case ClueType.riddle:
        return 'Los jugadores deben resolver una adivinanza';
      case ClueType.photo:
        return 'Los jugadores deben tomar una fotografía específica';
      case ClueType.text:
        return 'Los jugadores deben ingresar una respuesta de texto';
      case ClueType.multiple_choice:
        return 'Los jugadores deben elegir entre varias opciones';
    }
  }

  void _selectLocationOnMap() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Función de mapa en desarrollo'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ayuda - Crear Pista'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Tipos de Pistas:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('• QR: Escanear código QR'),
              Text('• Ubicación: Llegar a un lugar específico'),
              Text('• Adivinanza: Resolver una pregunta'),
              Text('• Fotografía: Tomar una foto específica'),
              Text('• Texto: Ingresar respuesta libre'),
              Text('• Opción múltiple: Elegir respuesta'),
              SizedBox(height: 16),
              Text(
                'Pistas Colaborativas:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('Requieren que múltiples jugadores escaneen la misma pista dentro de un tiempo límite.'),
              SizedBox(height: 8),
              Text('Si no se completa a tiempo, la pista se reinicia y todos deben escanear nuevamente.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  // ✅ CORREGIDO: Método _saveClue con token de autenticación
  Future<void> _saveClue() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // ✅ VERIFICAR AUTENTICACIÓN PRIMERO
    final userProvider = context.read<UserProvider>();
    if (!_checkAuthentication(userProvider)) {
      return;
    }

    // 🔥 VALIDACIONES ESPECÍFICAS PARA PISTAS COLABORATIVAS
    if (_isCollaborative) {
      if (_requiredPlayers < 2 || _requiredPlayers > 20) {
        setState(() {
          _errorMessage = 'El número de jugadores requeridos debe estar entre 2 y 20';
        });
        return;
      }

      if (_collaborativeTimeLimit < 30 || _collaborativeTimeLimit > 600) {
        setState(() {
          _errorMessage = 'El tiempo límite debe estar entre 30 segundos y 10 minutos';
        });
        return;
      }
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // 🔥 CREAR REQUEST CON DATOS COLABORATIVOS
      final request = CreateClueRequest.withUniqueId(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        type: _selectedType,
        latitude: _latitude,
        longitude: _longitude,
        answer: _answerController.text.trim().isEmpty ? null : _answerController.text.trim(),
        hint: _hintController.text.trim().isEmpty ? null : _hintController.text.trim(),
        pointsValue: _pointsController.text.isEmpty ? null : int.tryParse(_pointsController.text),
        range: _rangeController.text.isEmpty ? null : double.tryParse(_rangeController.text),
        order: int.tryParse(_orderController.text) ?? 0,
        gameId: widget.gameId,
        // 🔥 INCLUIR CAMPOS COLABORATIVOS
        isCollaborative: _isCollaborative,
        requiredPlayers: _isCollaborative ? _requiredPlayers : null,
        collaborativeTimeLimit: _isCollaborative ? (_collaborativeTimeLimit * 1000) : null,
      );

      print('🔥 Creando pista colaborativa: $_isCollaborative');
      print('🔥 Jugadores requeridos: $_requiredPlayers');
      print('🔥 Tiempo límite: $_collaborativeTimeLimit segundos');
      print('🔑 Usando token: ${userProvider.token!.substring(0, 20)}...');

      // Validar la solicitud
      final validationErrors = request.validate();
      if (validationErrors.isNotEmpty) {
        setState(() {
          _errorMessage = validationErrors.first;
          _isLoading = false;
        });
        return;
      }

      // ✅ AGREGAR TOKEN COMO SEGUNDO PARÁMETRO
      final response = await ClueApiService.createClue(
        request,
        userProvider.token!, // ⭐ TOKEN COMO SEGUNDO PARÁMETRO
      );

      if (response.isSuccess) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.clueToEdit != null
                    ? 'Pista actualizada exitosamente'
                    : _isCollaborative
                    ? 'Pista colaborativa creada exitosamente (${_requiredPlayers} jugadores, ${_collaborativeTimeLimit}s)'
                    : 'Pista individual creada exitosamente',
              ),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop(true);
        }
      } else {
        setState(() {
          _errorMessage = response.message ?? 'Error al guardar la pista';
        });
      }
    } catch (e) {
      setState(() {
        // ✅ MANEJAR ERRORES DE AUTENTICACIÓN ESPECÍFICAMENTE
        if (e.toString().contains('401') || e.toString().contains('Unauthorized')) {
          _errorMessage = 'Sesión expirada. Por favor, inicia sesión nuevamente.';
          print('🔐 Error de autenticación: $e');
        } else {
          _errorMessage = 'Error inesperado: ${e.toString()}';
          print('💥 Error creando pista: $e');
        }
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}