// lib/features/admin/presentation/pages/create_game_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../shared/models/game_models.dart';
import '../../../../shared/models/clue_models.dart';
import '../../../../shared/widgets/unified_clue_dialog.dart';
import '../../../game/presentation/providers/game_provider.dart';
import '../../../auth/presentation/providers/user_provider.dart';
import 'package:latlong2/latlong.dart';
import '../../../../shared/widgets/location_picker_dialog.dart';

class CreateGamePage extends StatefulWidget {
  const CreateGamePage({Key? key}) : super(key: key);

  @override
  State<CreateGamePage> createState() => _CreateGamePageState();
}

class _CreateGamePageState extends State<CreateGamePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

// Configuración del juego
  int _maxPlayers = 8;
  int _revealDelayMinutes = 10;

// Lista de pistas para crear automáticamente
  List<CreateClueRequest> _clues = [];

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear Nuevo Juego'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).primaryColor.withOpacity(0.1),
              Colors.white,
            ],
          ),
        ),
        child: Consumer2<GamesProvider, UserProvider>(
          builder: (context, gameProvider, userProvider, child) {
// Verificar que el usuario esté logueado
            if (userProvider.currentUser == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error, size: 64, color: Colors.red),
                    SizedBox(height: 16),
                    Text('Error: Usuario no logueado'),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text('Volver'),
                    ),
                  ],
                ),
              );
            }

// Escuchar cambios en el estado de creación
            _handleCreateGameState(gameProvider);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildWelcomeCard(),
                    const SizedBox(height: 24),
                    _buildGameInfoCard(),
                    const SizedBox(height: 24),
                    _buildGameSettingsCard(),
                    const SizedBox(height: 24),
                    _buildCluesCard(),
                    const SizedBox(height: 32),
                    _buildCreateButton(gameProvider),
                    const SizedBox(height: 24),
                    _buildInfoCard(),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              Icons.games,
              size: 48,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(height: 12),
            Text(
              '¡Crea tu juego de tesoro!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Configura un emocionante juego de búsqueda del tesoro para tus jugadores',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameInfoCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  'Información del Juego',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
// Nombre del juego
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Nombre del Juego',
                hintText: 'Ej: Tesoro del Parque Central',
                prefixIcon: const Icon(Icons.title),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El nombre es requerido';
                }
                if (value.trim().length < 3) {
                  return 'El nombre debe tener al menos 3 caracteres';
                }
                if (value.trim().length > 100) {
                  return 'El nombre no puede exceder 100 caracteres';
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
                labelText: 'Descripción',
                hintText: 'Describe tu juego, las reglas y qué pueden esperar los jugadores...',
                prefixIcon: const Icon(Icons.description),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
              maxLines: 4,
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
              maxLength: 500,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameSettingsCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.settings,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  'Configuración del Juego',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
// Número máximo de jugadores
            Row(
              children: [
                const Icon(Icons.people, color: Colors.blue),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Jugadores máximos: $_maxPlayers',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        'Entre 2 y 20 jugadores',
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
              value: _maxPlayers.toDouble(),
              min: 2,
              max: 20,
              divisions: 18,
              label: '$_maxPlayers jugadores',
              onChanged: (value) {
                setState(() {
                  _maxPlayers = value.round();
                });
              },
            ),
            const SizedBox(height: 20),
// Tiempo de revelación de pistas
            Row(
              children: [
                const Icon(Icons.timer, color: Colors.orange),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Revelación de pistas: $_revealDelayMinutes min',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        'Tiempo entre revelación de pistas',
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
              value: _revealDelayMinutes.toDouble(),
              min: 1,
              max: 30,
              divisions: 29,
              label: '$_revealDelayMinutes minutos',
              onChanged: (value) {
                setState(() {
                  _revealDelayMinutes = value.round();
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCluesCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.psychology,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pistas del Juegoss',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _addClue,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Agregar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_clues.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.amber[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.amber[700]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sin pistas agregadas',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.amber[700],
                            ),
                          ),
                          Text(
                            'Puedes agregar pistas ahora o después de crear el juego. Cada pista puede tener una ubicación específica en el mapa y generará automáticamente un código QR único.',
                            style: TextStyle(color: Colors.amber[700]),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green[700]),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_clues.length} pista${_clues.length == 1 ? '' : 's'} agregada${_clues.length == 1 ? '' : 's'}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green[700],
                                ),
                              ),
                              Text(
                                '${_clues.where((c) => c.latitude != null && c.longitude != null).length} con ubicación en el mapa',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.green[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _clues.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final clue = _clues[index];
                      final hasLocation = clue.latitude != null && clue.longitude != null;

                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: Theme.of(context).primaryColor,
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              clue.title,
                                              style: const TextStyle(fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: _getClueTypeColor(clue.type),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  _getClueTypeIcon(clue.type),
                                                  size: 12,
                                                  color: Colors.white,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  _getClueTypeLabel(clue.type),
                                                  style: const TextStyle(
                                                    fontSize: 10,
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        clue.description,
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 12,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Icon(Icons.stars, size: 14, color: Colors.amber[700]),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${clue.pointsValue ?? 0} puntos',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.amber[700],
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          if (hasLocation) ...[
                                            Icon(Icons.location_on, size: 14, color: Colors.green[700]),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Con ubicación',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.green[700],
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ] else ...[
                                            Icon(Icons.location_off, size: 14, color: Colors.grey[500]),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Sin ubicación',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[500],
                                              ),
                                            ),
                                          ],
                                          if (clue.range != null) ...[
                                            const SizedBox(width: 16),
                                            Icon(Icons.social_distance, size: 14, color: Colors.blue[700]),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${clue.range}m',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.blue[700],
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _clues.removeAt(index);
                                    });
                                  },
                                  icon: const Icon(Icons.delete_outline),
                                  color: Colors.red[400],
                                  tooltip: 'Eliminar pista',
                                ),
                              ],
                            ),
