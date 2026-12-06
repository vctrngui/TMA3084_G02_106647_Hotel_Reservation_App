import 'package:latlong2/latlong.dart';

/// FCSIT, UNIMAS.
const LatLng kFcsit = LatLng(1.468422370171775, 110.42894013373332);

/// Passed at run time with --dart-define-from-file=secrets.json.
/// The key is never written in the code.
const String kMapTilerKey = String.fromEnvironment('MAPTILER_KEY');

const String kTileUrl = kMapTilerKey == ''
    ? ''
    : 'https://api.maptiler.com/maps/streets-v2/256/{z}/{x}/{y}.png?key=$kMapTilerKey';
