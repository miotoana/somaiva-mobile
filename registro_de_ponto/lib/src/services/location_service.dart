import 'package:geolocator/geolocator.dart';

class LocationService {
  Future<Position> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) throw Exception('Serviço de localização desativado');

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Permissão negada');
      }
    }

    return await Geolocator.getCurrentPosition();
  }

  double distanceBetween(Position p1, double lat2, double lon2) {
    return Geolocator.distanceBetween(p1.latitude, p1.longitude, lat2, lon2);
  }
}
