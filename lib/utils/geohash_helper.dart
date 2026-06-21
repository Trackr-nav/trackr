import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';

/// Geohash utility functions for proximity queries
///
/// Generates geohash strings from GeoPoint coordinates for efficient
/// Firestore proximity queries in the Halo Alert system.
class GeohashHelper {
  /// Generate geohash from GeoPoint
  ///
  /// Converts a Firestore GeoPoint to a geohash string for indexing.
  /// Precision of 9 characters gives ~5m accuracy, perfect for our 20m radius.
  static String generateGeohash(GeoPoint geoPoint) {
    final geoFirePoint = GeoFirePoint(geoPoint);
    return geoFirePoint.geohash;
  }

  /// Generate geohash from lat/lng coordinates
  static String generateGeohashFromCoordinates(double latitude, double longitude) {
    final geoPoint = GeoPoint(latitude, longitude);
    return generateGeohash(geoPoint);
  }

  /// Get geohash bounds for radius search
  ///
  /// Returns [lower, upper] geohash bounds for a given radius in kilometers.
  /// Used for Firestore queries: where('geohash', '>=', lower).where('geohash', '<=', upper)
  static List<String> getGeohashBounds(GeoPoint center, double radiusInKm) {
    final geoFirePoint = GeoFirePoint(center);

    // For 20m = 0.02km radius, we need precision 8-9
    // GeoFlutterFire will handle this internally when querying
    // This is a simplified version for manual queries

    final geohash = geoFirePoint.geohash;

    // Calculate bounds (simplified - for production use GeoFlutterFire's query methods)
    final precision = radiusInKm < 0.1 ? 8 : 7; // Higher precision for smaller radius
    final truncatedHash = geohash.substring(0, precision);

    return [
      truncatedHash, // Lower bound
      '$truncatedHash~', // Upper bound (~ is after all alphanumeric chars)
    ];
  }

  /// Calculate distance between two GeoPoints in meters
  static double distanceBetween(GeoPoint point1, GeoPoint point2) {
    // Use Geolocator's distanceBetween for accurate calculations
    // This is a placeholder - import geolocator in the calling code
    return 0.0; // Placeholder
  }
}