// Mostrar ID de la pista para QR
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.purple[50],
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: Colors.purple[200]!),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.qr_code, size: 16, color: Colors.purple[700]),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'ID para QR:',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.purple[700],
                                          ),
                                        ),
                                        Text(
                                          clue.idPista,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.purple[700],
                                            fontFamily: 'monospace',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => _copyClueId(clue.idPista),
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.purple[100],
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Icon(
                                        Icons.copy,
                                        size: 14,
                                        color: Colors.purple[700],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
// Mostrar coordenadas si existen
                            if (hasLocation) ...[
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.green[50],
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: Colors.green[200]!),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.place, size: 16, color: Colors.green[700]),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Lat: ${clue.latitude!.toStringAsFixed(6)}, Lng: ${clue.longitude!.toStringAsFixed(6)}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.green[700],
                                          fontFamily: 'monospace',
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () => _showLocationOnMap(clue),
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: Colors.green[100],
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Icon(
                                          Icons.map,
                                          size: 14,
                                          color: Colors.green[700],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

// Métodos helper para los tipos de pistas
  Color _getClueTypeColor(ClueType type) {
    switch (type) {
      case ClueType.qr:
        return Colors.purple;
      case ClueType.location:
        return Colors.green;
      case ClueType.riddle:
        return Colors.orange;
      case ClueType.photo:
        return Colors.blue;
      case ClueType.text:
        return Colors.teal;
      case ClueType.multiple_choice:
        return Colors.indigo;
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

  String _getClueTypeLabel(ClueType type) {
    switch (type) {
      case ClueType.qr:
        return 'QR';
      case ClueType.location:
        return 'LOC';
      case ClueType.riddle:
        return 'ADV';
      case ClueType.photo:
        return 'FOTO';
      case ClueType.text:
        return 'TXT';
      case ClueType.multiple_choice:
        return 'MC';
    }
  }

// Método para copiar ID de pista al portapapeles
  void _copyClueId(String clueId) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.copy, color: Colors.white, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text('ID copiado: $clueId'),
            ),
          ],
        ),
        backgroundColor: Colors.purple,
        duration: const Duration(seconds: 2),
      ),
    );
  }

