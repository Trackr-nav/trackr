// Self-contained mock data — screens render with no backend.
// INTEGRATION: swap TrackrData lists for your VehicleService stream.
// Field names mirror your uploaded Vehicle model (name/make/model/year/status/
// currentSpeed/batteryLevel/fuelLevel/currentAddress/licensePlate).
import 'package:flutter/material.dart';
import '../utils/premium_design_system.dart';

class TrackrVehicle {
  final String id;
  final String name;
  final String make;
  final String model;
  final String year;
  final String licensePlate;
  final String vin;
  final String status; // 'active' | 'parked' | 'stolen'
  final int currentSpeed; // mph
  final int? batteryLevel; // % EV or null
  final int? fuelLevel; // % ICE or null
  final int distanceTotal; // mi
  final String currentAddress;
  final Color accent;
  final String updatedLabel;
  final bool hasTracker;
  final int geofenceCount;
  final int? speedLimit;
  final double latitude;
  final double longitude;

  const TrackrVehicle({
    required this.id,
    required this.name,
    required this.make,
    required this.model,
    required this.year,
    required this.licensePlate,
    required this.vin,
    required this.status,
    required this.currentSpeed,
    required this.batteryLevel,
    required this.fuelLevel,
    required this.distanceTotal,
    required this.currentAddress,
    required this.accent,
    required this.updatedLabel,
    required this.hasTracker,
    required this.geofenceCount,
    required this.speedLimit,
    this.latitude = 0,
    this.longitude = 0,
  });

  factory TrackrVehicle.fromMap(String id, Map<String, dynamic> d) {
    final name = (d['name'] as String?)?.trim().isNotEmpty == true
        ? d['name'] as String
        : (d['nickname'] as String?)?.trim().isNotEmpty == true
            ? d['nickname'] as String
            : '${d['make'] ?? ''} ${d['model'] ?? ''}'.trim();
    return TrackrVehicle(
      id: id,
      name: name.isNotEmpty ? name : 'Vehicle',
      make: d['make'] as String? ?? '',
      model: d['model'] as String? ?? '',
      year: '${d['year'] ?? ''}',
      licensePlate: d['licensePlate'] as String? ?? '',
      vin: d['vin'] as String? ?? '',
      status: d['status'] as String? ?? 'parked',
      currentSpeed: (d['currentSpeed'] as num?)?.round() ??
          (d['speed'] as num?)?.round() ??
          0,
      batteryLevel: (d['batteryLevel'] as num?)?.round(),
      fuelLevel: (d['fuelLevel'] as num?)?.round(),
      distanceTotal: (d['totalDistance'] as num?)?.round() ??
          (d['distanceTotal'] as num?)?.round() ??
          0,
      currentAddress:
          d['currentAddress'] as String? ?? d['address'] as String? ?? '',
      accent: PremiumColors.success,
      updatedLabel: relativeTime(d['lastUpdate'] ?? d['updatedAt']),
      hasTracker: (d['trackerStatus'] as String?) == 'connected' ||
          (d['hasTracker'] as bool? ?? false) ||
          (d['trackerImei'] as String?)?.isNotEmpty == true,
      geofenceCount: (d['geofenceCount'] as num?)?.toInt() ?? 0,
      speedLimit: (d['speedLimit'] as num?)?.toInt(),
      latitude: _coordinate(d['latitude'], d['lastKnownLocation'], true),
      longitude: _coordinate(d['longitude'], d['lastKnownLocation'], false),
    );
  }

  static double _coordinate(dynamic direct, dynamic geoPoint, bool latitude) {
    if (direct is num) return direct.toDouble();
    try {
      final value = latitude ? geoPoint?.latitude : geoPoint?.longitude;
      if (value is num) return value.toDouble();
    } catch (_) {}
    return 0;
  }

