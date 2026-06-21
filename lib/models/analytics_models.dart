import 'package:cloud_firestore/cloud_firestore.dart';

// Data point representing a single vehicle reading
class VehicleDataPoint {
  final String vehicleId;
  final DateTime timestamp;
  final double? latitude;
  final double? longitude;
  final double? speed;
  final double? acceleration;
  final double? fuelLevel;
  final double? batteryLevel;
  final double? distanceTraveled;
  final double? fuelConsumed;
  final double? energyConsumed;
  final bool? isMoving;
  final bool? isIdle;
  final String? status;

  VehicleDataPoint({
    required this.vehicleId,
    required this.timestamp,
    this.latitude,
    this.longitude,
    this.speed,
    this.acceleration,
    this.fuelLevel,
    this.batteryLevel,
    this.distanceTraveled,
    this.fuelConsumed,
    this.energyConsumed,
    this.isMoving,
    this.isIdle,
    this.status,
  });

  factory VehicleDataPoint.fromMap(Map<String, dynamic> map) {
    return VehicleDataPoint(
      vehicleId: map['vehicleId'] ?? '',
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      latitude: map['latitude']?.toDouble(),
      longitude: map['longitude']?.toDouble(),
      speed: map['speed']?.toDouble(),
      acceleration: map['acceleration']?.toDouble(),
      fuelLevel: map['fuelLevel']?.toDouble(),
      batteryLevel: map['batteryLevel']?.toDouble(),
      distanceTraveled: map['distanceTraveled']?.toDouble(),
      fuelConsumed: map['fuelConsumed']?.toDouble(),
      energyConsumed: map['energyConsumed']?.toDouble(),
      isMoving: map['isMoving'],
      isIdle: map['isIdle'],
      status: map['status'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'vehicleId': vehicleId,
      'timestamp': Timestamp.fromDate(timestamp),
      'latitude': latitude,
      'longitude': longitude,
      'speed': speed,
      'acceleration': acceleration,
      'fuelLevel': fuelLevel,
      'batteryLevel': batteryLevel,
      'distanceTraveled': distanceTraveled,
      'fuelConsumed': fuelConsumed,
      'energyConsumed': energyConsumed,
      'isMoving': isMoving,
      'isIdle': isIdle,
      'status': status,
    };
  }
}

// Date range for analytics queries
class DateRange {
  final DateTime start;
  final DateTime end;

  DateRange({
    required this.start,
    required this.end,
  });

  Duration get duration => end.difference(start);
  
  static DateRange today() {
    final now = DateTime.now();
    return DateRange(
      start: DateTime(now.year, now.month, now.day),
      end: now,
    );
  }

  static DateRange thisWeek() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    return DateRange(
      start: DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day),
      end: now,
    );
  }

  static DateRange thisMonth() {
    final now = DateTime.now();
    return DateRange(
      start: DateTime(now.year, now.month, 1),
      end: now,
    );
  }

  static DateRange last30Days() {
    final now = DateTime.now();
    return DateRange(
      start: now.subtract(const Duration(days: 30)),
      end: now,
    );
  }
}

// Fleet-wide analytics
class FleetAnalytics {
  final int totalVehicles;
  final int activeVehicles;
  final double totalDistance;
  final double averageSpeed;
  final double fuelEfficiency;
  final double energyEfficiency;
  final double utilizationRate;
  final double operatingCosts;
  final double distanceTrend; // Percentage change
  final double efficiencyTrend; // Percentage change
  final double costTrend; // Percentage change
  final DateRange dateRange;

  FleetAnalytics({
    required this.totalVehicles,
    required this.activeVehicles,
    required this.totalDistance,
    required this.averageSpeed,
    required this.fuelEfficiency,
    required this.energyEfficiency,
    required this.utilizationRate,
    required this.operatingCosts,
    required this.distanceTrend,
    required this.efficiencyTrend,
    required this.costTrend,
    required this.dateRange,
  });

