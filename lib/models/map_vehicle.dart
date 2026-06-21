import 'package:latlong2/latlong.dart';

enum VehicleStatus { moving, parked, alert }

class MapVehicle {
  final String id;
  final String name;
  final String model;
  final LatLng location;
  final double heading;
  final VehicleStatus status;
  final double speed;
  final int batteryLevel;
  final DateTime lastUpdated;
  final String? trackerImei;
  final String trackerStatus; // 'connected', 'disconnected', 'none'
  final LatLng? previousLocation; // For smooth animation interpolation

  MapVehicle({
    required this.id,
    required this.name,
    required this.model,
    required this.location,
    required this.heading,
    required this.status,
    required this.speed,
    required this.batteryLevel,
    required this.lastUpdated,
    this.trackerImei,
    this.trackerStatus = 'none',
    this.previousLocation,
  });

  // Factory to create from Firestore Map
  factory MapVehicle.fromMap(String id, Map<String, dynamic> map) {
    return MapVehicle(
      id: id,
      name: map['name'] ?? 'Unknown Vehicle',
      model: map['model'] ?? 'Unknown Model',
      location: LatLng(
        map['latitude']?.toDouble() ?? 0.0,
        map['longitude']?.toDouble() ?? 0.0,
      ),
      heading: map['heading']?.toDouble() ?? 0.0,
      status: _parseStatus(map['status']),
      speed: map['speed']?.toDouble() ?? 0.0,
      batteryLevel: map['batteryLevel'] ?? 0,
      lastUpdated: DateTime.now(),
      trackerImei: map['trackerImei'],
      trackerStatus: map['trackerStatus'] ?? 'none',
    );
  }

  /// Create a copy with an updated location, preserving the old location for animation.
  MapVehicle withUpdatedLocation(LatLng newLocation, double newHeading, double newSpeed) {
    return MapVehicle(
      id: id,
      name: name,
      model: model,
      location: newLocation,
      heading: newHeading,
      status: newSpeed > 2 ? VehicleStatus.moving : status,
      speed: newSpeed,
      batteryLevel: batteryLevel,
      lastUpdated: DateTime.now(),
      trackerImei: trackerImei,
      trackerStatus: trackerStatus,
      previousLocation: location, // Store current as previous for interpolation
    );
  }

  bool get hasTracker => trackerImei != null && trackerImei!.isNotEmpty;
  bool get isTrackerConnected => trackerStatus == 'connected';

  static VehicleStatus _parseStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'moving': return VehicleStatus.moving;
      case 'active': return VehicleStatus.moving;
      case 'alert': return VehicleStatus.alert;
      case 'stolen': return VehicleStatus.alert;
      default: return VehicleStatus.parked;
    }
  }
}
