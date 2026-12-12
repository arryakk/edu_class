import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

/// Represents a resolved GPS position and optional human-readable address on the user's device.
class DeviceLocationResult {
  final double latitude;
  final double longitude;
  final double accuracyMeters;
  final String? address;

  const DeviceLocationResult({
    required this.latitude,
    required this.longitude,
    required this.accuracyMeters,
    this.address,
  });

  String get formattedCoordinates =>
      '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';

  String get primaryLocationText =>
      (address != null && address!.trim().isNotEmpty)
          ? address!
          : 'GPS: $formattedCoordinates (±${accuracyMeters.round()}m)';

  String get formattedLabel => (address != null && address!.trim().isNotEmpty)
      ? '$address (GPS: $formattedCoordinates, ±${accuracyMeters.round()}m)'
      : 'GPS: $formattedCoordinates (±${accuracyMeters.round()}m)';
}

/// Service wrapping Geolocator to fetch device GPS location and resolve a readable address.
class LocationService {
  Future<DeviceLocationResult> getCurrentDeviceLocation() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception(
        'GPS perangkat belum aktif. Aktifkan Lokasi/GPS di pengaturan HP Anda.',
      );
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception(
        'Izin lokasi ditolak. Izinkan akses lokasi agar presensi membaca GPS perangkat.',
      );
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Izin lokasi ditolak permanen. Buka Pengaturan Aplikasi untuk mengizinkan lokasi.',
      );
    }

    Position? position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (_) {
      position = await Geolocator.getLastKnownPosition();
      if (position == null) {
        throw Exception(
          'Sinyal GPS belum terbaca. Pastikan berada di area terbuka atau aktifkan akurasi tinggi.',
        );
      }
    }

    final resolvedAddress = await _reverseGeocode(
      position.latitude,
      position.longitude,
    );

    return DeviceLocationResult(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracyMeters: position.accuracy,
      address: resolvedAddress,
    );
  }

  /// Resolves latitude and longitude into a concise readable address using Nominatim.
  Future<String?> _reverseGeocode(double lat, double lon) async {
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'jsonv2',
        'lat': lat.toString(),
        'lon': lon.toString(),
        'accept-language': 'id',
      });
      final response = await http.get(
        uri,
        headers: const {
          'User-Agent': 'EduClassApp/1.0 (student-mobile-project)',
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode != 200) return null;
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final addr = data['address'];
      if (addr is Map<String, dynamic>) {
        final candidates = [
          addr['amenity'] ?? addr['building'] ?? addr['road'] ?? addr['pedestrian'],
          addr['suburb'] ?? addr['village'] ?? addr['neighbourhood'],
          addr['city'] ?? addr['town'] ?? addr['county'] ?? addr['municipality'],
          addr['state'],
          addr['country'],
        ];
        final parts = <String>[];
        for (final c in candidates) {
          final text = c?.toString().trim() ?? '';
          if (text.isNotEmpty && !parts.contains(text)) {
            parts.add(text);
          }
        }
        if (parts.isNotEmpty) {
          return parts.join(', ');
        }
      }
      final fallback = data['display_name']?.toString().trim();
      return (fallback != null && fallback.isNotEmpty) ? fallback : null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  Future<bool> openAppSettings() => Geolocator.openAppSettings();
}
