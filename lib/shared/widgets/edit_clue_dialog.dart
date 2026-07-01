// archivo: lib/shared/widgets/edit_clue_dialog.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/clue_models.dart';
import '../services/clue_api_service.dart';
import '../../core/constants/app_constants.dart';
import '../../features/auth/presentation/providers/user_provider.dart';
import 'package:provider/provider.dart';

class EditClueDialog extends StatefulWidget {
  final Clue clue;
  final String gameId;
  final Function(Clue) onClueUpdated;

  const EditClueDialog({
    super.key,
    required this.clue,
    required this.gameId,
    required this.onClueUpdated,
  });

  @override
  State<EditClueDialog> createState() => _EditClueDialogState();
}

class _EditClueDialogState extends State<EditClueDialog> {
  final _formKey = GlobalKey<FormState>();

  // Controladores
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _latitudeController;
  late TextEditingController _longitudeController;
  late TextEditingController _imageUrlController;

  // Estados
  bool _isUpdating = false;
  bool _isLoadingLocation = false;
  String? _locationError;
  DateTime? _lastLocationCaptured;
  bool _hasUnsavedChanges = false;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _addChangeListeners();
  }

  void _initializeControllers() {
    _titleController = TextEditingController(text: widget.clue.title);
    _descriptionController = TextEditingController(text: widget.clue.description);

    // DEBUG DETALLADO: Verificar el objeto location
    print('🔍 DEBUG DETALLADO - ClueLocation:');
    print('  - location es null: ${widget.clue.location == null}');
    print('  - location runtimeType: ${widget.clue.location.runtimeType}');

    if (widget.clue.location != null) {
      try {
        final lat = widget.clue.location!.latitude;
        final lng = widget.clue.location!.longitude;
        print('  - location.latitude: $lat (${lat.runtimeType})');
        print('  - location.longitude: $lng (${lng.runtimeType})');
        print('  - location.range: ${widget.clue.location!.range}');
      } catch (e) {
        print('  - ERROR accediendo a propiedades de location: $e');
      }
    }

    // CORREGIDO: Priorizar el objeto location que es donde están las coordenadas
    double? lat;
    double? lng;

    if (widget.clue.location != null) {
      try {
        lat = widget.clue.location!.latitude;
        lng = widget.clue.location!.longitude;
        print('✅ Coordenadas extraídas desde ClueLocation: $lat, $lng');
      } catch (e) {
        print('❌ ERROR extrayendo coordenadas desde ClueLocation: $e');
      }
    } else if (widget.clue.latitude != null && widget.clue.longitude != null) {
      lat = widget.clue.latitude;
      lng = widget.clue.longitude;
      print('✅ Coordenadas cargadas desde campos directos: $lat, $lng');
    } else {
      print('❌ No se encontraron coordenadas en la pista');
    }

    final latText = lat != null ? lat.toStringAsFixed(7) : '';
    final lngText = lng != null ? lng.toStringAsFixed(7) : '';

    _latitudeController = TextEditingController(text: latText);
    _longitudeController = TextEditingController(text: lngText);
    _imageUrlController = TextEditingController(text: widget.clue.imageUrl ?? '');

    print('📝 Controladores inicializados con:');
    print('  - Latitud: "$latText" (length: ${latText.length})');
    print('  - Longitud: "$lngText" (length: ${lngText.length})');
    print('  - Controller latitude text: "${_latitudeController.text}"');
    print('  - Controller longitude text: "${_longitudeController.text}"');
  }

  void _addChangeListeners() {
    _titleController.addListener(_markAsChanged);
    _descriptionController.addListener(_markAsChanged);
    _latitudeController.addListener(_markAsChanged);
    _longitudeController.addListener(_markAsChanged);
    _imageUrlController.addListener(_markAsChanged);
  }

  void _markAsChanged() {
    if (!_hasUnsavedChanges) {
      setState(() {
        _hasUnsavedChanges = true;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
      _locationError = null;
    });

    try {
      // Verificar y solicitar permisos
      final permission = await Permission.location.status;
      if (permission.isDenied) {
        final result = await Permission.location.request();
        if (result.isDenied) {
          throw 'Permisos de ubicación denegados';
        }
      }

      if (permission.isPermanentlyDenied) {
        throw 'Permisos de ubicación denegados permanentemente. Ve a configuración para habilitarlos.';
      }

      // Verificar si el servicio de ubicación está habilitado
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw 'Servicio de ubicación deshabilitado. Habilítalo en configuración.';
      }

      // Obtener ubicación actual con alta precisión
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 30),
      );

      // Actualizar campos del formulario
      setState(() {
        _latitudeController.text = position.latitude.toStringAsFixed(7);
        _longitudeController.text = position.longitude.toStringAsFixed(7);
        _lastLocationCaptured = DateTime.now();
        _hasUnsavedChanges = true;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Ubicación capturada: ${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}',
                  ),
                ),
              ],
            ),
            backgroundColor: AppConstants.successColor,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _locationError = e.toString();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text('Error: $e')),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Configuración',
              textColor: Colors.white,
              onPressed: () => openAppSettings(),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
        });
      }
    }
  }

  Future<void> _updateClue() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!_hasUnsavedChanges) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No hay cambios para guardar'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isUpdating = true;
    });

    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);

      // Crear request solo con campos modificados
      final request = UpdateClueRequest(
        title: _titleController.text.trim() != widget.clue.title
            ? _titleController.text.trim()
            : null,
        description: _descriptionController.text.trim() != widget.clue.description
            ? _descriptionController.text.trim()
            : null,
        latitude: _hasLocationChanged() ? _parseLatitude() : null,
        longitude: _hasLocationChanged() ? _parseLongitude() : null,
        imageUrl: _imageUrlController.text.trim() != (widget.clue.imageUrl ?? '')
            ? (_imageUrlController.text.trim().isEmpty ? null : _imageUrlController.text.trim())
            : null,
      );

      // Validar request
      if (!request.isValid) {
        _showValidationErrors(request.validationErrors);
        return;
      }

      // Enviar actualización
      final response = await ClueApiService.updateClue(
        widget.gameId,
        widget.clue.id!,
        request,
        userProvider.token!,
      );

      if (response.success && response.data != null) {
        final updateResponse = response.data!;

        if (mounted) {
          Navigator.of(context).pop();
          widget.onClueUpdated(updateResponse.clue);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('Pista actualizada: ${updateResponse.updatedFieldsText}'),
                  ),
                ],
              ),
              backgroundColor: AppConstants.successColor,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${response.message}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error de conexión: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  bool _hasLocationChanged() {
    final currentLat = _parseLatitude();
    final currentLng = _parseLongitude();

    // CORREGIDO: Obtener coordenadas originales prioritariamente desde ClueLocation
    double? originalLat;
    double? originalLng;

    if (widget.clue.location != null) {
      originalLat = widget.clue.location!.latitude;
      originalLng = widget.clue.location!.longitude;
    } else if (widget.clue.latitude != null && widget.clue.longitude != null) {
      originalLat = widget.clue.latitude;
      originalLng = widget.clue.longitude;
    }

    if (currentLat == null || currentLng == null) {
      return originalLat != null || originalLng != null;
    }

    return currentLat != originalLat || currentLng != originalLng;
  }

  double? _parseLatitude() {
    final text = _latitudeController.text.trim();
    if (text.isEmpty) return null;
    return double.tryParse(text);
  }

  double? _parseLongitude() {
    final text = _longitudeController.text.trim();
    if (text.isEmpty) return null;
    return double.tryParse(text);
  }

  void _showValidationErrors(List<String> errors) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Errores de Validación'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: errors.map((error) =>
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.error, size: 16, color: Colors.red),
                    const SizedBox(width: 8),
                    Expanded(child: Text(error)),
                  ],
                ),
              ),
          ).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<bool> _onWillPop() async {
    if (!_hasUnsavedChanges) return true;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cambios sin guardar'),
        content: const Text('¿Estás seguro de que quieres salir sin guardar los cambios?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Salir sin guardar'),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          height: MediaQuery.of(context).size.height * 0.8,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Icon(Icons.edit, color: AppConstants.primaryColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Editar Pista: ${widget.clue.title}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (_hasUnsavedChanges)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.orange[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Sin guardar',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.orange[700],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _hasUnsavedChanges ? () => _onWillPop().then((exit) {
                      if (exit) Navigator.pop(context);
                    }) : () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Form
              Expanded(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Título
                        TextFormField(
                          controller: _titleController,
                          decoration: const InputDecoration(
                            labelText: 'Título de la pista',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.title),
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

                        // Descripción
                        TextFormField(
                          controller: _descriptionController,
                          decoration: const InputDecoration(
                            labelText: 'Descripción',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.description),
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

                        // Sección de Ubicación
                        Text(
                          'Ubicación',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Campos de coordenadas (SOLO LECTURA)
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _latitudeController,
                                readOnly: true, // Solo lectura
                                decoration: const InputDecoration(
                                  labelText: 'Latitud',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.place),
                                  fillColor: Color(0xFFF5F5F5), // Color gris claro constante
                                  filled: true,
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Latitud requerida';
                                  }
                                  final lat = double.tryParse(value.trim());
                                  if (lat == null) {
                                    return 'Latitud inválida';
                                  }
                                  if (lat < -90 || lat > 90) {
                                    return 'Latitud debe estar entre -90 y 90';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _longitudeController,
                                readOnly: true, // Solo lectura
                                decoration: const InputDecoration(
                                  labelText: 'Longitud',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.place),
                                  fillColor: Color(0xFFF5F5F5), // Color gris claro constante
                                  filled: true,
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Longitud requerida';
                                  }
                                  final lng = double.tryParse(value.trim());
                                  if (lng == null) {
                                    return 'Longitud inválida';
                                  }
                                  if (lng < -180 || lng > 180) {
                                    return 'Longitud debe estar entre -180 y 180';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Botón GPS y estado
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _isLoadingLocation ? null : _getCurrentLocation,
                                icon: _isLoadingLocation
                                    ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                                    : const Icon(Icons.my_location),
                                label: Text(_isLoadingLocation
                                    ? 'Obteniendo ubicación...'
                                    : 'Usar Ubicación Actual'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppConstants.accentColor,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),

                        // Información de última captura
                        if (_lastLocationCaptured != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.green[50],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.green[200]!),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.check_circle, size: 16, color: Colors.green[700]),
                                const SizedBox(width: 8),
                                Text(
                                  'Ubicación capturada: ${_formatDateTime(_lastLocationCaptured!)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.green[700],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 16),

                        // URL de imagen
                        TextFormField(
                          controller: _imageUrlController,
                          decoration: const InputDecoration(
                            labelText: 'URL de imagen (opcional)',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.image),
                          ),
                          validator: (value) {
                            if (value != null && value.trim().isNotEmpty) {
                              try {
                                Uri.parse(value.trim());
                              } catch (e) {
                                return 'URL de imagen inválida';
                              }
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Botones de acción
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isUpdating ? null : () => _onWillPop().then((exit) {
                        if (exit) Navigator.pop(context);
                      }),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isUpdating ? null : _updateClue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConstants.primaryColor,
                        foregroundColor: Colors.white,
                      ),
                      child: _isUpdating
                          ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                          SizedBox(width: 8),
                          Text('Guardando...'),
                        ],
                      )
                          : const Text('Guardar Cambios'),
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

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}:${dateTime.second.toString().padLeft(2, '0')}';
  }
}