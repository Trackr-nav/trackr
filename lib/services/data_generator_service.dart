import 'dart:async';
import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/analytics_models.dart';
import '../models/vehicle_model.dart';
import 'auth_service.dart';

/// Service for generating realistic vehicle data for analytics testing
/// This simulates real-world vehicle telemetry data
class DataGeneratorService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();
  final math.Random _random = math.Random();

  Timer? _dataGenerationTimer;
  final Map<String, VehicleSimulation> _vehicleSimulations = {};

  /// Start generating realistic data for all user's vehicles
  Future<void> startDataGeneration() async {
    final userId = _authService.currentUser?.uid;
    if (userId == null) return;

    // Get user's vehicles
    final vehiclesSnapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('vehicles')
        .get();

    final vehicles = vehiclesSnapshot.docs
        .map((doc) => Vehicle.fromMap(doc.data()))
        .toList();

    // Initialize simulations for each vehicle
    for (final vehicle in vehicles) {
      _vehicleSimulations[vehicle.id] = VehicleSimulation(vehicle: vehicle);
    }

    // Generate historical data (last 30 days)
    await _generateHistoricalData(userId, vehicles);

    // Start real-time data generation (every 5 minutes)
    _dataGenerationTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      _generateRealtimeData(userId, vehicles);
    });
  }

  /// Stop data generation
  void stopDataGeneration() {
    _dataGenerationTimer?.cancel();
    _dataGenerationTimer = null;
  }

  /// Generate historical data for analytics
  Future<void> _generateHistoricalData(
      String userId, List<Vehicle> vehicles) async {
    final batch = _firestore.batch();
    final now = DateTime.now();

    for (final vehicle in vehicles) {
      final simulation = _vehicleSimulations[vehicle.id]!;

      // Generate data for the last 30 days
      for (int day = 30; day >= 0; day--) {
        final baseDate = now.subtract(Duration(days: day));

        // Generate data points throughout the day (every 30 minutes when active)
        for (int hour = 6; hour <= 22; hour++) {
          for (int minute = 0; minute < 60; minute += 30) {
            final timestamp = DateTime(
              baseDate.year,
              baseDate.month,
              baseDate.day,
              hour,
              minute,
            );

            // Skip some data points to make it realistic (vehicle not always active)
            if (_random.nextDouble() < 0.3) continue;

            final dataPoint = simulation.generateDataPoint(timestamp);

            final docRef = _firestore
                .collection('users')
                .doc(userId)
                .collection('vehicle_data')
                .doc();

            batch.set(docRef, dataPoint.toMap());
          }
        }
      }
    }

    await batch.commit();
  }

  /// Generate real-time data points
  Future<void> _generateRealtimeData(
      String userId, List<Vehicle> vehicles) async {
    final batch = _firestore.batch();
    final now = DateTime.now();

    for (final vehicle in vehicles) {
      final simulation = _vehicleSimulations[vehicle.id]!;

      // Only generate data if vehicle should be active
      if (_shouldVehicleBeActive(now)) {
        final dataPoint = simulation.generateDataPoint(now);

        final docRef = _firestore
            .collection('users')
            .doc(userId)
            .collection('vehicle_data')
            .doc();

        batch.set(docRef, dataPoint.toMap());
      }
    }

    await batch.commit();
  }

  bool _shouldVehicleBeActive(DateTime time) {
    final hour = time.hour;
    final dayOfWeek = time.weekday;

    // More likely to be active during business hours and weekdays
    if (dayOfWeek <= 5) {
      // Monday to Friday
      if (hour >= 7 && hour <= 9) {
        return _random.nextDouble() < 0.8; // Morning rush
      }
      if (hour >= 17 && hour <= 19) {
        return _random.nextDouble() < 0.8; // Evening rush
      }
      if (hour >= 10 && hour <= 16) {
        return _random.nextDouble() < 0.4; // Business hours
      }
    } else {
      // Weekend
      if (hour >= 10 && hour <= 20) {
        return _random.nextDouble() < 0.3; // Weekend activity
      }
    }

    return _random.nextDouble() < 0.1; // Low activity other times
  }
}

