import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/trackr_data.dart';

class VehicleProvider extends ChangeNotifier {
  List<TrackrVehicle> _vehicles = [];
  bool _loading = true;
  StreamSubscription<QuerySnapshot>? _sub;

  List<TrackrVehicle> get vehicles => _vehicles;
  bool get loading => _loading;

  VehicleProvider() {
    FirebaseAuth.instance.authStateChanges().listen((user) {
      _sub?.cancel();
      if (user == null) {
        _vehicles = [];
        _loading = false;
        notifyListeners();
        return;
      }
      _loading = true;
      notifyListeners();
      _sub = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('vehicles')
          .snapshots()
          .listen((snap) {
        _vehicles = snap.docs
            .map((d) => TrackrVehicle.fromMap(d.id, d.data()))
            .toList();
        _loading = false;
        notifyListeners();
      }, onError: (_) {
        _loading = false;
        notifyListeners();
      });
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
