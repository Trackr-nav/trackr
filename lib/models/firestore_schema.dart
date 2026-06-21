/*
TRACKR - Firestore Database Schema Documentation

This file documents the structure of data stored in Firestore for the Trackr application.

=== MAIN COLLECTIONS ===

1. users/{userId}
   - Document structure for user accounts
   - Fields:
     * uid: String (Firebase Auth UID)
     * email: String (user email)
     * displayName: String (user's full name)
     * phoneNumber: String? (optional phone number)
     * photoURL: String? (profile picture URL)
     * createdAt: Timestamp
     * lastLogin: Timestamp
     * subscriptionType: String ('free' | 'premium')
     * isActive: bool (account status)
     * settings: Map<String, dynamic> (user preferences)

2. users/{userId}/vehicles/{vehicleId}
   - User-owned vehicles
   - Fields:
     * id: String (document ID)
     * vin: String (Vehicle Identification Number - UNIQUE)
     * make: String (manufacturer)
     * model: String (vehicle model)
     * year: String (manufacturing year)
     * licensePlate: String (license plate number)
     * name: String? (user-assigned name)
     * color: String? (vehicle color)
     * status: String ('active' | 'parked' | 'stolen' | 'maintenance' | 'inactive')
     * isTracking: bool (GPS tracking enabled)
     * latitude: double? (last known latitude)
     * longitude: double? (last known longitude)
     * currentAddress: String? (reverse geocoded address)
     * currentSpeed: double? (current speed in mph)
     * lastUpdate: Timestamp (last location update)
     * fuelLevel: double? (fuel percentage 0-100)
     * batteryLevel: double? (battery percentage 0-100)
     * totalDistance: double? (total distance traveled)
     * isMoving: bool? (whether vehicle is currently moving)
     * trackerImei: String? (IMEI of assigned GPS tracker device)
     * trackerStatus: String ('connected' | 'disconnected' | 'none')
     * lastTrackerUpdate: Timestamp? (last time tracker sent location)
     * ownerId: String (reference to user ID)
     * createdAt: Timestamp
     * updatedAt: Timestamp

3. public_vehicles/{vehicleId}
   - Public searchable vehicle database
   - Used for stolen car reports, sales listings, etc.
   - Fields:
     * vin: String (Vehicle Identification Number - UNIQUE)
     * make: String
     * model: String
     * year: String
     * licensePlate: String?
     * status: String ('stolen' | 'recovered' | 'for_sale' | 'sold' | 'active')
     * reportedAt: Timestamp
     * reportedBy: String? (reporting authority/user)
     * description: String? (additional details)
     * lastKnownLocation: GeoPoint?
     * images: List<String> (URLs to vehicle images)
     * contactInfo: String? (for sales/inquiries)
     * isVerified: bool (verified by authorities)
     * searchableFields: List<String> (for search optimization)

4. users/{userId}/vehicle_history/{historyId}
   - Vehicle location history and events
   - Fields:
     * vehicleId: String (reference to vehicle)
     * timestamp: Timestamp
     * latitude: double
     * longitude: double
     * speed: double?
     * address: String? (reverse geocoded)
     * heading: double? (direction in degrees, 0-360)
     * eventType: String ('location_update' | 'start_trip' | 'end_trip' | 'geofence_alert')
     * batteryLevel: double?
     * fuelLevel: double?

5. users/{userId}/geofences/{geofenceId}
   - User-defined geofences for alerts
   - Fields:
     * name: String (user-defined name)
     * centerLatitude: double
     * centerLongitude: double
     * radius: double (in meters)
     * vehicleIds: List<String> (vehicles to monitor)
     * alertType: String ('enter' | 'exit' | 'both')
     * isActive: bool
     * createdAt: Timestamp

6. users/{userId}/alerts/{alertId}
   - Alert notifications and history
   - Fields:
     * vehicleId: String
     * type: String ('geofence' | 'speed' | 'theft' | 'maintenance' | 'battery_low')
     * title: String
     * message: String
     * severity: String ('info' | 'warning' | 'critical')
     * timestamp: Timestamp
     * isRead: bool
     * location: GeoPoint?
     * metadata: Map<String, dynamic> (additional alert data)

7. devices/{imei}
   - GPS tracker device registry (keyed by IMEI)
   - Links physical tracker hardware to user vehicles
   - Fields:
     * imei: String (device IMEI number - UNIQUE, used as document ID)
     * userId: String (reference to owner user)
     * vehicleId: String (reference to assigned vehicle)
     * status: String ('active' | 'inactive' | 'pending')
     * lastSeen: Timestamp (last time device sent data)
     * createdAt: Timestamp

8. stolen_vehicles/{reportId}
   - Official stolen vehicle reports (used by Halo Alert system)
   - Publicly readable for community crowdsourced recovery
   - Fields:
     * vehicleId: String (reference to user vehicle if user-reported)
     * ownerId: String (userId of vehicle owner)
     * vin: String
     * licensePlate: String
     * make: String
     * model: String
     * year: String
     * color: String?
     * reportNumber: String? (police report number if law enforcement)
     * reportedDate: Timestamp
     * reportingAgency: String? (if law enforcement reported)
     * status: String ('active' | 'recovered' | 'closed')
     * lastSeenLocation: GeoPoint (last known location)
     * geohash: String (for proximity queries - generated from lastSeenLocation)
     * photoURL: String? (vehicle photo for identification)
     * description: String
     * contactInfo: String? (law enforcement contact)
   - Indexes:
     * (status, geohash) composite index for proximity detection

9. sightings/{sightingId}
   - Community-reported stolen vehicle sightings (Halo Alert system)
   - Allows users to report when they spot a stolen vehicle
   - Fields:
     * vehicleId: String (reference to stolen vehicle)
     * vin: String (vehicle VIN for matching)
     * reportedBy: String (userId of person reporting sighting)
     * reportedByName: String (display name of reporter)
     * location: GeoPoint (where vehicle was spotted)
     * timestamp: Timestamp (when sighting occurred)
     * photoURL: String? (photo of stolen vehicle if captured)
     * notes: String? (additional details from reporter)
     * confidence: String ('high' | 'medium' | 'low')
     * status: String ('pending' | 'verified' | 'dismissed')
   - Indexes:
     * (vehicleId, timestamp DESC) for showing sightings timeline
     * (status, timestamp DESC) for moderation queue

10. users/{userId}/alerts/{alertId}
   - User notification alerts (includes Halo Alert proximity notifications)
   - Fields:
     * type: String ('sighting' | 'geofence' | 'theft' | 'halo_alert' | 'maintenance' | etc.)
     * vehicleId: String (related vehicle if applicable)
     * title: String (alert title)
     * message: String (alert body)
     * severity: String ('info' | 'warning' | 'critical')
     * timestamp: Timestamp
     * isRead: bool
     * location: GeoPoint? (location where alert triggered)
     * photoURL: String? (associated image if any)
     * metadata: Map (additional type-specific data)
   - Indexes:
     * (isRead, timestamp DESC) for unread alerts feed

11. fcm_tokens/{userId}
   - Firebase Cloud Messaging tokens for push notifications
   - Fields:
     * token: String (FCM device token)
     * platform: String ('android' | 'ios' | 'web')
     * lastUpdated: Timestamp
   - Used by Cloud Functions to send Halo Alert push notifications

12. user_locations/{userId}
   - User's last known location — written by Flutter, queried by onVehicleLocationUpdate CF
   - Fields:
     * lat: double (latitude)
     * lng: double (longitude)
     * geohash: String (precision 7 ≈ 1.2km accuracy, for geohash-range queries)
     * lastUpdated: Timestamp
   - Written every time the user moves ≥10m (ProximityService)
   - Security: write = owner only, read = false (server-side only)

13. user_alerts/{userId}/alerts/{alertId}
   - Per-user personal alert inbox — written by onVehicleLocationUpdate CF
   - Fields:
     * type: String ('halo_alert' | 'amber_alert' | 'awareness_alert')
     * vehicleId: String
     * distance: double (meters at time of alert)
     * timestamp: Timestamp
     * isRead: bool
     * processed: bool (local notification shown)
     * vehicleMake: String (denormalized for display)
     * vehicleModel: String
     * vehiclePlate: String
     * vehicleColor: String
     * vehicleImageUrl: String
     * lastSeenLocation: GeoPoint
   - Security: read/write = owner only

14. alert_throttle/{userId}_{vehicleId}
   - Spam prevention — one document per user/vehicle pair
   - Fields:
     * userId: String
     * vehicleId: String
     * lastAlertType: String
     * lastAlertTime: Timestamp
     * expiresAt: Timestamp (lastAlertTime + 15 minutes)
   - Security: read/write = false (CF only via Admin SDK)
   - TTL policy: set Firestore TTL on expiresAt field

15. vehicle_analytics/{vehicleId}/trips/{tripId}
   - Individual trip data for analytics
   - Fields:
     * vehicleId: String
     * startTime: Timestamp
     * endTime: Timestamp?
     * startLocation: GeoPoint
     * endLocation: GeoPoint?
     * distance: double (in miles)
     * duration: int (in seconds)
     * avgSpeed: double
     * maxSpeed: double
     * fuelUsed: double?
     * route: List<GeoPoint> (simplified route points)

=== SECURITY RULES STRUCTURE ===

- Users can only read/write their own data under users/{userId}
- Public vehicle searches are open for read access
- Stolen vehicle reports require special authentication
- Admin users can access all collections for moderation
- Vehicle history is append-only for integrity
- devices/{imei}: Users can CRUD their own devices (userId match)
- TCP tracker server uses Firebase Admin SDK (bypasses all rules)

=== INDEXES REQUIRED ===

1. public_vehicles:
   - vin (ascending)
   - licensePlate (ascending)
   - make (ascending)
   - status (ascending)
   - Composite: status + make + model

2. users/{userId}/vehicles:
   - vin (ascending)
   - licensePlate (ascending)
   - status (ascending)
   - isTracking (ascending)

3. stolen_vehicles:
   - vin (ascending)
   - licensePlate (ascending)
   - status (ascending)
   - reportedDate (descending)

4. users/{userId}/vehicle_history:
   - Composite: vehicleId (ascending) + timestamp (descending)
   (Required for getVehicleTrail query)

5. devices:
   - No composite indexes needed (all lookups by document ID/IMEI)

=== DATA VALIDATION ===

- VIN numbers must be 17 characters and alphanumeric
- License plates vary by region but are validated
- Coordinates must be valid lat/lng values
- Status values are restricted to predefined enums
- All timestamps use Firestore server timestamps
- User data follows privacy regulations (GDPR, CCPA)

*/