/// Simulates realistic vehicle behavior and data generation
class VehicleSimulation {
  final Vehicle vehicle;
  final math.Random _random = math.Random();

  // Simulation state
  late double _currentFuelLevel;
  late double _currentBatteryLevel;
  late String _currentStatus;
  late double _baseEfficiency;

  // Location simulation
  double _currentLat = 37.7749; // San Francisco default
  double _currentLng = -122.4194;

  // Driving behavior profile
  late DrivingProfile _profile;

  VehicleSimulation({required this.vehicle}) {
    _initializeSimulation();
  }

  void _initializeSimulation() {
    _currentFuelLevel = vehicle.fuelLevel ?? (80 + _random.nextDouble() * 20);
    _currentBatteryLevel =
        vehicle.batteryLevel ?? (80 + _random.nextDouble() * 20);
    _currentStatus = 'parked';

    // Set base efficiency based on vehicle type
    if (vehicle.make.toLowerCase().contains('tesla')) {
      _baseEfficiency = 3.5 + _random.nextDouble() * 0.5; // miles per kWh
    } else {
      _baseEfficiency = 25 + _random.nextDouble() * 10; // mpg
    }

    // Generate driving profile
    _profile = _generateDrivingProfile();
  }

  DrivingProfile _generateDrivingProfile() {
    final profiles = [
      DrivingProfile.conservative(),
      DrivingProfile.normal(),
      DrivingProfile.aggressive(),
    ];
    return profiles[_random.nextInt(profiles.length)];
  }

  VehicleDataPoint generateDataPoint(DateTime timestamp) {
    // Determine if vehicle should be moving
    final isActive = _shouldBeActive(timestamp);

    if (isActive) {
      return _generateActiveDataPoint(timestamp);
    } else {
      return _generateIdleDataPoint(timestamp);
    }
  }

  bool _shouldBeActive(DateTime timestamp) {
    final hour = timestamp.hour;

    // Higher probability during typical driving hours
    if (hour >= 7 && hour <= 9) return _random.nextDouble() < 0.7;
    if (hour >= 17 && hour <= 19) return _random.nextDouble() < 0.7;
    if (hour >= 10 && hour <= 16) return _random.nextDouble() < 0.3;
    if (hour >= 20 && hour <= 22) return _random.nextDouble() < 0.2;

    return _random.nextDouble() < 0.05;
  }

  VehicleDataPoint _generateActiveDataPoint(DateTime timestamp) {
    // Generate realistic speed (considering traffic, road types, etc.)
    final speed = _generateRealisticSpeed(timestamp);

    // Generate acceleration based on driving profile
    final acceleration = _generateAcceleration(speed);

    // Calculate distance traveled (assuming 5-minute intervals)
    final distanceTraveled = (speed * (5.0 / 60.0)); // miles

    // Update location (simple simulation)
    _updateLocation(distanceTraveled);

    // Calculate fuel/energy consumption
    final consumption =
        _calculateConsumption(speed, acceleration, distanceTraveled);

    // Update fuel/battery level
    if (vehicle.make.toLowerCase().contains('tesla')) {
      _currentBatteryLevel = math.max(
          0, _currentBatteryLevel - (consumption * 100 / _baseEfficiency));
    } else {
      _currentFuelLevel = math.max(
          0,
          _currentFuelLevel -
              (consumption * 100 / 15)); // Assuming 15-gallon tank
    }

    _currentStatus = speed > 5 ? 'moving' : 'idle';

    return VehicleDataPoint(
      vehicleId: vehicle.id,
      timestamp: timestamp,
      latitude: _currentLat,
      longitude: _currentLng,
      speed: speed,
      acceleration: acceleration,
      fuelLevel: _currentFuelLevel,
      batteryLevel: _currentBatteryLevel,
      distanceTraveled: distanceTraveled,
      fuelConsumed:
          !vehicle.make.toLowerCase().contains('tesla') ? consumption : null,
      energyConsumed:
          vehicle.make.toLowerCase().contains('tesla') ? consumption : null,
      isMoving: speed > 5,
      isIdle: speed <= 5 && speed > 0,
      status: _currentStatus,
    );
  }

