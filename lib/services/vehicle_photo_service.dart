import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Logical photo slots for a vehicle. Extend with more angles later if needed.
enum VehiclePhotoSlot { front, back }

extension VehiclePhotoSlotX on VehiclePhotoSlot {
  String get key {
    switch (this) {
      case VehiclePhotoSlot.front:
        return 'front';
      case VehiclePhotoSlot.back:
        return 'back';
    }
  }

  String get label {
    switch (this) {
      case VehiclePhotoSlot.front:
        return 'Front';
      case VehiclePhotoSlot.back:
        return 'Back';
    }
  }

  /// Firestore field name storing the download URL for this slot.
  String get firestoreField {
    switch (this) {
      case VehiclePhotoSlot.front:
        return 'frontPhotoURL';
      case VehiclePhotoSlot.back:
        return 'backPhotoURL';
    }
  }
}

/// Handles picking and uploading vehicle photos. Photos are stored under
/// `vehicle_photos/{uid}/{vehicleId}_{slot}.jpg`, and a 'front'-slot upload
/// also maintains the legacy `photoURL` field for backwards compatibility.
class VehiclePhotoService {
  static final _picker = ImagePicker();

  static Future<XFile?> pickImage(BuildContext context) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: const Color(0xFF1A1F2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.photo_camera, color: Colors.white),
              title: const Text('Take Photo',
                  style: TextStyle(color: Colors.white)),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.white),
              title: const Text('Choose from Gallery',
                  style: TextStyle(color: Colors.white)),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );

    if (source == null) return null;

    return _picker.pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 80,
    );
  }

  static Future<File?> pickAsFile(BuildContext context) async {
    final file = await pickImage(context);
    if (file == null) return null;
    return File(file.path);
  }

  static Future<String> upload({
    required XFile file,
    required String vehicleId,
    VehiclePhotoSlot slot = VehiclePhotoSlot.front,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      throw StateError('Must be signed in to upload a vehicle photo.');
    }

    final ref = FirebaseStorage.instance
        .ref()
        .child('vehicle_photos')
        .child(uid)
        .child('${vehicleId}_${slot.key}.jpg');

    final bytes = await file.readAsBytes();
    await ref.putData(
      bytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return ref.getDownloadURL();
  }

  static Future<String> uploadFromPath({
    required String path,
    required String vehicleId,
    VehiclePhotoSlot slot = VehiclePhotoSlot.front,
  }) async {
    return upload(file: XFile(path), vehicleId: vehicleId, slot: slot);
  }

  /// Returns a Firestore-ready update map for a given slot. Keeps the legacy
  /// `photoURL` alias in sync when the front slot is written, so older UI that
  /// still reads `photoURL` (list cards, halo alert, etc.) keeps working.
  static Map<String, dynamic> firestoreUpdateFor({
    required VehiclePhotoSlot slot,
    required String url,
  }) {
    final update = <String, dynamic>{slot.firestoreField: url};
    if (slot == VehiclePhotoSlot.front) {
      update['photoURL'] = url;
    }
    return update;
  }

  /// Convenience: pick + upload + return the URL. Does NOT update Firestore —
  /// callers pair this with a Firestore write.
  static Future<String?> pickAndUpload({
    required BuildContext context,
    required String vehicleId,
    VehiclePhotoSlot slot = VehiclePhotoSlot.front,
  }) async {
    final file = await pickImage(context);
    if (file == null) return null;
    return upload(file: file, vehicleId: vehicleId, slot: slot);
  }
}
