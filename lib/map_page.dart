import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'hotel.dart';
import 'location_service.dart';
import 'map_config.dart';
import 'nearest_hotel.dart';

const double kStartZoom = 15;

class MapPage extends StatefulWidget {
  const MapPage({super.key, required this.tileUrl, this.hotels, this.location});

  final String tileUrl;
  final Stream<List<Hotel>>? hotels;
  final LocationService? location;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _controller = MapController();
  StreamSubscription<List<Hotel>>? _sub;
  List<Hotel> _hotels = const [];
  LatLng? _user;
  bool _locating = false;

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

  void _say(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _showHotel(Hotel hotel) {
    final price = hotel.pricePerNight;
    _say(
      price > 0
          ? '${hotel.name}, RM $price per night'
          : '${hotel.name}, price not available',
    );
  }

  String _problem(LocationStatus status) {
    return switch (status) {
      LocationStatus.denied =>
        'Location permission denied. Allow location to find the nearest hotel.',
      LocationStatus.deniedForever =>
        'Location permission is blocked. Turn it on in the app settings.',
      LocationStatus.serviceDisabled =>
        'Location is turned off. Turn it on to find the nearest hotel.',
      LocationStatus.ok ||
      LocationStatus.failed => 'Could not get your location. Try again.',
    };
  }

  Future<void> _locate() async {
    final service = widget.location;
    if (service == null || _locating) return;
    setState(() => _locating = true);
    final result = await service.locate();
    if (!mounted) return;
    setState(() => _locating = false);

    final position = result.position;
    if (result.status != LocationStatus.ok || position == null) {
      _say(_problem(result.status));
      return;
    }
    setState(() => _user = position);
    _controller.move(position, kStartZoom);
    final nearest = findNearest(position, _hotels);
    _say(
      nearest == null
          ? 'No hotels to compare yet.'
          : 'Nearest hotel: ${nearest.hotel.name}, '
                '${nearest.distanceText} away',
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final user = _user;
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
              minZoom: 10,
              maxZoom: 20,
            ),
            children: [
              if (widget.tileUrl.isNotEmpty)
                TileLayer(
                  urlTemplate: widget.tileUrl,
                  userAgentPackageName: 'com.example.hotel_reservation_app',
                  maxNativeZoom: 19,
                ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: kFcsit,
                    width: 48,
                    height: 48,
                    child: Tooltip(
                      message: 'FCSIT, UNIMAS',
                      child: Icon(
                        Icons.school,
                        color: scheme.primary,
                        size: 36,
                      ),
                    ),
                  ),
                  ...hotelMarkers,
                  if (user != null)
                    Marker(
                      point: user,
                      width: 48,
                      height: 48,
                      child: Tooltip(
                        message: 'You are here',
                        child: Icon(
                          Icons.person_pin_circle,
                          color: scheme.secondary,
                          size: 38,
                        ),
                      ),
                    ),
                ],
              ),
              SimpleAttributionLayer.singleLink(
                text: '© OpenStreetMap contributors',
                alignment: Alignment.bottomLeft,
                onTap: () => launchUrl(
                  Uri.parse('https://www.openstreetmap.org/copyright'),
                ),
              ),
            ],
          ),
          Positioned(
            right: 16,
            bottom: 24,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.location != null) ...[
                  FloatingActionButton.small(
                    heroTag: null,
                    tooltip: 'Locate me',
                    onPressed: _locating ? null : _locate,
                    child: _locating
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.gps_fixed),
                  ),
                  const SizedBox(height: 8),
                ],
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
                  tooltip: 'Rotate map',
                  onPressed: () {
                    final camera = _controller.camera;
                    _controller.rotate(camera.rotation + 45);
                  },
                  child: const Icon(Icons.rotate_right),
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
