// lib/services/location_service.dart
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  Future<String> getCountryCode() async {
    // 1. Cek permission GPS
    // 2. Ambil posisi terakhir
    Position position = await Geolocator.getCurrentPosition();
    // 3. Reverse geocoding untuk ambil kode negara (misal: ID atau US)
    List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
    return placemarks.first.isoCountryCode ?? "US";
  }
}