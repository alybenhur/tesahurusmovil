import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/constants/app_constants.dart';

class MapPage extends ConsumerWidget {
  const MapPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mapa de Montería'),
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: () {
              // TODO: Centrar en la ubicación actual
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Centrando en tu ubicación...'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
      body: FlutterMap(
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

          // Marcadores de ejemplo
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

              // Marcadores de tesoros de ejemplo
              Marker(
                point: const LatLng(8.7594, -75.8834), // Plaza de la Catedral
                child: Container(
                  decoration: BoxDecoration(
                    color: AppConstants.secondaryColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.emoji_events,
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

          // Círculos de geofencing de ejemplo
          CircleLayer(
            circles: [
              CircleMarker(
                point: AppConstants.monteriaCenter,
                radius: 30,
                useRadiusInMeter: true,
                color: AppConstants.primaryColor.withOpacity(0.2),
                borderColor: AppConstants.primaryColor,
                borderStrokeWidth: 2,
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "legend",
            onPressed: () => _showMapLegend(context),
            backgroundColor: AppConstants.primaryColor,
            child: const Icon(Icons.info, color: Colors.white),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            heroTag: "treasures",
            onPressed: () => _showNearbyTreasures(context),
            backgroundColor: AppConstants.secondaryColor,
            child: const Icon(Icons.search, color: Colors.white),
          ),
        ],
      ),
    );
  }

  void _showMapLegend(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leyenda del Mapa'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLegendItem(
              Icons.location_city,
              'Centro de la ciudad',
              AppConstants.primaryColor,
            ),
            _buildLegendItem(
              Icons.emoji_events,
              'Tesoros disponibles',
              AppConstants.secondaryColor,
            ),
            _buildLegendItem(
              Icons.water,
              'Puntos de interés',
              AppConstants.accentColor,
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

  Widget _buildLegendItem(IconData icon, String label, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Text(label),
        ],
      ),
    );
  }

  void _showNearbyTreasures(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tesoros Cercanos'),
        content: const Text('No hay tesoros activos en este momento.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }
}