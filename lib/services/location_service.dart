import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../core/utils/app_error.dart';

class LocationService {
  Future<LatLng> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const AppException(
        'Activa la ubicación del dispositivo o busca un lugar.',
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const AppException(
        'Sin permiso de ubicación. Puedes buscar un lugar o habilitar el permiso en Ajustes.',
      );
    }
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      return LatLng(position.latitude, position.longitude);
    } catch (_) {
      throw const AppException(
        'No pudimos obtener tu ubicación actual. Reintenta o utiliza el buscador.',
      );
    }
  }

  Future<void> openSettings() async {
    if (await Geolocator.isLocationServiceEnabled()) {
      await Geolocator.openAppSettings();
    } else {
      await Geolocator.openLocationSettings();
    }
  }
}
