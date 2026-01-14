import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocalizationService {
  static Future<void> detectAndSetLanguage(BuildContext context) async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      
      if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
        Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.low);
        List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
        String countryCode = placemarks.first.isoCountryCode ?? "US";

       debugPrint("Detected Country: $countryCode");

        // WAJIB pakai 'await' supaya dia nunggu proses ganti bahasa selesai 
        // sebelum lanjut ke proses render berikutnya.
        switch (countryCode) {
          case "ID":
            await context.setLocale(const Locale('id'));
            break;
          case "KR":
            await context.setLocale(const Locale('ko'));
            break;
          case "JP":
            await context.setLocale(const Locale('ja'));
            break;
          case "CN":
            await context.setLocale(const Locale('zh'));
            break;
          default:
            await context.setLocale(const Locale('en'));
        }
      }
    } catch (e) {
      debugPrint("Location detection failed: $e");
    }
  }
}