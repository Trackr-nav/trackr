import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Vehicle Database Service
///
/// Provides VIN lookup and vehicle verification using multiple data sources:
/// 1. NHTSA (US vehicles) - Free, unlimited
/// 2. VINDecoder API - Global vehicles, 200 free requests/month
/// 3. Local Firestore cache for Nigerian vehicles
class VehicleDatabaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Lookup vehicle details by VIN
  ///
  /// Tries multiple sources in order:
  /// 1. Local Firestore cache
  /// 2. NHTSA API (for US vehicles)
  /// 3. VINDecoder API (for global vehicles)
  static Future<VehicleDetails?> lookupVIN(String vin) async {
    if (vin.length != 17) {
      debugPrint('[VehicleDB] Invalid VIN length: ${vin.length}');
      return null;
    }

    final vinUpper = vin.toUpperCase();

    // Try local cache first
    final cached = await _getCachedVehicle(vinUpper);
    if (cached != null) {
      debugPrint('[VehicleDB] Found in cache: $vinUpper');
      return cached;
    }

    // Try NHTSA API (free, unlimited)
    try {
      final nhtsaResult = await _lookupNHTSA(vinUpper);
      if (nhtsaResult != null) {
        await _cacheVehicle(vinUpper, nhtsaResult);
        return nhtsaResult;
      }
    } catch (e) {
      debugPrint('[VehicleDB] NHTSA lookup failed: $e');
    }

    // Try VINDecoder API (limited free tier)
    try {
      final vinDecoderResult = await _lookupVINDecoder(vinUpper);
      if (vinDecoderResult != null) {
        await _cacheVehicle(vinUpper, vinDecoderResult);
        return vinDecoderResult;
      }
    } catch (e) {
      debugPrint('[VehicleDB] VINDecoder lookup failed: $e');
    }

    debugPrint('[VehicleDB] No data found for VIN: $vinUpper');
    return null;
  }

  /// Lookup vehicle by license plate (Nigeria only)
  ///
  /// Searches local Firestore database of registered vehicles
  static Future<VehicleDetails?> lookupLicensePlate(String licensePlate) async {
    try {
      final plateUpper = licensePlate.toUpperCase().trim();

      final snapshot = await _firestore
          .collection('public_vehicles')
          .where('licensePlate', isEqualTo: plateUpper)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        debugPrint('[VehicleDB] License plate not found: $plateUpper');
        return null;
      }

      final data = snapshot.docs.first.data();
      return VehicleDetails.fromFirestore(data);
    } catch (e) {
      debugPrint('[VehicleDB] License plate lookup failed: $e');
      return null;
    }
  }

  /// Search for stolen vehicles by VIN or license plate
  static Future<StolenVehicleInfo?> checkIfStolen(String identifier) async {
    try {
      final query = identifier.toUpperCase().trim();

      // Search by VIN
      var snapshot = await _firestore
          .collection('stolen_vehicles')
          .where('vin', isEqualTo: query)
          .where('status', isEqualTo: 'active')
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return StolenVehicleInfo.fromFirestore(snapshot.docs.first.data());
      }

      // Search by license plate
      snapshot = await _firestore
          .collection('stolen_vehicles')
          .where('licensePlate', isEqualTo: query)
          .where('status', isEqualTo: 'active')
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return StolenVehicleInfo.fromFirestore(snapshot.docs.first.data());
      }

      return null;
    } catch (e) {
      debugPrint('[VehicleDB] Stolen vehicle check failed: $e');
      return null;
    }
  }

  /// Add vehicle to public database
  ///
  /// This allows other users to verify ownership and prevents duplicate registrations
  static Future<void> registerVehiclePublicly({
    required String userId,
    required String vin,
    required String licensePlate,
    required String make,
    required String model,
    required String year,
    String? color,
    String? engineNumber,
    GeoPoint? lastKnownLocation,
  }) async {
    try {
      final vinUpper = vin.toUpperCase();
      final plateUpper = licensePlate.toUpperCase();

      // Check if already registered
      final existing = await _firestore
          .collection('public_vehicles')
          .where('vin', isEqualTo: vinUpper)
          .limit(1)
          .get();

      if (existing.docs.isNotEmpty) {
        throw Exception('Vehicle already registered in public database');
      }

      await _firestore.collection('public_vehicles').doc(vinUpper).set({
        'vin': vinUpper,
        'licensePlate': plateUpper,
        'make': make,
        'model': model,
        'year': year,
        'color': color,
        'engineNumber': engineNumber,
        'userId': userId,
        'registeredAt': FieldValue.serverTimestamp(),
        'lastKnownLocation': lastKnownLocation,
        'verified': false, // Admin verification pending
      });

      debugPrint('[VehicleDB] Vehicle registered: $vinUpper');
    } catch (e) {
      debugPrint('[VehicleDB] Public registration failed: $e');
      rethrow;
    }
  }

  // --- Private Helper Methods ---

  static Future<VehicleDetails?> _getCachedVehicle(String vin) async {
    try {
      final doc = await _firestore
          .collection('vehicle_database_cache')
          .doc(vin)
          .get();

      if (!doc.exists) return null;

      final data = doc.data()!;
      final cachedAt = (data['cachedAt'] as Timestamp).toDate();

      // Cache expires after 30 days
      if (DateTime.now().difference(cachedAt).inDays > 30) {
        return null;
      }

      return VehicleDetails.fromFirestore(data);
    } catch (e) {
      debugPrint('[VehicleDB] Cache read error: $e');
      return null;
    }
  }

  static Future<void> _cacheVehicle(String vin, VehicleDetails details) async {
    try {
      await _firestore
          .collection('vehicle_database_cache')
          .doc(vin)
          .set({
        'vin': vin,
        'make': details.make,
        'model': details.model,
        'year': details.year,
        'bodyType': details.bodyType,
        'engineType': details.engineType,
        'transmission': details.transmission,
        'fuelType': details.fuelType,
        'manufacturer': details.manufacturer,
        'cachedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('[VehicleDB] Cache write error: $e');
    }
  }

  /// NHTSA Vehicle API (US vehicles only, free unlimited)
  static Future<VehicleDetails?> _lookupNHTSA(String vin) async {
    try {
      final url = 'https://vpic.nhtsa.dot.gov/api/vehicles/DecodeVin/$vin?format=json';
      final response = await http.get(Uri.parse(url)).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode != 200) {
        return null;
      }

      final data = json.decode(response.body);
      final results = data['Results'] as List;

      if (results.isEmpty) return null;

      // Extract key fields
      String? make, model, year, bodyType, engineType, manufacturer;

      for (final item in results) {
        final variable = item['Variable'] as String?;
        final value = item['Value'] as String?;

        if (value == null || value.isEmpty) continue;

        switch (variable) {
          case 'Make':
            make = value;
            break;
          case 'Model':
            model = value;
            break;
          case 'Model Year':
            year = value;
            break;
          case 'Body Class':
            bodyType = value;
            break;
          case 'Engine Model':
            engineType = value;
            break;
          case 'Manufacturer Name':
            manufacturer = value;
            break;
        }
      }

      if (make == null || model == null) {
        return null;
      }

      debugPrint('[VehicleDB] NHTSA found: $make $model $year');

      return VehicleDetails(
        vin: vin,
        make: make,
        model: model,
        year: year ?? 'Unknown',
        bodyType: bodyType,
        engineType: engineType,
        manufacturer: manufacturer,
      );
    } catch (e) {
      debugPrint('[VehicleDB] NHTSA API error: $e');
      return null;
    }
  }

  /// VINDecoder API (Global vehicles, 200 free requests/month)
  static Future<VehicleDetails?> _lookupVINDecoder(String vin) async {
    try {
      // NOTE: Replace with actual API key from https://vindecoder.eu
      const apiKey = 'YOUR_VINDECODER_API_KEY';

      if (apiKey == 'YOUR_VINDECODER_API_KEY') {
        debugPrint('[VehicleDB] VINDecoder API key not configured');
        return null;
      }

      final url = 'https://api.vindecoder.eu/3.2/$apiKey/decode/$vin.json';
      final response = await http.get(Uri.parse(url)).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode != 200) {
        return null;
      }

      final data = json.decode(response.body);

      if (data['success'] != true) {
        return null;
      }

      final decode = data['decode'][0];

      return VehicleDetails(
        vin: vin,
        make: decode['make'] ?? 'Unknown',
        model: decode['model'] ?? 'Unknown',
        year: decode['years']?.toString() ?? 'Unknown',
        bodyType: decode['body'] ?? '',
        engineType: decode['engine'] ?? '',
        manufacturer: decode['manufacturer'] ?? '',
      );
    } catch (e) {
      debugPrint('[VehicleDB] VINDecoder API error: $e');
      return null;
    }
  }
}