// Método para mostrar ubicación en mapa (preview)
  void _showLocationOnMap(CreateClueRequest clue) {
    if (clue.latitude == null || clue.longitude == null) return;

    showDialog(
      context: context,
      builder: (context) => LocationPickerDialog(
        initialLocation: LatLng(clue.latitude!, clue.longitude!),
        title: 'Ubicación de "${clue.title}"',
      ),
    );
  }

  Widget _buildCreateButton(GamesProvider gameProvider) {
    final isLoading = gameProvider.isLoading;

    return ElevatedButton(
      onPressed: isLoading ? null : _createGame,
      style: ElevatedButton.styleFrom(
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 2,
      ),
      child: isLoading
          ? Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Creando Juego...',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      )
          : Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.add_circle, size: 24),
          const SizedBox(width: 8),
          Text(
            'Crear Juego${_clues.isNotEmpty ? ' con ${_clues.length} Pista${_clues.length == 1 ? '' : 's'}' : ''}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb_outline, color: Colors.blue[700]),
                const SizedBox(width: 8),
                Text(
                  'Consejo',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.blue[700],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Las pistas que agregues ahora se crearán automáticamente con códigos QR únicos basados en su ID. También podrás agregar más pistas después de crear el juego.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.blue[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

// Método para agregar pista
  void _addClue() {
    showDialog(
      context: context,
      builder: (context) => _ClueDialog(
        onSave: (clue) {
          setState(() {
            _clues.add(clue);
          });
        },
      ),
    );
  }

  void _createGame() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final gameProvider = Provider.of<GamesProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    final currentUser = userProvider.currentUser;
    if (currentUser == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error: No hay usuario logueado'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    print('🎮 Creando juego con usuario: ${currentUser.name} (${currentUser.id})');

    try {
// Actualizar el orden de las pistas antes de enviar
      final cluesWithOrder = _clues.asMap().entries.map((entry) {
        final index = entry.key;
        final clue = entry.value;

// Crear una nueva instancia con el orden correcto y todos los campos
        return CreateClueRequest(
          title: clue.title,
          description: clue.description,
          idPista: clue.idPista,
          type: clue.type,
          answer: clue.answer,
          pointsValue: clue.pointsValue,
          order: index,
          latitude: clue.latitude,
          longitude: clue.longitude,
          range: clue.range,
          imageUrl: clue.imageUrl,
          content: clue.content,
          hints: clue.hints,
          timeLimit: clue.timeLimit,
          isCollaborative: clue.isCollaborative,
          requiredPlayers: clue.requiredPlayers,
          collaborativeTimeLimit: clue.collaborativeTimeLimit,
        );
      }).toList();

// Crear el juego con las pistas incluidas
      final request = CreateGameRequest(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        adminId: currentUser.id,
        maxPlayers: _maxPlayers,
        revealDelayMs: _revealDelayMinutes * 60 * 1000,
        clues: cluesWithOrder.isNotEmpty ? cluesWithOrder : null,
      );

      print('🧩 Enviando ${cluesWithOrder.length} pistas al backend:');
      for (int i = 0; i < cluesWithOrder.length; i++) {
        final clue = cluesWithOrder[i];
        final hasLocation = clue.latitude != null && clue.longitude != null;
        print('  Pista ${i + 1}: ${clue.title} (${clue.pointsValue} pts, orden: ${clue.order})');
        print('    🆔 ID Pista: ${clue.idPista}');
        if (hasLocation) {
          print('    📍 Ubicación: Lat ${clue.latitude}, Lng ${clue.longitude}');
          print('    📏 Rango: ${clue.range}m');
        } else {
          print('    📍 Sin ubicación');
        }
      }

// Crear el juego
      final result = await gameProvider.createGame(request);

      print('🎮 Resultado de creación: $result');

      if (!mounted) return;

// Verificar el resultado
      if (result == true || (result != null && result != false)) {
        final cluesWithLocationCount = cluesWithOrder.where((c) => c.latitude != null && c.longitude != null).length;
        print('🎮 Juego creado exitosamente con ${cluesWithOrder.length} pistas (${cluesWithLocationCount} con ubicación)');

// Mostrar éxito y navegar
        _showSuccessAndNavigateBack();
      } else {
// Si hay error en el provider, se maneja en _handleCreateGameState
        if (!gameProvider.hasError) {
          _showErrorMessage('Error desconocido al crear el juego');
        }
      }
    } catch (e) {
      print('❌ Error en _createGame: $e');
      if (mounted) {
        _showErrorMessage('Error inesperado: ${e.toString()}');
      }
    }
  }

// Método para mostrar éxito con información de ubicaciones
  void _showSuccessAndNavigateBack() {
    final cluesWithLocation = _clues.where((c) => c.latitude != null && c.longitude != null).length;
    String message = 'Juego creado exitosamente';

    if (_clues.isNotEmpty) {
      message += ' con ${_clues.length} pista${_clues.length == 1 ? '' : 's'}';
      if (cluesWithLocation > 0) {
        message += ' (${cluesWithLocation} con ubicación)';
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text(message),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );

// Navegar de vuelta
    Navigator.of(context).pop();
  }

// Método para mostrar errores
  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Cerrar',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

// Solo observar errores
  void _handleCreateGameState(GamesProvider gamesProvider) {
    if (gamesProvider.hasError) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _showErrorMessage(gamesProvider.errorMessage ?? 'Error al crear el juego');
          gamesProvider.clearError();
        }
      });
    }
  }
}