  static String relativeTime(dynamic ts) {
    if (ts == null) return 'recently';
    DateTime? dt;
    if (ts is DateTime) {
      dt = ts;
    } else {
      try {
        // Firestore Timestamp
        dt = (ts as dynamic).toDate() as DateTime;
      } catch (_) {
        return 'recently';
      }
    }
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  bool get isStolen => status == 'stolen';
  bool get isActive => status == 'active';
  bool get hasLocation => latitude.abs() > 0.0001 && longitude.abs() > 0.0001;

  int get chargeLevel => batteryLevel ?? fuelLevel ?? 0;
  String get chargeLabel => batteryLevel != null ? 'Battery' : 'Fuel';

  Color get statusColor {
    switch (status) {
      case 'active':
        return PremiumColors.success;
      case 'parked':
        return PremiumColors.interactive;
      case 'stolen':
      case 'alert':
        return PremiumColors.ember;
      default:
        return PremiumColors.textMuted;
    }
  }

  String get statusLabel {
    switch (status) {
      case 'active':
        return 'Active';
      case 'parked':
        return 'Parked';
      case 'stolen':
        return 'Stolen';
      default:
        return status;
    }
  }
}

class TrackrUser {
  final String name, handle, city, email, phone, initials, plan, renews;
  const TrackrUser({
    required this.name,
    required this.handle,
    required this.city,
    required this.email,
    required this.phone,
    required this.initials,
    required this.plan,
    required this.renews,
  });
}

class TrackrAlert {
  final String id, plate, vehicle, distance, direction, time, reward;
  final int sightings;
  final bool critical, recovered;
  const TrackrAlert({
    this.id = '',
    required this.plate,
    required this.vehicle,
    required this.distance,
    required this.direction,
    required this.time,
    required this.reward,
    required this.sightings,
    this.critical = false,
    this.recovered = false,
  });
}

class TrackrGeofence {
  final String id, name, kind, vehicleId, address;
  final int radius;
  final bool onEnter, onExit, active;
  const TrackrGeofence({
    required this.id,
    required this.name,
    required this.kind,
    required this.vehicleId,
    required this.address,
    required this.radius,
    required this.onEnter,
    required this.onExit,
    required this.active,
  });

  String get triggerLabel {
    final parts = [if (onEnter) 'Arrive', if (onExit) 'Leave'];
    return parts.isEmpty ? 'Muted' : parts.join(' · ');
  }
}

class TrackrTrip {
  final String id, vehicleId, date, start, end, from, to, duration;
  final double distance;
  final int topSpeed, avgSpeed, score;
  final List<String> events;
  const TrackrTrip({
    required this.id,
    required this.vehicleId,
    required this.date,
    required this.start,
    required this.end,
    required this.from,
    required this.to,
    required this.distance,
    required this.duration,
    required this.topSpeed,
    required this.avgSpeed,
    required this.score,
    required this.events,
  });
}

class TrackrDevice {
  final String model, serial, sim, firmware, installed;
  final int signal, battery;
  const TrackrDevice({
    required this.model,
    required this.serial,
    required this.sim,
    required this.signal,
    required this.battery,
    required this.firmware,
    required this.installed,
  });
}

class TrackrData {
  static const TrackrUser user = TrackrUser(
    name: 'Emmanuel A.',
    handle: '@emmanuel',
    city: 'Lagos',
    email: 'emmanuel@email.com',
    phone: '+234 803 555 0192',
    initials: 'EA',
    plan: 'premium',
    renews: 'Apr 14, 2026',
  );

  static const List<TrackrVehicle> vehicles = [
    TrackrVehicle(
      id: 'v1',
      name: 'Daily — Corolla',
      make: 'Toyota',
      model: 'Corolla',
      year: '2021',
      licensePlate: 'LSR-482-KJ',
      vin: '2T1BURHE0JC014823',
      status: 'active',
      currentSpeed: 38,
      batteryLevel: null,
      fuelLevel: 64,
      distanceTotal: 128,
      currentAddress: 'Admiralty Way, Lekki',
      accent: Color(0xFF2FB37A),
      updatedLabel: 'now',
      hasTracker: true,
      geofenceCount: 2,
      speedLimit: 80,
    ),
    TrackrVehicle(
      id: 'v2',
      name: "Mom's SUV",
      make: 'Hyundai',
      model: 'Santa Fe',
      year: '2020',
      licensePlate: 'ABC-119-LA',
      vin: '5NMS3CAD7LH219004',
      status: 'parked',
      currentSpeed: 0,
      batteryLevel: null,
      fuelLevel: 80,
      distanceTotal: 342,
      currentAddress: 'Home — Ikoyi',
      accent: Color(0xFF3E7BFA),
      updatedLabel: '12m ago',
      hasTracker: true,
      geofenceCount: 1,
      speedLimit: 100,
    ),
    TrackrVehicle(
      id: 'v3',
      name: 'Work Van',
      make: 'Ford',
      model: 'Transit',
      year: '2019',
      licensePlate: 'KRD-770-AB',
      vin: '1FTBW2CM4KKA18820',
      status: 'active',
      currentSpeed: 54,
      batteryLevel: null,
      fuelLevel: 41,
      distanceTotal: 1290,
      currentAddress: 'Third Mainland Bridge',
      accent: Color(0xFF2FB37A),
      updatedLabel: 'now',
      hasTracker: false,
      geofenceCount: 0,
      speedLimit: null,
    ),
    TrackrVehicle(
      id: 'v4',
      name: 'Tesla Model 3',
      make: 'Tesla',
      model: 'Model 3',
      year: '2023',
      licensePlate: 'EVX-001-NG',
      vin: '5YJ3E1EA7PF441920',
      status: 'stolen',
      currentSpeed: 71,
      batteryLevel: 48,
      fuelLevel: null,
      distanceTotal: 54,
      currentAddress: 'Reported — last seen Yaba',
      accent: Color(0xFFE0371C),
      updatedLabel: '4m ago',
      hasTracker: true,
      geofenceCount: 0,
      speedLimit: 120,
    ),
  ];

