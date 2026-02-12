// import 'package:flutter/material.dart';
// import 'package:firebase_database/firebase_database.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';

// class TrackingScreen extends StatefulWidget {
//   final String trackingId;

//   const TrackingScreen({super.key, required this.trackingId});

//   @override
//   State<TrackingScreen> createState() => _TrackingScreenState();
// }

// class _TrackingScreenState extends State<TrackingScreen> {
//   GoogleMapController? _controller;
//   LatLng? _liveLocation;

//   @override
//   void initState() {
//     super.initState();

//     FirebaseDatabase.instance
//         .ref("live_tracking/${widget.trackingId}")
//         .onValue
//         .listen((event) {
//       final data = event.snapshot.value as Map?;

//       if (data != null) {
//         setState(() {
//           _liveLocation = LatLng(
//             data["lat"],
//             data["lng"],
//           );
//         });
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Live Tracking")),
//       body: _liveLocation == null
//           ? const Center(
//               child: CircularProgressIndicator(),
//             )
//           : GoogleMap(
//               initialCameraPosition: CameraPosition(
//                 target: _liveLocation!,
//                 zoom: 15,
//               ),
//               markers: {
//                 Marker(
//                   markerId: const MarkerId("live"),
//                   position: _liveLocation!,
//                 ),
//               },
//             ),
//     );
//   }
// }


import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:firebase_database/firebase_database.dart';

class TrackingScreen extends StatefulWidget {
  final String trackingId;

  const TrackingScreen({super.key, required this.trackingId});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  GoogleMapController? _mapController;
  LatLng? _currentLocation;
  late DatabaseReference _trackingRef;

  @override
  void initState() {
    super.initState();

    // _trackingRef =
    //     FirebaseDatabase.instance.ref("live_tracking/${widget.trackingId}");
    _trackingRef = FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL:
          "https://safe-route-project-default-rtdb.asia-southeast1.firebasedatabase.app",
    ).ref("live_tracking/${widget.trackingId}");

    _startListening();
  }

  void _startListening() {
    _trackingRef.onValue.listen((event) {
      final data = event.snapshot.value as Map?;

      if (data == null) return;

      final double lat = data["lat"];
      final double lng = data["lng"];

      final newLocation = LatLng(lat, lng);

      setState(() {
        _currentLocation = newLocation;
      });

      _mapController?.animateCamera(
        CameraUpdate.newLatLng(newLocation),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Live Tracking"),
      ),
      body: _currentLocation == null
          ? const Center(child: CircularProgressIndicator())
          : GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _currentLocation!,
                zoom: 16,
              ),
              markers: {
                Marker(
                  markerId: const MarkerId("tracked_user"),
                  position: _currentLocation!,
                )
              },
              onMapCreated: (controller) {
                _mapController = controller;
              },
            ),
    );
  }
}
