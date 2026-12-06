import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';
import 'hotel.dart';
import 'map_config.dart';

const double kStartZoom = 15;

class MapPage extends StatefulWidget {
  const MapPage({super.key, required this.tileUrl, this.hotels});

  final String tileUrl;
  final Stream<List<Hotel>>? hotels;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _controller = MapController();
  StreamSubscription<List<Hotel>>? _sub;
  List<Hotel> _hotels = const [];

  @override
  void initState() {
    super.initState();
    _sub = widget.hotels?.listen((list) {
      if (!mounted) return;
      setState(() => _hotels = list);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _zoom(double delta) {
    final camera = _controller.camera;
    _controller.move(camera.center, camera.zoom + delta);
  }

  void _showHotel(Hotel hotel) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${hotel.name}, RM ${hotel.pricePerNight} per night'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hotelMarkers = [
      for (final hotel in _hotels)
        Marker(
          point: hotel.position,
          width: 44,
          height: 44,
          child: Tooltip(
            message: hotel.name,
            child: GestureDetector(
              onTap: () => _showHotel(hotel),
              child: Icon(Icons.hotel, color: scheme.tertiary, size: 32),
            ),
          ),
        ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Hotels near FCSIT')),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _controller,
            options: const MapOptions(
              initialCenter: kFcsit,
              initialZoom: kStartZoom,
            ),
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
                  ...hotelMarkers,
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
                  onPressed: () => _controller.move(kFcsit, kStartZoom),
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