class _ClueDialog extends StatefulWidget {
  final Function(CreateClueRequest) onSave;

  const _ClueDialog({required this.onSave});

  @override
  _ClueDialogState createState() => _ClueDialogState();
}

class _ClueDialogState extends State<_ClueDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _hintController = TextEditingController();
  final _pointsController = TextEditingController(text: '10');
  final _rangeController = TextEditingController(text: '50');
  final _requiredPlayersController = TextEditingController(text: '2');
  final _collaborativeTimeLimitController = TextEditingController(text: '30');

  ClueType _selectedClueType = ClueType.qr;
  LatLng? _selectedLocation;
  String? _generatedClueId;
  bool _isCollaborative = false;
  String? _errorMessage;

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
    _pointsController.dispose();
    _rangeController.dispose();
    _requiredPlayersController.dispose();
    _collaborativeTimeLimitController.dispose();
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
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
// Mostrar error si existe
                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red[700]),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(color: Colors.red[700]),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
// Mostrar ID único generado
                Container(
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
                ),
                const SizedBox(height: 16),
// Título
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Título de la pista *',
                    hintText: 'Ej: Encuentra el árbol centenario',
                    prefixIcon: Icon(Icons.title),
                  ),
                  validator: (value) {
                    if (value?.trim().isEmpty == true) return 'Requerido';
                    if (value!.trim().length < 3) return 'Mínimo 3 caracteres';
                    return null;
                  },
                  maxLength: 100,
                ),
                const SizedBox(height: 16),
// Descripción
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Descripción *',
                    hintText: 'Describe qué deben encontrar los jugadores...',
                    prefixIcon: Icon(Icons.description),
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value?.trim().isEmpty == true) return 'Requerido';
                    if (value!.trim().length < 10) return 'Mínimo 10 caracteres';
                    return null;
                  },
                  maxLength: 300,
                ),
                const SizedBox(height: 16),
