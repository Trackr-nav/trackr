import 'dart:async';
import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/analytics_models.dart';
import 'auth_service.dart';

class AnalyticsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();

  // Cache for performance
  final Map<String, List<VehicleDataPoint>> _dataCache = {};
  final Map<String, DateTime> _cacheTimestamps = {};
  static const Duration _cacheExpiry = Duration(minutes: 5);

  /// Get comprehensive fleet analytics
  Future<FleetAnalytics> getFleetAnalytics({
    required DateRange dateRange,
    List<String>? vehicleIds,
  }) async {
    final userId = _authService.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    final vehicleData =
        await _getVehicleDataPoints(userId, dateRange, vehicleIds);

    return _calculateFleetAnalytics(vehicleData, dateRange);
  }

  /// Get individual vehicle analytics
  Future<VehicleAnalytics> getVehicleAnalytics({
    required String vehicleId,
    required DateRange dateRange,
  }) async {
    final userId = _authService.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    final vehicleData =
        await _getVehicleDataPoints(userId, dateRange, [vehicleId]);
    final dataForVehicle =
        vehicleData.where((d) => d.vehicleId == vehicleId).toList();

    return _calculateVehicleAnalytics(dataForVehicle, dateRange);
  }

  /// Get real-time performance metrics
  Stream<PerformanceMetrics> getRealtimeMetrics() async* {
    final userId = _authService.currentUser?.uid;
    if (userId == null) return;

    await for (final snapshot in _firestore
        .collection('users')
        .doc(userId)
        .collection('vehicle_data')
        .where('timestamp',
            isGreaterThan: DateTime.now().subtract(const Duration(minutes: 5)))
        .orderBy('timestamp', descending: true)
        .limit(100)
        .snapshots()) {
      final dataPoints = snapshot.docs
          .map((doc) => VehicleDataPoint.fromMap(doc.data()))
          .toList();

      yield _calculateRealtimeMetrics(dataPoints);
    }
  }

  /// Get predictive insights
  Future<List<Insight>> getPredictiveInsights(String vehicleId) async {
    final userId = _authService.currentUser?.uid;
    if (userId == null) return [];

    final historical = await _getVehicleDataPoints(
      userId,
      DateRange(
        start: DateTime.now().subtract(const Duration(days: 30)),
        end: DateTime.now(),
      ),
      [vehicleId],
    );

    return _generatePredictiveInsights(
        historical.where((d) => d.vehicleId == vehicleId).toList());
  }

  /// Get usage patterns analysis
  Future<UsagePatterns> getUsagePatterns({
    required String vehicleId,
    required DateRange dateRange,
  }) async {
    final userId = _authService.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    final data = await _getVehicleDataPoints(userId, dateRange, [vehicleId]);
    final vehicleData = data.where((d) => d.vehicleId == vehicleId).toList();

    return _analyzeUsagePatterns(vehicleData);
  }

  /// Get efficiency trends
  Future<EfficiencyTrends> getEfficiencyTrends({
    required String vehicleId,
    required DateRange dateRange,
  }) async {
    final userId = _authService.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    final data = await _getVehicleDataPoints(userId, dateRange, [vehicleId]);
    final vehicleData = data.where((d) => d.vehicleId == vehicleId).toList();

    return _calculateEfficiencyTrends(vehicleData);
  }

  // Private methods for calculations

  Future<List<VehicleDataPoint>> _getVehicleDataPoints(
    String userId,
    DateRange dateRange,
    List<String>? vehicleIds,
  ) async {
    final cacheKey =
        '${userId}_${dateRange.start}_${dateRange.end}_${vehicleIds?.join(',')}';

    // Check cache first
    if (_dataCache.containsKey(cacheKey)) {
      final cacheTime = _cacheTimestamps[cacheKey];
      if (cacheTime != null &&
          DateTime.now().difference(cacheTime) < _cacheExpiry) {
        return _dataCache[cacheKey]!;
      }
    }

    var query = _firestore
        .collection('users')
        .doc(userId)
        .collection('vehicle_data')
        .where('timestamp', isGreaterThanOrEqualTo: dateRange.start)
        .where('timestamp', isLessThanOrEqualTo: dateRange.end);

    if (vehicleIds != null && vehicleIds.isNotEmpty) {
      query = query.where('vehicleId', whereIn: vehicleIds);
    }

    final snapshot = await query.get();
    final dataPoints = snapshot.docs
        .map((doc) => VehicleDataPoint.fromMap(doc.data()))
        .toList();

    // Cache the results
    _dataCache[cacheKey] = dataPoints;
    _cacheTimestamps[cacheKey] = DateTime.now();

    return dataPoints;
  }

  FleetAnalytics _calculateFleetAnalytics(
      List<VehicleDataPoint> data, DateRange dateRange) {
    if (data.isEmpty) {
      return FleetAnalytics.empty();
    }

    // Group by vehicle
    final byVehicle = <String, List<VehicleDataPoint>>{};
    for (final point in data) {
      byVehicle.putIfAbsent(point.vehicleId, () => []).add(point);
    }

    // Calculate metrics
    final totalDistance = data.fold<double>(
        0, (total, point) => total + (point.distanceTraveled ?? 0));
    final totalFuelConsumed = data.fold<double>(
        0, (total, point) => total + (point.fuelConsumed ?? 0));
    final totalEnergyConsumed = data.fold<double>(
        0, (total, point) => total + (point.energyConsumed ?? 0));

    final drivingTimes = data.where((p) => p.isMoving == true).length;
    final totalDataPoints = data.length;
    final utilizationRate =
        totalDataPoints > 0 ? (drivingTimes / totalDataPoints) * 100 : 0.0;

    // Calculate average speeds
    final speedData =
        data.where((p) => p.speed != null && p.speed! > 0).toList();
    final averageSpeed = speedData.isNotEmpty
        ? speedData.fold<double>(0, (total, p) => total + p.speed!) /
            speedData.length
        : 0.0;

    // Calculate efficiency
    final fuelEfficiency = totalDistance > 0 && totalFuelConsumed > 0
        ? totalDistance / totalFuelConsumed
        : 0.0;

    final energyEfficiency = totalDistance > 0 && totalEnergyConsumed > 0
        ? totalDistance / totalEnergyConsumed
        : 0.0;

    // Calculate costs
    final estimatedFuelCost =
        totalFuelConsumed * 3.5; // $3.5 per gallon average
    final estimatedEnergyCost =
        totalEnergyConsumed * 0.12; // $0.12 per kWh average
    final totalOperatingCost = estimatedFuelCost + estimatedEnergyCost;

    // Active vehicles count
    final activeVehicles = byVehicle.keys.where((vehicleId) {
      final vehicleData = byVehicle[vehicleId]!;
      return vehicleData.any((p) => p.timestamp
          .isAfter(DateTime.now().subtract(const Duration(hours: 1))));
    }).length;

    // This would need historical comparison data - for now using simulation
    final distanceTrend =
        _calculateTrendPercentage(totalDistance, totalDistance * 0.95);
    final efficiencyTrend =
        _calculateTrendPercentage(fuelEfficiency, fuelEfficiency * 0.98);

    return FleetAnalytics(
      totalVehicles: byVehicle.length,
      activeVehicles: activeVehicles,
      totalDistance: totalDistance,
      averageSpeed: averageSpeed,
      fuelEfficiency: fuelEfficiency,
      energyEfficiency: energyEfficiency,
      utilizationRate: utilizationRate,
      operatingCosts: totalOperatingCost,
      distanceTrend: distanceTrend,
      efficiencyTrend: efficiencyTrend,
      costTrend: _calculateTrendPercentage(
          totalOperatingCost, totalOperatingCost * 1.02),
      dateRange: dateRange,
    );
  }

  VehicleAnalytics _calculateVehicleAnalytics(
      List<VehicleDataPoint> data, DateRange dateRange) {
    if (data.isEmpty) {
      return VehicleAnalytics.empty();
    }

    final totalDistance = data.fold<double>(
        0, (total, point) => total + (point.distanceTraveled ?? 0));
    final drivingTime = data.where((p) => p.isMoving == true).length *
        5; // Assuming 5-minute intervals

    final speedData =
        data.where((p) => p.speed != null && p.speed! > 0).toList();
    final averageSpeed = speedData.isNotEmpty
        ? speedData.fold<double>(0, (total, p) => total + p.speed!) /
            speedData.length
        : 0.0;

    final maxSpeed = speedData.isNotEmpty
        ? speedData.map((p) => p.speed!).reduce(math.max)
        : 0.0;

    // Calculate fuel/energy efficiency
    final fuelConsumed = data.fold<double>(
        0, (total, point) => total + (point.fuelConsumed ?? 0));
    final energyConsumed = data.fold<double>(
        0, (total, point) => total + (point.energyConsumed ?? 0));

    final fuelEfficiency = totalDistance > 0 && fuelConsumed > 0
        ? totalDistance / fuelConsumed
        : 0.0;

    // Driving behavior analysis
    final hardBrakingEvents =
        data.where((p) => (p.acceleration ?? 0) < -0.4).length;
    final hardAccelerationEvents =
        data.where((p) => (p.acceleration ?? 0) > 0.4).length;
    final speedingEvents = data.where((p) => (p.speed ?? 0) > 80).length;

    final safetyScore = _calculateSafetyScore(
        hardBrakingEvents, hardAccelerationEvents, speedingEvents, data.length);

    // Idle time analysis
    final idleTime =
        data.where((p) => p.isIdle == true).length * 5; // 5-minute intervals

    return VehicleAnalytics(
      vehicleId: data.first.vehicleId,
      totalDistance: totalDistance,
      drivingTime: drivingTime,
      idleTime: idleTime,
      averageSpeed: averageSpeed,
      maxSpeed: maxSpeed,
      fuelEfficiency: fuelEfficiency,
      energyEfficiency: totalDistance > 0 && energyConsumed > 0
          ? totalDistance / energyConsumed
          : 0.0,
      safetyScore: safetyScore,
      hardBrakingEvents: hardBrakingEvents,
      hardAccelerationEvents: hardAccelerationEvents,
      speedingEvents: speedingEvents,
      dateRange: dateRange,
    );
  }

  PerformanceMetrics _calculateRealtimeMetrics(
      List<VehicleDataPoint> recentData) {
    if (recentData.isEmpty) {
      return PerformanceMetrics.empty();
    }

    final activeVehicles = recentData.map((d) => d.vehicleId).toSet().length;
    final averageSpeed = recentData
            .where((d) => d.speed != null)
            .fold<double>(0, (total, d) => total + d.speed!) /
        math.max(1, recentData.where((d) => d.speed != null).length);

    final fuelRate = recentData
            .where((d) => d.fuelConsumed != null)
            .fold<double>(0, (total, d) => total + d.fuelConsumed!) /
        math.max(1, recentData.length);

    final alerts = recentData
        .where((d) =>
            (d.speed ?? 0) > 80 ||
            (d.acceleration?.abs() ?? 0) > 0.5 ||
            (d.fuelLevel ?? 100) < 20)
        .length;

    return PerformanceMetrics(
      activeVehicles: activeVehicles,
      averageSpeed: averageSpeed,
      currentFuelRate: fuelRate,
      activeAlerts: alerts,
      timestamp: DateTime.now(),
    );
  }

  List<Insight> _generatePredictiveInsights(List<VehicleDataPoint> historical) {
    final insights = <Insight>[];

    if (historical.isEmpty) return insights;

    // Maintenance prediction based on distance
    final totalDistance = historical.fold<double>(
        0, (total, p) => total + (p.distanceTraveled ?? 0));
    if (totalDistance > 4500) {
      // Approaching 5000 mile service
      insights.add(Insight(
        type: InsightType.maintenance,
        title: 'Maintenance Due Soon',
        description: 'Vehicle approaching 5,000-mile service interval',
        priority: InsightPriority.high,
        estimatedImpact: 'Prevent potential breakdowns',
        actionRequired: true,
      ));
    }

    // Fuel efficiency trends
    final recentEfficiency = _calculateRecentEfficiency(historical);
    final historicalEfficiency = _calculateHistoricalEfficiency(historical);

    if (recentEfficiency < historicalEfficiency * 0.9) {
      insights.add(Insight(
        type: InsightType.efficiency,
        title: 'Fuel Efficiency Declining',
        description:
            'Fuel efficiency decreased by ${((1 - recentEfficiency / historicalEfficiency) * 100).toStringAsFixed(1)}%',
        priority: InsightPriority.medium,
        estimatedImpact:
            'Potential cost increase of \$${((historicalEfficiency - recentEfficiency) * 50).toStringAsFixed(2)}/month',
        actionRequired: true,
      ));
    }

    // Usage pattern insights
    final peakUsageHour = _findPeakUsageHour(historical);
    if (peakUsageHour != null) {
      insights.add(Insight(
        type: InsightType.usage,
        title: 'Peak Usage Pattern Identified',
        description: 'Highest usage occurs at $peakUsageHour:00',
        priority: InsightPriority.low,
        estimatedImpact: 'Optimize scheduling to reduce traffic delays',
        actionRequired: false,
      ));
    }

    return insights;
  }

  UsagePatterns _analyzeUsagePatterns(List<VehicleDataPoint> data) {
    if (data.isEmpty) return UsagePatterns.empty();

    // Daily patterns
    final hourlyUsage = List.filled(24, 0.0);
    for (final point in data.where((p) => p.isMoving == true)) {
      hourlyUsage[point.timestamp.hour] += point.distanceTraveled ?? 0;
    }

    final peakHour = hourlyUsage.indexOf(hourlyUsage.reduce(math.max));

    // Weekly patterns
    final dailyUsage = List.filled(7, 0.0);
    for (final point in data.where((p) => p.isMoving == true)) {
      dailyUsage[point.timestamp.weekday - 1] += point.distanceTraveled ?? 0;
    }

    final mostActiveDay = dailyUsage.indexOf(dailyUsage.reduce(math.max));

    // Route analysis
    final uniqueLocations = data
        .where((p) => p.latitude != null && p.longitude != null)
        .map((p) =>
            '${p.latitude!.toStringAsFixed(3)},${p.longitude!.toStringAsFixed(3)}')
        .toSet()
        .length;

    return UsagePatterns(
      hourlyDistribution: hourlyUsage,
      dailyDistribution: dailyUsage,
      peakUsageHour: peakHour,
      mostActiveDay: mostActiveDay,
      averageTripsPerDay: data.length / 7,
      uniqueLocationsVisited: uniqueLocations,
    );
  }

  EfficiencyTrends _calculateEfficiencyTrends(List<VehicleDataPoint> data) {
    if (data.isEmpty) return EfficiencyTrends.empty();

    // Group data by week to show trends
    final weeklyData = <int, List<VehicleDataPoint>>{};
    for (final point in data) {
      final weekNumber = _getWeekNumber(point.timestamp);
      weeklyData.putIfAbsent(weekNumber, () => []).add(point);
    }

    final weeklyEfficiency = <double>[];
    final weeklyCosts = <double>[];
    final weeklyDistance = <double>[];

    for (final week in weeklyData.values) {
      final distance =
          week.fold<double>(0, (total, p) => total + (p.distanceTraveled ?? 0));
      final fuelConsumed =
          week.fold<double>(0, (total, p) => total + (p.fuelConsumed ?? 0));
      final cost = fuelConsumed * 3.5; // $3.5 per gallon

      weeklyDistance.add(distance);
      weeklyEfficiency
          .add(distance > 0 && fuelConsumed > 0 ? distance / fuelConsumed : 0);
      weeklyCosts.add(cost);
    }

    // Calculate trends
    final efficiencyTrend = _calculateLinearTrend(weeklyEfficiency);
    final costTrend = _calculateLinearTrend(weeklyCosts);

    return EfficiencyTrends(
      weeklyEfficiency: weeklyEfficiency,
      weeklyCosts: weeklyCosts,
      weeklyDistance: weeklyDistance,
      efficiencyTrend: efficiencyTrend,
      costTrend: costTrend,
      bestEfficiencyWeek:
          weeklyEfficiency.isNotEmpty ? weeklyEfficiency.reduce(math.max) : 0,
      worstEfficiencyWeek:
          weeklyEfficiency.isNotEmpty ? weeklyEfficiency.reduce(math.min) : 0,
    );
  }

  // Helper methods

  double _calculateTrendPercentage(double current, double previous) {
    if (previous == 0) return 0;
    return ((current - previous) / previous) * 100;
  }

  double _calculateSafetyScore(
      int hardBraking, int hardAcceleration, int speeding, int totalEvents) {
    if (totalEvents == 0) return 100;

    final violations = hardBraking + hardAcceleration + speeding;
    final violationRate = violations / totalEvents;

    return math.max(0, 100 - (violationRate * 200));
  }

  double _calculateRecentEfficiency(List<VehicleDataPoint> data) {
    final recentData = data
        .where((p) => p.timestamp
            .isAfter(DateTime.now().subtract(const Duration(days: 7))))
        .toList();

    if (recentData.isEmpty) return 0;

    final distance = recentData.fold<double>(
        0, (total, p) => total + (p.distanceTraveled ?? 0));
    final fuel =
        recentData.fold<double>(0, (total, p) => total + (p.fuelConsumed ?? 0));

    return fuel > 0 ? distance / fuel : 0;
  }

  double _calculateHistoricalEfficiency(List<VehicleDataPoint> data) {
    if (data.isEmpty) return 0;

    final distance =
        data.fold<double>(0, (total, p) => total + (p.distanceTraveled ?? 0));
    final fuel =
        data.fold<double>(0, (total, p) => total + (p.fuelConsumed ?? 0));

    return fuel > 0 ? distance / fuel : 0;
  }

  int? _findPeakUsageHour(List<VehicleDataPoint> data) {
    final hourlyUsage = List.filled(24, 0);

    for (final point in data.where((p) => p.isMoving == true)) {
      hourlyUsage[point.timestamp.hour]++;
    }

    if (hourlyUsage.every((usage) => usage == 0)) return null;

    return hourlyUsage.indexOf(hourlyUsage.reduce(math.max));
  }

  int _getWeekNumber(DateTime date) {
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays;
    return (dayOfYear / 7).ceil();
  }

  double _calculateLinearTrend(List<double> values) {
    if (values.length < 2) return 0;

    final n = values.length;
    final xSum = n * (n - 1) / 2;
    final ySum = values.reduce((a, b) => a + b);
    final xySum = values
        .asMap()
        .entries
        .fold<double>(0, (total, entry) => total + entry.key * entry.value);
    final xSquaredSum = n * (n - 1) * (2 * n - 1) / 6;

    final slope = (n * xySum - xSum * ySum) / (n * xSquaredSum - xSum * xSum);

    return slope;
  }
}