  static FleetAnalytics empty() {
    return FleetAnalytics(
      totalVehicles: 0,
      activeVehicles: 0,
      totalDistance: 0,
      averageSpeed: 0,
      fuelEfficiency: 0,
      energyEfficiency: 0,
      utilizationRate: 0,
      operatingCosts: 0,
      distanceTrend: 0,
      efficiencyTrend: 0,
      costTrend: 0,
      dateRange: DateRange.today(),
    );
  }

  // Getters for formatted values
  String get formattedDistance => '${totalDistance.toStringAsFixed(1)} mi';
  String get formattedSpeed => '${averageSpeed.toStringAsFixed(1)} mph';
  String get formattedEfficiency => fuelEfficiency > 0 
      ? '${fuelEfficiency.toStringAsFixed(1)} mpg'
      : '${energyEfficiency.toStringAsFixed(1)} mi/kWh';
  String get formattedCosts => '\$${operatingCosts.toStringAsFixed(2)}';
  String get formattedUtilization => '${utilizationRate.toStringAsFixed(1)}%';
}

// Individual vehicle analytics
class VehicleAnalytics {
  final String vehicleId;
  final double totalDistance;
  final int drivingTime; // in minutes
  final int idleTime; // in minutes
  final double averageSpeed;
  final double maxSpeed;
  final double fuelEfficiency;
  final double energyEfficiency;
  final double safetyScore; // 0-100
  final int hardBrakingEvents;
  final int hardAccelerationEvents;
  final int speedingEvents;
  final DateRange dateRange;

  VehicleAnalytics({
    required this.vehicleId,
    required this.totalDistance,
    required this.drivingTime,
    required this.idleTime,
    required this.averageSpeed,
    required this.maxSpeed,
    required this.fuelEfficiency,
    required this.energyEfficiency,
    required this.safetyScore,
    required this.hardBrakingEvents,
    required this.hardAccelerationEvents,
    required this.speedingEvents,
    required this.dateRange,
  });

  static VehicleAnalytics empty() {
    return VehicleAnalytics(
      vehicleId: '',
      totalDistance: 0,
      drivingTime: 0,
      idleTime: 0,
      averageSpeed: 0,
      maxSpeed: 0,
      fuelEfficiency: 0,
      energyEfficiency: 0,
      safetyScore: 100,
      hardBrakingEvents: 0,
      hardAccelerationEvents: 0,
      speedingEvents: 0,
      dateRange: DateRange.today(),
    );
  }

  // Getters for formatted values
  String get formattedDistance => '${totalDistance.toStringAsFixed(1)} mi';
  String get formattedDrivingTime => '${(drivingTime / 60).toStringAsFixed(1)} hrs';
  String get formattedIdleTime => '${(idleTime / 60).toStringAsFixed(1)} hrs';
  String get formattedAverageSpeed => '${averageSpeed.toStringAsFixed(1)} mph';
  String get formattedMaxSpeed => '${maxSpeed.toStringAsFixed(1)} mph';
  String get formattedEfficiency => fuelEfficiency > 0 
      ? '${fuelEfficiency.toStringAsFixed(1)} mpg'
      : '${energyEfficiency.toStringAsFixed(1)} mi/kWh';
  String get formattedSafetyScore => '${safetyScore.toStringAsFixed(0)}/100';
  
  String get safetyRating {
    if (safetyScore >= 90) return 'Excellent';
    if (safetyScore >= 80) return 'Good';
    if (safetyScore >= 70) return 'Fair';
    if (safetyScore >= 60) return 'Poor';
    return 'Critical';
  }
}

// Real-time performance metrics
class PerformanceMetrics {
  final int activeVehicles;
  final double averageSpeed;
  final double currentFuelRate;
  final int activeAlerts;
  final DateTime timestamp;

  PerformanceMetrics({
    required this.activeVehicles,
    required this.averageSpeed,
    required this.currentFuelRate,
    required this.activeAlerts,
    required this.timestamp,
  });

  static PerformanceMetrics empty() {
    return PerformanceMetrics(
      activeVehicles: 0,
      averageSpeed: 0,
      currentFuelRate: 0,
      activeAlerts: 0,
      timestamp: DateTime.now(),
    );
  }
}

