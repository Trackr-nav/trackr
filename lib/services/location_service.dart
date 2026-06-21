import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  StreamSubscription<Position>? _positionStreamSubscription;
  StreamSubscription<Position>? _guardianSubscription;
  Position? _currentPosition;
  String? _currentAddress;

  Future<bool> isLocationServiceEnabled() => Geolocator.isLocationServiceEnabled();

  Future<bool> requestPermissions() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied) return false;
    }
    if (perm == LocationPermission.deniedForever) return false;
    return true;
  }

  Future<Position?> getCurrentLocation() async {
    if (!await requestPermissions()) return null;
    try {
      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      await _updateAddress(_currentPosition!);
      return _currentPosition;
    } catch (e) {
      debugPrint('LocationService.getCurrentLocation: $e');
      return null;
    }
  }

  Future<void> startTracking(void Function(Position) onLocationUpdate) async {
    if (!await requestPermissions()) throw Exception('Location permission not granted');
    _positionStreamSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((pos) async {
      _currentPosition = pos;
      await _updateAddress(pos);
      onLocationUpdate(pos);
    });
  }

  void stopTracking() {
    _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;
  }

  // ── GUARDIAN MODE ───────────────────────────────────────────────────────
  // Writes user position to user_locations/{uid} so Cloud Functions can
  // detect nearby stolen vehicles and send proximity alerts.

  Future<void> startGuardianMode(String uid) async {
    await _guardianSubscription?.cancel();
    if (!await requestPermissions()) return;

    _guardianSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 150,
      ),
    ).listen((pos) => _writeUserLocation(uid, pos));
  }

  Future<void> stopGuardianMode(String uid) async {
    await _guardianSubscription?.cancel();
    _guardianSubscription = null;
    // Remove location doc so user is excluded from future broadcasts
    try {
      await FirebaseFirestore.instance
          .collection('user_locations')
          .doc(uid)
          .delete();
    } catch (e) {
      debugPrint('LocationService.stopGuardianMode: $e');
    }
  }

  Future<void> _writeUserLocation(String uid, Position pos) async {
    try {
      await FirebaseFirestore.instance
          .collection('user_locations')
          .doc(uid)
          .set({
        'lat': pos.latitude,
        'lng': pos.longitude,
        'geohash': _geohash(pos.latitude, pos.longitude, 7),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('LocationService._writeUserLocation: $e');
    }
  }

  // Inline geohash encoder — matches ngeohash precision-7 output on the server.
  static String _geohash(double lat, double lng, int precision) {
    const chars = '0123456789bcdefghjkmnpqrstuvwxyz';
    double minLat = -90, maxLat = 90, minLng = -180, maxLng = 180;
    final buf = StringBuffer();
    int hashVal = 0, bits = 0;
    bool isLng = true;
    while (buf.length < precision) {
      if (isLng) {
        final mid = (minLng + maxLng) / 2;
        if (lng >= mid) { hashVal = (hashVal << 1) | 1; minLng = mid; }
        else { hashVal <<= 1; maxLng = mid; }
      } else {
        final mid = (minLat + maxLat) / 2;
        if (lat >= mid) { hashVal = (hashVal << 1) | 1; minLat = mid; }
        else { hashVal <<= 1; maxLat = mid; }
      }
      isLng = !isLng;
      bits++;
      if (bits == 5) { buf.write(chars[hashVal]); bits = 0; hashVal = 0; }
    }
    return buf.toString();
  }

  // ── HELPERS ─────────────────────────────────────────────────────────────

  Future<void> _updateAddress(Position position) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude, position.longitude);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        _currentAddress = '${p.street}, ${p.locality}, ${p.administrativeArea}';
      }
    } catch (e) {
      _currentAddress = 'Unknown location';
    }
  }

  Position? get currentPosition => _currentPosition;
  String? get currentAddress => _currentAddress;

  double calculateDistance(double sLat, double sLng, double eLat, double eLng) =>
      Geolocator.distanceBetween(sLat, sLng, eLat, eLng);

  void dispose() {
    stopTracking();
    _guardianSubscription?.cancel();
  }
}