// Tipo de pista
                DropdownButtonFormField<ClueType>(
                  value: _selectedClueType,
                  decoration: const InputDecoration(
                    labelText: 'Tipo de Pista',
                    prefixIcon: Icon(Icons.category),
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
                ),
                const SizedBox(height: 16),
// Switch para pista colaborativa
                SwitchListTile(
                  title: Text(
                    'Pista Colaborativa',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  subtitle: const Text(
                    'Requiere que varios jugadores escaneen el QR para desbloquearla',
                    style: TextStyle(fontSize: 12),
                  ),
                  value: _isCollaborative,
                  onChanged: (value) {
                    setState(() {
                      _isCollaborative = value;
                    });
                  },
                  activeColor: Theme.of(context).primaryColor,
                ),
                const SizedBox(height: 16),
// Campos para pistas colaborativas
                if (_isCollaborative) ...[
// Número de jugadores requeridos
                  TextFormField(
                    controller: _requiredPlayersController,
                    decoration: const InputDecoration(
                      labelText: 'Jugadores Requeridos *',
                      hintText: 'Ej: 2',
                      prefixIcon: Icon(Icons.group),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      final players = int.tryParse(value ?? '');
                      if (players == null || players < 2) return 'Mínimo 2 jugadores';
                      if (players > 20) return 'Máximo 20 jugadores';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
// Tiempo límite para escanear
                  TextFormField(
                    controller: _collaborativeTimeLimitController,
                    decoration: const InputDecoration(
                      labelText: 'Tiempo Límite (segundos) *',
                      hintText: 'Ej: 30',
                      prefixIcon: Icon(Icons.timer),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      final time = int.tryParse(value ?? '');
                      if (time == null || time < 30) return 'Mínimo 30 segundos';
                      if (time > 600) return 'Máximo 600 segundos';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                ],
// Selector de ubicación
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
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
                                    _rangeController.clear();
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
                ),
                const SizedBox(height: 16),
// Rango (metros)
                if (_selectedLocation != null)
                  TextFormField(
                    controller: _rangeController,
                    decoration: const InputDecoration(
                      labelText: 'Rango (metros) *',
                      hintText: 'Ej: 50',
                      prefixIcon: Icon(Icons.social_distance),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      final range = double.tryParse(value ?? '');
                      if (range == null || range < 1) return 'Mínimo 1 metro';
                      if (range > 50) return 'Máximo 50 metros';
                      return null;
                    },
                  ),
                const SizedBox(height: 16),
// Pista adicional
                TextFormField(
                  controller: _hintController,
                  decoration: const InputDecoration(
                    labelText: 'Pista adicional (opcional)',
                    hintText: 'Una ayuda extra si se necesita...',
                    prefixIcon: Icon(Icons.help_outline),
                  ),
                  maxLines: 2,
                  maxLength: 200,
                ),
                const SizedBox(height: 16),
// Puntos
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _pointsController,
                        decoration: const InputDecoration(
                          labelText: 'Puntos',
                          prefixIcon: Icon(Icons.stars),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          final points = int.tryParse(value ?? '');
                          if (points == null || points < 1) return 'Mínimo 1 punto';
                          if (points > 100) return 'Máximo 100 puntos';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.amber[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.qr_code, color: Colors.amber[700]),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
// Información sobre QR
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue[700], size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Se generará automáticamente un código QR único basado en el ID de la pista${_selectedLocation != null ? ' en la ubicación seleccionada' : ''}',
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
          child: const Text('Agregar Pistass'),
        ),
      ],
    );
  }

// Método para abrir el selector de ubicación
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
    setState(() {
      _errorMessage = null;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

// Validaciones específicas para pistas colaborativas
    if (_isCollaborative) {
      final requiredPlayers = int.tryParse(_requiredPlayersController.text);
      final collaborativeTimeLimit = int.tryParse(_collaborativeTimeLimitController.text);
      if (requiredPlayers == null || requiredPlayers < 2 || requiredPlayers > 20) {
        setState(() {
          _errorMessage = 'El número de jugadores requeridos debe estar entre 2 y 20';
        });
        return;
      }
      if (collaborativeTimeLimit == null || collaborativeTimeLimit < 30 || collaborativeTimeLimit > 600) {
        setState(() {
          _errorMessage = 'El tiempo límite debe estar entre 30 segundos y 10 minutos';
        });
        return;
      }
    }

// Validar ubicación si es requerida
    if (_selectedClueType == ClueType.location && _selectedLocation == null) {
      setState(() {
        _errorMessage = 'Por favor selecciona una ubicación en el mapa';
      });
      return;
    }

// Obtener el número de pistas existentes para asignar el orden correcto
    final parentState = context.findAncestorStateOfType<_CreateGamePageState>();
    final currentCluesCount = parentState?._clues.length ?? 0;

// Crear CreateClueRequest con idPista único, rango y campos colaborativos
    final clue = CreateClueRequest(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      idPista: _generatedClueId!,
      type: _selectedClueType,
      answer: _selectedClueType == ClueType.qr ? _generatedClueId : (_hintController.text.trim().isEmpty ? null : _hintController.text.trim()),
      pointsValue: int.parse(_pointsController.text),
      order: currentCluesCount,
      qrCode: _selectedClueType == ClueType.qr ? _generatedClueId : null,
      latitude: _selectedLocation?.latitude,
      longitude: _selectedLocation?.longitude,
      range: _rangeController.text.isNotEmpty ? double.parse(_rangeController.text) : null,
      isCollaborative: _isCollaborative,
      requiredPlayers: _isCollaborative ? int.parse(_requiredPlayersController.text) : null,
      collaborativeTimeLimit: _isCollaborative ? int.parse(_collaborativeTimeLimitController.text) * 1000 : null,
    );

// Validar la solicitud
    final validationErrors = clue.validate();
    if (validationErrors.isNotEmpty) {
      setState(() {
        _errorMessage = validationErrors.first;
      });
      return;
    }

    widget.onSave(clue);
    Navigator.of(context).pop();
  }
}