// Predictive insights
enum InsightType {
  maintenance,
  efficiency,
  safety,
  usage,
  cost,
}

enum InsightPriority {
  low,
  medium,
  high,
  critical,
}

class Insight {
  final InsightType type;
  final String title;
  final String description;
  final InsightPriority priority;
  final String estimatedImpact;
  final bool actionRequired;

  Insight({
    required this.type,
    required this.title,
    required this.description,
    required this.priority,
    required this.estimatedImpact,
    required this.actionRequired,
  });
}

// Usage pattern analysis
class UsagePatterns {
  final List<double> hourlyDistribution; // 24 hours
  final List<double> dailyDistribution; // 7 days
  final int peakUsageHour;
  final int mostActiveDay; // 0 = Monday, 6 = Sunday
  final double averageTripsPerDay;
  final int uniqueLocationsVisited;

  UsagePatterns({
    required this.hourlyDistribution,
    required this.dailyDistribution,
    required this.peakUsageHour,
    required this.mostActiveDay,
    required this.averageTripsPerDay,
    required this.uniqueLocationsVisited,
  });

  static UsagePatterns empty() {
    return UsagePatterns(
      hourlyDistribution: List.filled(24, 0),
      dailyDistribution: List.filled(7, 0),
      peakUsageHour: 0,
      mostActiveDay: 0,
      averageTripsPerDay: 0,
      uniqueLocationsVisited: 0,
    );
  }

  String get peakUsageTime => '${peakUsageHour.toString().padLeft(2, '0')}:00';
  
  String get mostActiveDayName {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[mostActiveDay];
  }
}

// Efficiency trends over time
class EfficiencyTrends {
  final List<double> weeklyEfficiency;
  final List<double> weeklyCosts;
  final List<double> weeklyDistance;
  final double efficiencyTrend; // Slope of trend line
  final double costTrend; // Slope of trend line
  final double bestEfficiencyWeek;
  final double worstEfficiencyWeek;

  EfficiencyTrends({
    required this.weeklyEfficiency,
    required this.weeklyCosts,
    required this.weeklyDistance,
    required this.efficiencyTrend,
    required this.costTrend,
    required this.bestEfficiencyWeek,
    required this.worstEfficiencyWeek,
  });

  static EfficiencyTrends empty() {
    return EfficiencyTrends(
      weeklyEfficiency: [],
      weeklyCosts: [],
      weeklyDistance: [],
      efficiencyTrend: 0,
      costTrend: 0,
      bestEfficiencyWeek: 0,
      worstEfficiencyWeek: 0,
    );
  }

  bool get isEfficiencyImproving => efficiencyTrend > 0;
  bool get areCostsIncreasing => costTrend > 0;
  
  String get efficiencyTrendDescription {
    if (efficiencyTrend > 0.1) return 'Improving';
    if (efficiencyTrend < -0.1) return 'Declining';
    return 'Stable';
  }
  
  String get costTrendDescription {
    if (costTrend > 1) return 'Increasing';
    if (costTrend < -1) return 'Decreasing';
    return 'Stable';
  }
}

// Chart data point for visualization
class ChartDataPoint {
  final DateTime timestamp;
  final double value;
  final String? label;

  ChartDataPoint({
    required this.timestamp,
    required this.value,
    this.label,
  });
}

// Comparison data for benchmarking
class ComparisonData {
  final String metric;
  final double currentValue;
  final double previousValue;
  final double industryAverage;
  final double fleetAverage;

  ComparisonData({
    required this.metric,
    required this.currentValue,
    required this.previousValue,
    required this.industryAverage,
    required this.fleetAverage,
  });

  double get changePercentage => previousValue != 0 
      ? ((currentValue - previousValue) / previousValue) * 100
      : 0;

  bool get isBetterThanIndustry => currentValue > industryAverage;
  bool get isBetterThanFleet => currentValue > fleetAverage;
  bool get isImproving => currentValue > previousValue;
}