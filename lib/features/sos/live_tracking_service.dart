import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';
import 'package:uuid/uuid.dart';

class LiveTrackingService {
  // final DatabaseReference _db = FirebaseDatabase.instance.ref();
  final DatabaseReference _db = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL:
        "https://safe-route-project-default-rtdb.asia-southeast1.firebasedatabase.app",
  ).ref();

  StreamSubscription<Position>? _positionStream;

  String? trackingId;

//   Future<String> startTracking() async {
//     trackingId = const Uuid().v4();

//     _positionStream = Geolocator.getPositionStream(
//       locationSettings: const LocationSettings(
//         accuracy: LocationAccuracy.high,
//         distanceFilter: 10,
//       ),
//     ).listen((Position position) {
//       _db.child("live_tracking/$trackingId").set({
//         "lat": position.latitude,
//         "lng": position.longitude,
//         "timestamp": DateTime.now().toIso8601String(),
//       });
//     });
// print("Writing to Firebase...");
//     print("Tracking ID: $trackingId");
//     return trackingId!;
//   }
Future<String> startTracking() async {
    final position = await Geolocator.getCurrentPosition();

    trackingId = const Uuid().v4();

    final db = FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL:
          "https://safe-route-project-default-rtdb.asia-southeast1.firebasedatabase.app",
    ).ref();

    // 🔥 WRITE FIRST LOCATION IMMEDIATELY
    await db.child("live_tracking/$trackingId").set({
      "lat": position.latitude,
      "lng": position.longitude,
      "timestamp": DateTime.now().toIso8601String(),
    });

    // Then start stream updates
    Geolocator.getPositionStream().listen((pos) {
      db.child("live_tracking/$trackingId").update({
        "lat": pos.latitude,
        "lng": pos.longitude,
        "timestamp": DateTime.now().toIso8601String(),
      });
    });

    return trackingId!;
  }

  void stopTracking() {
    _positionStream?.cancel();
  }
}
