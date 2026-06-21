import 'package:cloud_firestore/cloud_firestore.dart';

class Vehicle {
  final String id;
  final String make;
  final String model;
  final String year;
  final String licensePlate;
  final String vin;
  final double? latitude;
  final double? longitude;
  final bool isTracking;
  final DateTime? lastUpdate;
  final String? status;
  final double? speed;
  final double? fuelLevel;
  final double? batteryLevel;
  final String? name;
  final String? currentAddress;
  final double? currentSpeed;
  final bool? isMoving;
  final double? totalDistance;
  final double? range;

  Vehicle({
    required this.id,
    required this.make,
    required this.model,
    required this.year,
    required this.licensePlate,
    required this.vin,
    this.latitude,
    this.longitude,
    this.isTracking = false,
    this.lastUpdate,
    this.status,
    this.speed,
    this.fuelLevel,
    this.batteryLevel,
    this.name,
    this.currentAddress,
    this.currentSpeed,
    this.isMoving,
    this.totalDistance,
    this.range,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'] ?? '',
      make: json['make'] ?? '',
      model: json['model'] ?? '',
      year: json['year'] ?? '',
      licensePlate: json['licensePlate'] ?? '',
      vin: json['vin'] ?? '',
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      isTracking: json['isTracking'] ?? false,
      lastUpdate: json['lastUpdate'] != null 
          ? DateTime.parse(json['lastUpdate']) 
          : null,
      status: json['status'],
      speed: json['speed']?.toDouble(),
      fuelLevel: json['fuelLevel']?.toDouble(),
      batteryLevel: json['batteryLevel']?.toDouble(),
      name: json['name'],
      currentAddress: json['currentAddress'],
      currentSpeed: json['currentSpeed']?.toDouble(),
      isMoving: json['isMoving'],
      totalDistance: json['totalDistance']?.toDouble(),
      range: json['range']?.toDouble(),
    );
  }

  factory Vehicle.fromMap(Map<String, dynamic> map) {
    return Vehicle.fromJson(map);
  }

  factory Vehicle.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) throw Exception('Document data is null');
    return Vehicle.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'make': make,
      'model': model,
      'year': year,
      'licensePlate': licensePlate,
      'vin': vin,
      'latitude': latitude,
      'longitude': longitude,
      'isTracking': isTracking,
      'lastUpdate': lastUpdate?.toIso8601String(),
      'status': status,
      'speed': speed,
      'fuelLevel': fuelLevel,
      'batteryLevel': batteryLevel,
      'name': name,
      'currentAddress': currentAddress,
      'currentSpeed': currentSpeed,
      'isMoving': isMoving,
      'totalDistance': totalDistance,
      'range': range,
    };
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id'); // Don't store ID in document data
    return json;
  }

  Vehicle copyWith({
    String? id,
    String? make,
    String? model,
    String? year,
    String? licensePlate,
    String? vin,
    double? latitude,
    double? longitude,
    bool? isTracking,
    DateTime? lastUpdate,
    String? status,
    double? speed,
    double? fuelLevel,
    double? batteryLevel,
    String? name,
    String? currentAddress,
    double? currentSpeed,
    bool? isMoving,
    double? totalDistance,
    double? range,
  }) {
    return Vehicle(
      id: id ?? this.id,
      make: make ?? this.make,
      model: model ?? this.model,
      year: year ?? this.year,
      licensePlate: licensePlate ?? this.licensePlate,
      vin: vin ?? this.vin,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isTracking: isTracking ?? this.isTracking,
      lastUpdate: lastUpdate ?? this.lastUpdate,
      status: status ?? this.status,
      speed: speed ?? this.speed,
      fuelLevel: fuelLevel ?? this.fuelLevel,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      name: name ?? this.name,
      currentAddress: currentAddress ?? this.currentAddress,
      currentSpeed: currentSpeed ?? this.currentSpeed,
      isMoving: isMoving ?? this.isMoving,
      totalDistance: totalDistance ?? this.totalDistance,
      range: range ?? this.range,
    );
  }
}

// Additional models needed by the app
class VehicleCardData {
  final String id;
  final String name;
  final String make;
  final String model;
  final String status;
  final String? currentAddress;
  final double? currentSpeed;
  final String? licensePlate;

  VehicleCardData({
    required this.id,
    required this.name,
    required this.make,
    required this.model,
    required this.status,
    this.currentAddress,
    this.currentSpeed,
    this.licensePlate,
  });
}

class LocationPoint {
  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final double? speed;

  LocationPoint({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    this.speed,
  });

  factory LocationPoint.fromJson(Map<String, dynamic> json) {
    return LocationPoint(
      latitude: json['latitude']?.toDouble() ?? 0.0,
      longitude: json['longitude']?.toDouble() ?? 0.0,
      timestamp: DateTime.parse(json['timestamp']),
      speed: json['speed']?.toDouble(),
    );
  }

  factory LocationPoint.fromFirestore(dynamic doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LocationPoint.fromJson(data);
  }
}

class VehicleStats {
  final int totalVehicles;
  final int activeVehicles;
  final int parkedVehicles;
  final int alertsCount;
  final double totalDistance;
  final double averageSpeed;
  final Duration totalDrivingTime;

  VehicleStats({
    required this.totalVehicles,
    required this.activeVehicles,
    required this.parkedVehicles,
    required this.alertsCount,
    required this.totalDistance,
    required this.averageSpeed,
    required this.totalDrivingTime,
  });

  factory VehicleStats.fromJson(Map<String, dynamic> json) {
    return VehicleStats(
      totalVehicles: json['totalVehicles'] ?? 0,
      activeVehicles: json['activeVehicles'] ?? 0,
      parkedVehicles: json['parkedVehicles'] ?? 0,
      alertsCount: json['alertsCount'] ?? 0,
      totalDistance: json['totalDistance']?.toDouble() ?? 0.0,
      averageSpeed: json['averageSpeed']?.toDouble() ?? 0.0,
      totalDrivingTime: Duration(seconds: json['totalDrivingTimeSeconds'] ?? 0),
    );
  }

  factory VehicleStats.empty() {
    return VehicleStats(
      totalVehicles: 0,
      activeVehicles: 0,
      parkedVehicles: 0,
      alertsCount: 0,
      totalDistance: 0.0,
      averageSpeed: 0.0,
      totalDrivingTime: Duration.zero,
    );
  }
}