// This file serves as documentation and doesn't contain executable code
// Actual Firestore rules would be defined in firestore.rules file
// Validation logic is implemented in the respective service classes

class FirestoreCollections {
  static const String users = 'users';
  static const String vehicles = 'vehicles';
  static const String publicVehicles = 'public_vehicles';
  static const String vehicleHistory = 'vehicle_history';
  static const String geofences = 'geofences';
  static const String alerts = 'alerts';
  static const String stolenVehicles = 'stolen_vehicles';
  static const String vehicleAnalytics = 'vehicle_analytics';
  static const String trips = 'trips';
  static const String devices = 'devices';

  // Amber Alert System (multi-tier proximity alerts)
  static const String userLocations = 'user_locations';
  static const String userAlerts = 'user_alerts';
  static const String alertThrottle = 'alert_throttle';
}

class AlertTierType {
  static const String haloAlert = 'halo_alert';       // <= 100m
  static const String amberAlert = 'amber_alert';     // 100m – 2km
  static const String awarenessAlert = 'awareness_alert'; // 2km – 10km
}

class TrackerStatus {
  static const String connected = 'connected';
  static const String disconnected = 'disconnected';
  static const String none = 'none';
}

class DeviceStatus {
  static const String active = 'active';
  static const String inactive = 'inactive';
  static const String pending = 'pending';
}

class VehicleStatus {
  static const String active = 'active';
  static const String parked = 'parked';
  static const String stolen = 'stolen';
  static const String recovered = 'recovered';
  static const String maintenance = 'maintenance';
  static const String inactive = 'inactive';
  static const String forSale = 'for_sale';
  static const String sold = 'sold';
}

class AlertType {
  static const String geofence = 'geofence';
  static const String speed = 'speed';
  static const String theft = 'theft';
  static const String maintenance = 'maintenance';
  static const String batteryLow = 'battery_low';
  static const String fuelLow = 'fuel_low';
}

class EventType {
  static const String locationUpdate = 'location_update';
  static const String startTrip = 'start_trip';
  static const String endTrip = 'end_trip';
  static const String geofenceAlert = 'geofence_alert';
  static const String speedAlert = 'speed_alert';
}