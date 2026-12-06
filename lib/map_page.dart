import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';
import 'map_config.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key, required this.tileUrl});

  final String tileUrl;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _controller = MapController();

  void _zoom(double delta) {
    final camera = _controller.camera;
    _controller.move(camera.center, camera.zoom + delta);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Hotels near FCSIT')),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _controller,
            options: const MapOptions(initialCenter: kFcsit, initialZoom: 16),
            children: [
              if (widget.tileUrl.isNotEmpty)
                TileLayer(
                  urlTemplate: widget.tileUrl,
                  userAgentPackageName: 'com.example.hotel_reservation_app',
                ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: kFcsit,
                    width: 48,
                    height: 48,
                    child: Tooltip(
                      message: 'FCSIT, UNIMAS',
                      child: Icon(Icons.school, color: scheme.primary, size: 36),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (widget.tileUrl.isEmpty)
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Map tiles are off. Run with MAPTILER_KEY to see the map.',
                    style: TextStyle(color: scheme.error),
                  ),
                ),
              ),
            ),
          Positioned(
            right: 16,
            bottom: 24,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FloatingActionButton.small(
                  heroTag: null,
                  tooltip: 'Zoom in',
                  onPressed: () => _zoom(1),
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: null,
                  tooltip: 'Zoom out',
                  onPressed: () => _zoom(-1),
                  child: const Icon(Icons.remove),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: null,
                  tooltip: 'Center on FCSIT',
                  onPressed: () => _controller.move(kFcsit, 16),
                  child: const Icon(Icons.my_location),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
