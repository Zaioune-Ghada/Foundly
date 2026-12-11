import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

/// A location snapshot shared by the user. No address is taken silently:
/// coordinates are only read after the person agrees to share them.
class FoundlyLocation {
  final double latitude;
  final double longitude;
  final double? accuracy;

  const FoundlyLocation({
    required this.latitude,
    required this.longitude,
    this.accuracy,
  });

  factory FoundlyLocation.fromPosition(Position position) {
    return FoundlyLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracy: position.accuracy,
    );
  }

  String get label =>
      '${latitude.toStringAsFixed(3)}, ${longitude.toStringAsFixed(3)}';

  String get directionsUrl =>
      'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude';
}

class LocationService {
  LocationService._();

  static final LocationService instance = LocationService._();

  static const Duration _timeout = Duration(seconds: 15);

  /// Returns null when location is unavailable, disabled or not allowed.
  /// A hard timeout keeps the UI spinner from running forever on browsers
  /// where the geolocation prompt is ignored or the device has no GPS.
  Future<FoundlyLocation?> current({bool request = true}) async {
    try {
      return await _resolve(request).timeout(_timeout);
    } catch (_) {
      return null;
    }
  }

  Future<FoundlyLocation?> _resolve(bool request) async {
    // The web plugin does not implement the service-enabled probe; browsers
    // report the permission state directly instead.
    if (!kIsWeb) {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return null;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied && request) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 12),
      ),
    );
    return FoundlyLocation.fromPosition(position);
  }

  Future<bool> openDirections(double latitude, double longitude) {
    return launchUrl(
      Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude',
      ),
      mode: LaunchMode.externalApplication,
    );
  }
}
