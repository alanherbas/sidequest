import 'package:latlong2/latlong.dart';

class PlaceResult {
  const PlaceResult(this.name, this.point);
  final String name;
  final LatLng point;
  static PlaceResult? fromPhoton(Map<String, dynamic> feature) {
    final geometry = feature['geometry'];
    final properties = feature['properties'];
    if (geometry is! Map || properties is! Map) return null;
    final coordinates = geometry['coordinates'];
    if (coordinates is! List ||
        coordinates.length < 2 ||
        coordinates[0] is! num ||
        coordinates[1] is! num) {
      return null;
    }
    final lon = (coordinates[0] as num).toDouble(),
        lat = (coordinates[1] as num).toDouble();
    if (!lat.isFinite || !lon.isFinite || lat.abs() > 90 || lon.abs() > 180) {
      return null;
    }
    final parts = <String>{
      for (final key in ['name', 'city', 'state', 'country'])
        if (properties[key] is String && (properties[key] as String).isNotEmpty)
          properties[key] as String,
    };
    return parts.isEmpty
        ? null
        : PlaceResult(parts.join(', '), LatLng(lat, lon));
  }
}
