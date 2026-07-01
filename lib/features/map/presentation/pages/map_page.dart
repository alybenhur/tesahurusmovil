import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/models/clue_models.dart';
import '../../../../shared/models/game_models.dart';
import '../../../auth/presentation/providers/user_provider.dart';
import '../../../game/presentation/providers/game_provider.dart'; // Asegúrate de que esta ruta sea correcta

class MapPage extends StatelessWidget {
  const MapPage({super.key});

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.watch<GameProvider>();
    final gamesProvider = context.watch<GamesProvider>(); // Agregado para acceder a las pistas
    final currentGame = gameProvider.game;
    final userProvider = context.watch<UserProvider>();
    final currentUser = userProvider.currentUser;

    // Obtener pistas visibles del juego actual
    final visibleClues = _getVisibleClues(currentGame, gamesProvider, currentUser?.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(currentGame != null ? 'Mapa - ${currentGame.name}' : 'Mapa de Montería'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Centrando en tu ubicación...'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
          if (currentGame != null)
            IconButton(
              icon: const Icon(Icons.info),
              onPressed: () => _showGameInfo(context, currentGame),
            ),
        ],
      ),
      body: Stack(
        children: [
          // Mapa principal
          FlutterMap(
            options: MapOptions(
              initialCenter: AppConstants.monteriaCenter,
              initialZoom: 15.0,
              minZoom: 10.0,
              maxZoom: 18.0,
              // Limitar el área visible a Montería
              cameraConstraint: CameraConstraint.contain(
                bounds: LatLngBounds(
                  AppConstants.southWestBound,
                  AppConstants.northEastBound,
                ),
              ),
            ),
            children: [
              // Capa de mapa base
              TileLayer(
                urlTemplate: AppConstants.mapTileUrl,
                userAgentPackageName: 'com.example.treasure_hunt_monteria',
              ),

              // Marcadores de pistas del juego actual
              if (currentGame != null) ...[
                MarkerLayer(
                  markers: visibleClues.map((clue) {
                    Color markerColor;
                    IconData markerIcon;

                    switch (clue.status) {
                      case ClueStatus.hidden:
                        if (clue.order == 1) {
                          markerColor = AppConstants.primaryColor;
                          markerIcon = Icons.play_circle;
                        } else {
                          markerColor = Colors.grey;
                          markerIcon = Icons.help;
                        }
                        break;
                      case ClueStatus.discovered:
                        markerColor = AppConstants.secondaryColor;
                        markerIcon = Icons.search;
                        break;
                      case ClueStatus.revealed:
                        markerColor = AppConstants.successColor;
                        markerIcon = Icons.visibility;
                        break;
                      default:
                        markerColor = Colors.grey;
                        markerIcon = Icons.help;
                        break;
                    }

                    return Marker(
                      point: _getClueLatLng(clue),
                      child: GestureDetector(
                        onTap: () => _showClueInfo(context, clue),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: markerColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Stack(
                            children: [
                              Center(
                                child: Icon(
                                  markerIcon,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              Positioned(
                                top: 0,
                                right: 0,
                                child: Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: markerColor, width: 1),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${clue.order}',
                                      style: TextStyle(
                                        color: markerColor,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                // Círculos de geofencing para pistas visibles
                CircleLayer(
                  circles: visibleClues.where((clue) =>
                  clue.status != ClueStatus.hidden || clue.order == 1
                  ).map((clue) {
                    return CircleMarker(
                      point: _getClueLatLng(clue),
                      radius: clue.radius ?? 50.0,
                      useRadiusInMeter: true,
                      color: _getClueColor(clue).withOpacity(0.1),
                      borderColor: _getClueColor(clue).withOpacity(0.5),
                      borderStrokeWidth: 2,
                    );
                  }).toList(),
                ),
              ] else ...[
                // Marcadores por defecto cuando no hay juego activo
                MarkerLayer(
                  markers: [
                    // Centro de Montería
                    Marker(
                      point: AppConstants.monteriaCenter,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppConstants.primaryColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.location_city,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),

                    // Marcadores de lugares de interés
                    Marker(
                      point: const LatLng(8.7594, -75.8834), // Plaza de la Catedral
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppConstants.secondaryColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.church,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),

                    Marker(
                      point: const LatLng(8.7554, -75.8794), // Ronda del Sinú
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppConstants.accentColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.water,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),

          // Panel de información del juego actual
          if (currentGame != null)
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppConstants.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.games,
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
                            currentGame.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '${visibleClues.length} pistas visibles',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "legend",
            onPressed: () => _showMapLegend(context, currentGame),
            backgroundColor: AppConstants.primaryColor,
            child: const Icon(Icons.info, color: Colors.white),
          ),
          const SizedBox(height: 8),
          if (currentGame != null)
            FloatingActionButton(
              heroTag: "scanner",
              onPressed: () => Navigator.pushNamed(context, '/qr-scanner'),
              backgroundColor: AppConstants.secondaryColor,
              child: const Icon(Icons.qr_code_scanner, color: Colors.white),
            ),
        ],
      ),
    );
  }

  // Helper para obtener pistas visibles según el juego y usuario
  List<Clue> _getVisibleClues(Game? game, GamesProvider gamesProvider, String? userId) {
    if (game == null || game.id == null) return [];

    // Obtener las pistas del juego desde GamesProvider
    final gameClues = gamesProvider.getCluesForGame(game.id!);

    // Filtrar pistas que deberían ser visibles para el usuario
    return gameClues.where((clue) {
      // La primera pista siempre es visible
      if (clue.order == 1) return true;

      // Pistas descubiertas o reveladas son visibles
      if (clue.status == ClueStatus.discovered || clue.status == ClueStatus.revealed) {
        return true;
      }

      // Pistas activas son visibles
      if (clue.status == ClueStatus.active) {
        return true;
      }

      return false;
    }).toList();
  }

  // Helper para obtener coordenadas de una pista
  LatLng _getClueLatLng(Clue clue) {
    if (clue.location != null) {
      return LatLng(clue.location!.latitude, clue.location!.longitude);
    } else if (clue.latitude != null && clue.longitude != null) {
      return LatLng(clue.latitude!, clue.longitude!);
    } else {
      // Fallback al centro de Montería
      return AppConstants.monteriaCenter;
    }
  }

  Color _getClueColor(Clue clue) {
    switch (clue.status) {
      case ClueStatus.hidden:
        return clue.order == 1 ? AppConstants.primaryColor : Colors.grey;
      case ClueStatus.discovered:
        return AppConstants.secondaryColor;
      case ClueStatus.revealed:
        return AppConstants.successColor;
      case ClueStatus.active:
        return AppConstants.primaryColor;
      default:
        return Colors.grey;
    }
  }

  void _showClueInfo(BuildContext context, Clue clue) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _getClueColor(clue).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${clue.order}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _getClueColor(clue),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    clue.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Descripción:',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(clue.description),
            const SizedBox(height: 8),
            if (clue.status != ClueStatus.hidden || clue.order == 1) ...[
              if (clue.hint != null && clue.hint!.isNotEmpty) ...[
                Text(
                  'Pista:',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(clue.hint!),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/qr-scanner');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Escanear QR'),
                ),
              ),
            ] else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Esta pista aún no está disponible. Completa las pistas anteriores primero.',
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showMapLegend(BuildContext context, Game? currentGame) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leyenda del Mapa'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (currentGame != null) ...[
              _buildLegendItem(
                Icons.play_circle,
                'Pista actual disponible',
                AppConstants.primaryColor,
              ),
              _buildLegendItem(
                Icons.search,
                'Pista descubierta por alguien',
                AppConstants.secondaryColor,
              ),
              _buildLegendItem(
                Icons.visibility,
                'Pista revelada para todos',
                AppConstants.successColor,
              ),
              _buildLegendItem(
                Icons.help,
                'Pista bloqueada',
                Colors.grey,
              ),
            ] else ...[
              _buildLegendItem(
                Icons.location_city,
                'Centro de la ciudad',
                AppConstants.primaryColor,
              ),
              _buildLegendItem(
                Icons.church,
                'Lugares históricos',
                AppConstants.secondaryColor,
              ),
              _buildLegendItem(
                Icons.water,
                'Puntos de interés',
                AppConstants.accentColor,
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(IconData icon, String label, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }

  void _showGameInfo(BuildContext context, Game game) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(game.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(game.description),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.people, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text('${game.playerIds.length}/${game.maxPlayers} jugadores'),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text('${game.clues?.length} pistas en total'),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}