/// Vehicle details from database lookup
class VehicleDetails {
  final String vin;
  final String make;
  final String model;
  final String year;
  final String? bodyType;
  final String? engineType;
  final String? transmission;
  final String? fuelType;
  final String? manufacturer;

  VehicleDetails({
    required this.vin,
    required this.make,
    required this.model,
    required this.year,
    this.bodyType,
    this.engineType,
    this.transmission,
    this.fuelType,
    this.manufacturer,
  });

  factory VehicleDetails.fromFirestore(Map<String, dynamic> data) {
    return VehicleDetails(
      vin: data['vin'] ?? '',
      make: data['make'] ?? 'Unknown',
      model: data['model'] ?? 'Unknown',
      year: data['year']?.toString() ?? 'Unknown',
      bodyType: data['bodyType'],
      engineType: data['engineType'],
      transmission: data['transmission'],
      fuelType: data['fuelType'],
      manufacturer: data['manufacturer'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'vin': vin,
      'make': make,
      'model': model,
      'year': year,
      'bodyType': bodyType,
      'engineType': engineType,
      'transmission': transmission,
      'fuelType': fuelType,
      'manufacturer': manufacturer,
    };
  }
}

/// Stolen vehicle information
class StolenVehicleInfo {
  final String vehicleId;
  final String vin;
  final String licensePlate;
  final String make;
  final String model;
  final String year;
  final DateTime reportedDate;
  final GeoPoint? lastSeenLocation;

  StolenVehicleInfo({
    required this.vehicleId,
    required this.vin,
    required this.licensePlate,
    required this.make,
    required this.model,
    required this.year,
    required this.reportedDate,
    this.lastSeenLocation,
  });

  factory StolenVehicleInfo.fromFirestore(Map<String, dynamic> data) {
    return StolenVehicleInfo(
      vehicleId: data['vehicleId'] ?? '',
      vin: data['vin'] ?? '',
      licensePlate: data['licensePlate'] ?? '',
      make: data['make'] ?? 'Unknown',
      model: data['model'] ?? 'Unknown',
      year: data['year']?.toString() ?? 'Unknown',
      reportedDate: (data['reportedDate'] as Timestamp).toDate(),
      lastSeenLocation: data['lastSeenLocation'] as GeoPoint?,
    );
  }
}