  VehicleDataPoint _generateIdleDataPoint(DateTime timestamp) {
    _currentStatus = 'parked';

    return VehicleDataPoint(
      vehicleId: vehicle.id,
      timestamp: timestamp,
      latitude: _currentLat,
      longitude: _currentLng,
      speed: 0,
      acceleration: 0,
      fuelLevel: _currentFuelLevel,
      batteryLevel: _currentBatteryLevel,
      distanceTraveled: 0,
      fuelConsumed: 0,
      energyConsumed: 0,
      isMoving: false,
      isIdle: false,
      status: _currentStatus,
    );
  }

  double _generateRealisticSpeed(DateTime timestamp) {
    final hour = timestamp.hour;

    double baseSpeed;

    // Adjust for time of day and traffic
    if ((hour >= 7 && hour <= 9) || (hour >= 17 && hour <= 19)) {
      // Rush hour - lower average speed due to traffic
      baseSpeed = 25 + _random.nextDouble() * 30;
    } else if (hour >= 22 || hour <= 6) {
      // Late night/early morning - higher speeds
      baseSpeed = 45 + _random.nextDouble() * 25;
    } else {
      // Regular hours
      baseSpeed = 35 + _random.nextDouble() * 35;
    }

    // Apply driving profile modifier
    baseSpeed *= _profile.speedModifier;

    // Add some randomness
    baseSpeed += (_random.nextDouble() - 0.5) * 10;

    return math.max(0, math.min(80, baseSpeed));
  }

  double _generateAcceleration(double currentSpeed) {
    // Generate realistic acceleration based on driving profile
    final maxAcceleration = _profile.aggressiveness * 0.5;
    final acceleration = (_random.nextDouble() - 0.5) * maxAcceleration * 2;

    return acceleration;
  }

  void _updateLocation(double distanceTraveled) {
    // Simple location update (random walk)
    final bearing = _random.nextDouble() * 2 * math.pi;
    final earthRadius = 3959; // miles

    final deltaLat =
        (distanceTraveled / earthRadius) * (180 / math.pi) * math.cos(bearing);
    final deltaLng = (distanceTraveled / earthRadius) *
        (180 / math.pi) *
        math.sin(bearing) /
        math.cos(_currentLat * math.pi / 180);

    _currentLat += deltaLat;
    _currentLng += deltaLng;
  }

  double _calculateConsumption(
      double speed, double acceleration, double distance) {
    // Realistic fuel/energy consumption calculation
    double baseConsumption;

    if (vehicle.make.toLowerCase().contains('tesla')) {
      // Electric vehicle - kWh
      baseConsumption = distance / _baseEfficiency;

      // Adjust for speed and acceleration
      if (speed > 65) {
        baseConsumption *= 1.2; // Highway speeds less efficient
      }
      if (acceleration.abs() > 0.3) {
        baseConsumption *= 1.15; // Hard acceleration
      }
    } else {
      // ICE vehicle - gallons
      baseConsumption = distance / _baseEfficiency;

      // Adjust for driving conditions
      if (speed < 20) {
        baseConsumption *= 1.3; // City driving less efficient
      }
      if (speed > 70) {
        baseConsumption *= 1.25; // High speed less efficient
      }
      if (acceleration.abs() > 0.4) {
        baseConsumption *= 1.2; // Aggressive driving
      }
    }

    // Add some randomness
    baseConsumption *= (0.9 + _random.nextDouble() * 0.2);

    return baseConsumption;
  }
}

/// Driving behavior profile
class DrivingProfile {
  final double aggressiveness; // 0.5 - 2.0
  final double speedModifier; // 0.8 - 1.2
  final String name;

  DrivingProfile({
    required this.aggressiveness,
    required this.speedModifier,
    required this.name,
  });

  static DrivingProfile conservative() {
    return DrivingProfile(
      aggressiveness: 0.5,
      speedModifier: 0.85,
      name: 'Conservative',
    );
  }

  static DrivingProfile normal() {
    return DrivingProfile(
      aggressiveness: 1.0,
      speedModifier: 1.0,
      name: 'Normal',
    );
  }

  static DrivingProfile aggressive() {
    return DrivingProfile(
      aggressiveness: 1.8,
      speedModifier: 1.15,
      name: 'Aggressive',
    );
  }
}