  static TrackrVehicle vehicleById(String id) =>
      vehicles.firstWhere((v) => v.id == id, orElse: () => vehicles.first);

  static const List<TrackrAlert> network = [
    TrackrAlert(
      plate: 'EVX-001-NG',
      vehicle: 'White Tesla Model 3',
      distance: '0.4 mi',
      direction: 'heading north',
      time: '4 min ago',
      reward: '₦500,000',
      sightings: 3,
      critical: true,
    ),
    TrackrAlert(
      plate: 'GGE-204-KW',
      vehicle: 'Black Mercedes GLE',
      distance: '2.1 mi',
      direction: 'last seen Surulere',
      time: '38 min ago',
      reward: '₦250,000',
      sightings: 1,
    ),
    TrackrAlert(
      plate: 'MUS-918-LA',
      vehicle: 'Silver Honda Accord',
      distance: '5.6 mi',
      direction: 'recovered',
      time: '2 h ago',
      reward: '—',
      sightings: 7,
      recovered: true,
    ),
  ];

  static const List<TrackrGeofence> geofences = [
    TrackrGeofence(
        id: 'g1',
        name: 'Home',
        kind: 'home',
        vehicleId: 'v2',
        address: 'Ikoyi Crescent',
        radius: 300,
        onEnter: true,
        onExit: true,
        active: true),
    TrackrGeofence(
        id: 'g2',
        name: 'School run',
        kind: 'school',
        vehicleId: 'v1',
        address: 'Corona School, Lekki',
        radius: 500,
        onEnter: true,
        onExit: false,
        active: true),
    TrackrGeofence(
        id: 'g3',
        name: 'Office',
        kind: 'work',
        vehicleId: 'v1',
        address: 'Admiralty Way',
        radius: 250,
        onEnter: false,
        onExit: true,
        active: false),
  ];

  static const List<TrackrTrip> trips = [
    TrackrTrip(
        id: 't1',
        vehicleId: 'v1',
        date: 'Today',
        start: '08:12',
        end: '08:47',
        from: 'Home — Ikoyi',
        to: 'Office — Lekki',
        distance: 14.2,
        duration: '35 min',
        topSpeed: 64,
        avgSpeed: 31,
        score: 92,
        events: ['1 hard brake']),
    TrackrTrip(
        id: 't2',
        vehicleId: 'v1',
        date: 'Yesterday',
        start: '18:30',
        end: '19:14',
        from: 'Office — Lekki',
        to: 'Home — Ikoyi',
        distance: 15.8,
        duration: '44 min',
        topSpeed: 58,
        avgSpeed: 24,
        score: 88,
        events: []),
    TrackrTrip(
        id: 't3',
        vehicleId: 'v3',
        date: 'Yesterday',
        start: '09:05',
        end: '10:41',
        from: 'Apapa Depot',
        to: 'Victoria Island',
        distance: 28.4,
        duration: '1 h 36 m',
        topSpeed: 71,
        avgSpeed: 22,
        score: 74,
        events: ['2 speeding', '1 hard brake']),
    TrackrTrip(
        id: 't4',
        vehicleId: 'v1',
        date: 'Jun 11',
        start: '12:20',
        end: '12:58',
        from: 'Lekki Phase 1',
        to: 'Ikeja City Mall',
        distance: 21.0,
        duration: '38 min',
        topSpeed: 66,
        avgSpeed: 34,
        score: 90,
        events: []),
  ];

  static TrackrTrip tripById(String id) =>
      trips.firstWhere((t) => t.id == id, orElse: () => trips.first);

  static const Map<String, TrackrDevice> devices = {
    'v1': TrackrDevice(
        model: 'Trackr One',
        serial: 'TRK-1A-22910',
        sim: 'MTN · ●●● 0192',
        signal: 4,
        battery: 88,
        firmware: 'v3.4.1',
        installed: 'Jan 2024'),
    'v2': TrackrDevice(
        model: 'Trackr One',
        serial: 'TRK-1A-31755',
        sim: 'Airtel · ●●● 7741',
        signal: 3,
        battery: 62,
        firmware: 'v3.4.1',
        installed: 'Mar 2024'),
    'v4': TrackrDevice(
        model: 'Trackr Pro',
        serial: 'TRK-2P-88401',
        sim: 'MTN · ●●● 4420',
        signal: 2,
        battery: 48,
        firmware: 'v3.4.1',
        installed: 'Sep 2023'),
  };

  static const int distanceWeek = 412;
  static const int tripsWeek = 28;
  static const int guardians = 1840;
  static const int recoveryRate = 92;
  static const List<int> spark = [
    22,
    28,
    19,
    34,
    41,
    30,
    52,
    38,
    44,
    61,
    49,
    58
  ];
}
