// import 'package:flutter/material.dart';
// import 'package:safe_route/features/sos/sos_service.dart';
// import 'package:safe_route/services/police_service.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:url_launcher/url_launcher.dart';
// import '../safety/safety_service.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:geocoding/geocoding.dart';

// import '../../services/location_service.dart';
// import '../../services/directions_service.dart';

// class MapScreen extends StatefulWidget {
//   const MapScreen({super.key});

//   @override
//   State<MapScreen> createState() => _MapScreenState();
// }

// class RouteOption {
//   final List<LatLng> points;
//   final int score;
//   final int police;
//   final int hospital;
//   final int gas;

//   RouteOption({
//     required this.points,
//     required this.score,
//     required this.police,
//     required this.hospital,
//     required this.gas,
//   });
// }
// class _MapScreenState extends State<MapScreen> {
//   GoogleMapController? _mapController;

//   final LocationService _locationService = LocationService();
//   late DirectionsService _directionsService;
//   late SafetyService _safetyService;
//   final PoliceService _policeService = PoliceService();
//   int? _selectedSafetyScore;
//   late SosService _sosService;
//   bool _isCalculating = false;
//   int _policeCount = 0;
//   int _hospitalCount = 0;
//   int _gasCount = 0;

//   List<RouteOption> _routeOptions = [];
//   int? _selectedRouteIndex;

//   LatLng? _currentLatLng;
//   Set<Polyline> _polylines = {};
//   final TextEditingController _searchController = TextEditingController();

//   static const CameraPosition _initialPosition = CameraPosition(
//     target: LatLng(17.3850, 78.4867), // Temporary Hyderabad
//     zoom: 12,
//   );

//   @override
//   void initState() {
//     super.initState();

//     _directionsService =
//         DirectionsService("AIzaSyAj2ESkcXJvAAYhuy-_f1koygR_4iKEGNI");

//     _safetyService = SafetyService("AIzaSyAj2ESkcXJvAAYhuy-_f1koygR_4iKEGNI");
//     _sosService = SosService(); // 👈 ADD THIS LINE
//     _loadCurrentLocation();
//   }

//   Future<void> _loadCurrentLocation() async {
//     final position = await _locationService.getCurrentLocation();

//     if (position == null) return;

//     setState(() {
//       _currentLatLng = LatLng(position.latitude, position.longitude);
//     });

//     _mapController?.animateCamera(
//       CameraUpdate.newLatLngZoom(_currentLatLng!, 15),
//     );
//   }

//   Future<void> _searchDestination() async {
//     if (_currentLatLng == null) return;
//     if (_searchController.text.isEmpty) return;

//     // 🔥 START LOADING
//     setState(() {
//       _isCalculating = true;
//     });

//     List<Location> locations =
//         await locationFromAddress(_searchController.text);

//     if (locations.isEmpty) {
//       setState(() {
//         _isCalculating = false;
//       });
//       return;
//     }

//     LatLng destination = LatLng(
//       locations.first.latitude,
//       locations.first.longitude,
//     );

//     final allRoutes =
//         await _directionsService.getRoutes(_currentLatLng!, destination);

//     if (allRoutes.isEmpty) {
//       setState(() {
//         _isCalculating = false;
//       });
//       return;
//     }

//     int bestScore = -1;
//     int safestRouteIndex = 0;

//     // for (int i = 0; i < allRoutes.length; i++) {
//     //   final details = await _safetyService.calculateSafetyDetails(allRoutes[i]);

//     //   int score = details["score"] ?? 0;

//     //   print("Route $i score: $score");
//     //   print("Police: ${details["police"]}, "
//     //       "Hospital: ${details["hospital"]}, "
//     //       "Gas: ${details["gas"]}");

//     //   if (score > bestScore) {
//     //     bestScore = score;
//     //     safestRouteIndex = i;

//     //     _policeCount = details["police"] ?? 0;
//     //     _hospitalCount = details["hospital"] ?? 0;
//     //     _gasCount = details["gas"] ?? 0;
//     //   }
//     // }

// _routeOptions.clear();

//     for (int i = 0; i < allRoutes.length; i++) {
//       final details = await _safetyService.calculateSafetyDetails(allRoutes[i]);

//       int score = details["score"] ?? 0;

//       _routeOptions.add(
//         RouteOption(
//           points: allRoutes[i],
//           score: score,
//           police: details["police"] ?? 0,
//           hospital: details["hospital"] ?? 0,
//           gas: details["gas"] ?? 0,
//         ),
//       );
//     }

// // Sort by safest (highest score)
//     _routeOptions.sort((a, b) => b.score.compareTo(a.score));

//     _selectedRouteIndex = 0;
//     print("Safest route index: $safestRouteIndex");
//     // _selectedSafetyScore = bestScore;

//     setState(() {
//       _polylines.clear();

//       _polylines.add(
//         Polyline(
//           polylineId: const PolylineId("safest_route"),
//           points: allRoutes[safestRouteIndex],
//           width: 7,
//           color: Colors.green,
//         ),
//       );

//       // 🔥 STOP LOADING
//       _isCalculating = false;
//     });

//     _mapController?.animateCamera(
//       CameraUpdate.newLatLngBounds(
//         _boundsFromLatLngList(allRoutes[safestRouteIndex]),
//         60,
//       ),
//     );
//   }

//   LatLngBounds _boundsFromLatLngList(List<LatLng> list) {
//     double x0 = list.first.latitude;
//     double x1 = list.first.latitude;
//     double y0 = list.first.longitude;
//     double y1 = list.first.longitude;

//     for (LatLng latLng in list) {
//       if (latLng.latitude > x1) x1 = latLng.latitude;
//       if (latLng.latitude < x0) x0 = latLng.latitude;
//       if (latLng.longitude > y1) y1 = latLng.longitude;
//       if (latLng.longitude < y0) y0 = latLng.longitude;
//     }

//     return LatLngBounds(
//       northeast: LatLng(x1, y1),
//       southwest: LatLng(x0, y0),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         children: [
//           GoogleMap(
//             initialCameraPosition: _initialPosition,
//             myLocationEnabled: true,
//             myLocationButtonEnabled: true,
//             polylines: _polylines,
//             onMapCreated: (controller) {
//               _mapController = controller;

//               if (_currentLatLng != null) {
//                 _mapController!.animateCamera(
//                   CameraUpdate.newLatLngZoom(_currentLatLng!, 15),
//                 );
//               }
//             },
//           ),
//           if (_selectedSafetyScore != null)
//             Positioned(
//               bottom: 110,
//               left: 20,
//               right: 20,
//               child: Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.black87,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       "Safest Route Selected",
//                       style: TextStyle(
//                         color: Colors.green,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     const SizedBox(height: 6),
//                     // Text(
//                     //   "Safety Score: $_selectedSafetyScore",
//                     //   style: const TextStyle(color: Colors.white),
//                     // ),
//                     // const SizedBox(height: 6),
//                     Text(
//                       "🚓 Police: $_policeCount",
//                       style: const TextStyle(color: Colors.white70),
//                     ),
//                     Text(
//                       "🏥 Hospitals: $_hospitalCount",
//                       style: const TextStyle(color: Colors.white70),
//                     ),
//                     Text(
//                       "⛽ Gas Stations: $_gasCount",
//                       style: const TextStyle(color: Colors.white70),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           Positioned(
//             top: 50,
//             left: 16,
//             right: 16,
//             child: _buildSearchBar(),
//           ),
//           Positioned(
//             bottom: 30,
//             left: 20,
//             child: FloatingActionButton(
//               backgroundColor: Colors.blue,
//              onPressed: () async {
//                 if (_currentLatLng == null) return;

//                 final policePhone =
//                     await _policeService.getNearestPolicePhone(_currentLatLng!);

//                 if (policePhone != null) {
//                   _openDialer(policePhone);
//                 } else {
//                   final prefs = await SharedPreferences.getInstance();
//                   final savedNumber = prefs.getString("emergency_number");

//                   if (savedNumber != null) {
//                     _openDialer(savedNumber);
//                   } else {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(
//                           content: Text("No emergency contact saved")),
//                     );
//                   }
//                 }
//               },
//               child: const Icon(Icons.call),
//             ),
//           ),
//           Positioned(
//             bottom: 30,
//             right: 20,
//             child: FloatingActionButton(
//               backgroundColor: Colors.red,
//               onPressed: () async {
//                 if (_currentLatLng == null) return;

//                 await _sosService.triggerEmergency(
//                   "+918260073454",
//                   _currentLatLng!,
//                 );
//               },
//               child: const Icon(Icons.sos),
//             ),
//           ),
//           if (_isCalculating)
//             Positioned.fill(
//               child: Container(
//                 color: Colors.black54,
//                 child: const Center(
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       CircularProgressIndicator(
//                         color: Colors.green,
//                       ),
//                       SizedBox(height: 12),
//                       Text(
//                         "Calculating Safest Route...",
//                         style: TextStyle(color: Colors.white),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSearchBar() {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       decoration: BoxDecoration(
//         color: Colors.grey[900],
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: TextField(
//               controller: _searchController,
//               style: const TextStyle(color: Colors.white),
//               decoration: const InputDecoration(
//                 hintText: "Enter destination...",
//                 hintStyle: TextStyle(color: Colors.white54),
//                 border: InputBorder.none,
//               ),
//             ),
//           ),
//           IconButton(
//             icon: const Icon(Icons.search, color: Colors.white),
//             onPressed: _searchDestination,
//           )
//         ],
//       ),
//     );
//   }

//   Future<void> _openDialer(String number) async {
//     final Uri phoneUri = Uri(scheme: 'tel', path: number);

//     if (await canLaunchUrl(phoneUri)) {
//       await launchUrl(
//         phoneUri,
//         mode: LaunchMode.externalApplication,
//       );
//     } else {
//       throw 'Could not open dialer';
//     }
//   }
// }

import 'package:flutter/material.dart';
import 'package:safe_route/features/sos/sos_service.dart';
import 'package:safe_route/services/police_service.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:url_launcher/url_launcher.dart';
// import '../safety/safety_service.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:geocoding/geocoding.dart';

// import '../../services/location_service.dart';
// import '../../services/directions_service.dart';

// class MapScreen extends StatefulWidget {
//   const MapScreen({super.key});

//   @override
//   State<MapScreen> createState() => _MapScreenState();
// }

// class RouteOption {
//   final List<LatLng> points;
//   final int score;
//   final int police;
//   final int hospital;
//   final int gas;

//   RouteOption({
//     required this.points,
//     required this.score,
//     required this.police,
//     required this.hospital,
//     required this.gas,
//   });
// }

// class _MapScreenState extends State<MapScreen> {
//   GoogleMapController? _mapController;

//   final LocationService _locationService = LocationService();
//   late DirectionsService _directionsService;
//   late SafetyService _safetyService;
//   final PoliceService _policeService = PoliceService();
//   late SosService _sosService;

//   bool _isCalculating = false;
//   bool _isRouteLocked = false; // 🔥 When user selects route

//   LatLng? _currentLatLng;
//   Set<Polyline> _polylines = {};

//   List<RouteOption> _routeOptions = [];
//   int? _selectedRouteIndex;

//   int _policeCount = 0;
//   int _hospitalCount = 0;
//   int _gasCount = 0;

//   final TextEditingController _searchController = TextEditingController();

//   static const CameraPosition _initialPosition = CameraPosition(
//     target: LatLng(17.3850, 78.4867),
//     zoom: 12,
//   );

//   @override
//   void initState() {
//     super.initState();

//     _directionsService =
//         DirectionsService("AIzaSyAj2ESkcXJvAAYhuy-_f1koygR_4iKEGNI");

//     _safetyService = SafetyService("AIzaSyAj2ESkcXJvAAYhuy-_f1koygR_4iKEGNI");

//     _sosService = SosService();

//     _loadCurrentLocation();
//   }

//   Future<void> _loadCurrentLocation() async {
//     final position = await _locationService.getCurrentLocation();
//     if (position == null) return;

//     _currentLatLng = LatLng(position.latitude, position.longitude);

//     _mapController?.animateCamera(
//       CameraUpdate.newLatLngZoom(_currentLatLng!, 15),
//     );
//   }

//   Future<void> _searchDestination() async {
//     if (_currentLatLng == null) return;
//     if (_searchController.text.isEmpty) return;

//     setState(() {
//       _isCalculating = true;
//       _isRouteLocked = false;
//     });

//     List<Location> locations =
//         await locationFromAddress(_searchController.text);

//     if (locations.isEmpty) {
//       setState(() => _isCalculating = false);
//       return;
//     }

//     LatLng destination = LatLng(
//       locations.first.latitude,
//       locations.first.longitude,
//     );

//     final allRoutes =
//         await _directionsService.getRoutes(_currentLatLng!, destination);

//     if (allRoutes.isEmpty) {
//       setState(() => _isCalculating = false);
//       return;
//     }

//     _routeOptions.clear();

//     for (int i = 0; i < allRoutes.length; i++) {
//       final details = await _safetyService.calculateSafetyDetails(allRoutes[i]);

//       _routeOptions.add(
//         RouteOption(
//           points: allRoutes[i],
//           score: details["score"] ?? 0,
//           police: details["police"] ?? 0,
//           hospital: details["hospital"] ?? 0,
//           gas: details["gas"] ?? 0,
//         ),
//       );
//     }

//     _routeOptions.sort((a, b) => b.score.compareTo(a.score));

//     setState(() {
//       _selectedRouteIndex = null;
//       _polylines.clear();
//       _isCalculating = false;
//     });
//   }

//   void _selectAndLockRoute(int index) {
//     final selected = _routeOptions[index];

//     setState(() {
//       _selectedRouteIndex = index;
//       _isRouteLocked = true; // 🔥 Hide route cards

//       _polylines.clear();
//       _polylines.add(
//         Polyline(
//           polylineId: const PolylineId("selected_route"),
//           points: selected.points,
//           width: 7,
//           color: index == 0 ? Colors.green : Colors.red,
//         ),
//       );

//       _policeCount = selected.police;
//       _hospitalCount = selected.hospital;
//       _gasCount = selected.gas;
//     });

//     _mapController?.animateCamera(
//       CameraUpdate.newLatLngBounds(
//         _boundsFromLatLngList(selected.points),
//         60,
//       ),
//     );
//   }

//   LatLngBounds _boundsFromLatLngList(List<LatLng> list) {
//     double x0 = list.first.latitude;
//     double x1 = list.first.latitude;
//     double y0 = list.first.longitude;
//     double y1 = list.first.longitude;

//     for (LatLng latLng in list) {
//       if (latLng.latitude > x1) x1 = latLng.latitude;
//       if (latLng.latitude < x0) x0 = latLng.latitude;
//       if (latLng.longitude > y1) y1 = latLng.longitude;
//       if (latLng.longitude < y0) y0 = latLng.longitude;
//     }

//     return LatLngBounds(
//       northeast: LatLng(x1, y1),
//       southwest: LatLng(x0, y0),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         children: [
//           GoogleMap(
//             initialCameraPosition: _initialPosition,
//             myLocationEnabled: true,
//             myLocationButtonEnabled: true,
//             polylines: _polylines,
//             onMapCreated: (controller) {
//               _mapController = controller;
//             },
//           ),

//           /// ROUTE CARDS (Disappear after selection)
//           if (_routeOptions.isNotEmpty && !_isRouteLocked)
//             Positioned(
//               bottom: 180,
//               left: 0,
//               right: 0,
//               child: SizedBox(
//                 height: 140,
//                 child: ListView.builder(
//                   scrollDirection: Axis.horizontal,
//                   itemCount: _routeOptions.length,
//                   itemBuilder: (context, index) {
//                     final route = _routeOptions[index];
//                     final isSafest = index == 0;

//                     return GestureDetector(
//                       onTap: () => _selectAndLockRoute(index),
//                       child: Container(
//                         width: 250,
//                         margin: const EdgeInsets.symmetric(horizontal: 8),
//                         padding: const EdgeInsets.all(12),
//                         decoration: BoxDecoration(
//                           color: isSafest ? Colors.green : Colors.red,
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               isSafest ? "Safest Route" : "Alternative Route",
//                               style: const TextStyle(
//                                   color: Colors.white,
//                                   fontWeight: FontWeight.bold),
//                             ),
//                             const SizedBox(height: 8),
//                             Text("Score: ${route.score}",
//                                 style: const TextStyle(color: Colors.white)),
//                             Text("🚓 ${route.police}",
//                                 style: const TextStyle(color: Colors.white)),
//                             Text("🏥 ${route.hospital}",
//                                 style: const TextStyle(color: Colors.white)),
//                             Text("⛽ ${route.gas}",
//                                 style: const TextStyle(color: Colors.white)),
//                           ],
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             ),

//           Positioned(
//             top: 50,
//             left: 16,
//             right: 16,
//             child: _buildSearchBar(),
//           ),

//           /// CALL BUTTON
//           // Positioned(
//           //   bottom: 30,
//           //   left: 20,
//           //   child: FloatingActionButton(
//           //     backgroundColor: Colors.blue,
//           //     onPressed: () async {
//           //       if (_currentLatLng == null) return;

//           //       final policePhone =
//           //           await _policeService.getNearestPolicePhone(_currentLatLng!);

//           //       if (policePhone != null) {
//           //         _openDialer(policePhone);
//           //       }
//           //     },
//           //     child: const Icon(Icons.call),
//           //   ),
//           // ),
//           Positioned(
//             bottom: 30,
//             left: 20,
//             child: FloatingActionButton(
//               backgroundColor: Colors.blue,
//               onPressed: () async {
//                 if (_currentLatLng == null) return;

//                 try {
//                   final policePhone = await _policeService
//                       .getNearestPolicePhone(_currentLatLng!);

//                   String? numberToCall;

//                   if (policePhone != null && policePhone.isNotEmpty) {
//                     numberToCall = policePhone;
//                   } else {
//                     final prefs = await SharedPreferences.getInstance();
//                     numberToCall = prefs.getString("emergency_number");
//                   }

//                   if (numberToCall != null && numberToCall.isNotEmpty) {
//                     _openDialer(numberToCall);
//                   } else {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(
//                         content: Text("No emergency number available"),
//                       ),
//                     );
//                   }
//                 } catch (e) {
//                   print("Call error: $e");
//                 }
//               },
//               child: const Icon(Icons.call),
//             ),
//           ),

//           /// SOS BUTTON
//           Positioned(
//             bottom: 30,
//             right: 20,
//             child: FloatingActionButton(
//               backgroundColor: Colors.red,
//               onPressed: () async {
//                 if (_currentLatLng == null) return;

//                 await _sosService.triggerEmergency(
//                   "+918260073454",
//                   _currentLatLng!,
//                 );
//               },
//               child: const Icon(Icons.sos),
//             ),
//           ),

//           if (_isCalculating)
//             const Positioned.fill(
//               child: Center(
//                 child: CircularProgressIndicator(
//                   color: Colors.green,
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSearchBar() {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       decoration: BoxDecoration(
//         color: Colors.grey[900],
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: TextField(
//               controller: _searchController,
//               style: const TextStyle(color: Colors.white),
//               decoration: const InputDecoration(
//                 hintText: "Enter destination...",
//                 hintStyle: TextStyle(color: Colors.white54),
//                 border: InputBorder.none,
//               ),
//             ),
//           ),
//           IconButton(
//             icon: const Icon(Icons.search, color: Colors.white),
//             onPressed: _searchDestination,
//           )
//         ],
//       ),
//     );
//   }

//   Future<void> _openDialer(String number) async {
//     final Uri phoneUri = Uri(scheme: 'tel', path: number);

//     if (await canLaunchUrl(phoneUri)) {
//       await launchUrl(
//         phoneUri,
//         mode: LaunchMode.externalApplication,
//       );
//     } else {
//       print("Could not launch dialer");
//     }
//   }
// }

import 'package:flutter/material.dart';
import 'package:safe_route/features/sos/sos_service.dart';
import 'package:safe_route/services/police_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../safety/safety_service.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';

import '../../services/location_service.dart';
import '../../services/directions_service.dart';

import 'dart:async';
import 'package:geolocator/geolocator.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class RouteOption {
  final List<LatLng> points;
  final int score;
  final int police;
  final int hospital;
  final int gas;
  final String distance;
  final String duration;

  RouteOption({
    required this.points,
    required this.score,
    required this.police,
    required this.hospital,
    required this.gas,
    required this.distance,
    required this.duration,
  });
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;

  final LocationService _locationService = LocationService();
  late DirectionsService _directionsService;
  late SafetyService _safetyService;
  final PoliceService _policeService = PoliceService();
  late SosService _sosService;

  bool _isCalculating = false;
  bool _isRouteLocked = false;

  LatLng? _currentLatLng;
  Set<Polyline> _polylines = {};

  List<RouteOption> _routeOptions = [];
  int? _selectedRouteIndex;
bool _isTracking = false;
  StreamSubscription<Position>? _positionStream;
  int _policeCount = 0;
  int _hospitalCount = 0;
  int _gasCount = 0;
  String _selectedDistance = "";
  String _selectedDuration = "";

  final TextEditingController _searchController = TextEditingController();

  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(17.3850, 78.4867),
    zoom: 12,
  );

  @override
  void initState() {
    super.initState();

    _directionsService =
        DirectionsService("AIzaSyAj2ESkcXJvAAYhuy-_f1koygR_4iKEGNI");

    _safetyService = SafetyService("AIzaSyAj2ESkcXJvAAYhuy-_f1koygR_4iKEGNI");

    _sosService = SosService();
    _loadCurrentLocation();
  }

  Future<void> _loadCurrentLocation() async {
    final position = await _locationService.getCurrentLocation();
    if (position == null) return;

    _currentLatLng = LatLng(position.latitude, position.longitude);

    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(_currentLatLng!, 15),
    );
  }

  Future<void> _searchDestination() async {
    if (_currentLatLng == null) return;
    if (_searchController.text.isEmpty) return;

    setState(() {
      _isCalculating = true;
      _isRouteLocked = false;
      _routeOptions.clear();
      _polylines.clear();
    });

    List<Location> locations =
        await locationFromAddress(_searchController.text);

    if (locations.isEmpty) {
      setState(() => _isCalculating = false);
      return;
    }

    LatLng destination = LatLng(
      locations.first.latitude,
      locations.first.longitude,
    );

    final allRoutes = await _directionsService.getRoutesWithDetails(
        _currentLatLng!, destination);

    if (allRoutes.isEmpty) {
      setState(() => _isCalculating = false);
      return;
    }

    for (var routeData in allRoutes) {
      final details =
          await _safetyService.calculateSafetyDetails(routeData["points"]);

      _routeOptions.add(
        RouteOption(
          points: routeData["points"],
          score: details["score"] ?? 0,
          police: details["police"] ?? 0,
          hospital: details["hospital"] ?? 0,
          gas: details["gas"] ?? 0,
          distance: routeData["distance"],
          duration: routeData["duration"],
        ),
      );
    }

    _routeOptions.sort((a, b) => b.score.compareTo(a.score));

    setState(() => _isCalculating = false);
  }

  void _selectAndLockRoute(int index) {
    final selected = _routeOptions[index];

    setState(() {
      _selectedRouteIndex = index;
      _isRouteLocked = true;

      _polylines.clear();
      _polylines.add(
        Polyline(
          polylineId: const PolylineId("selected_route"),
          points: selected.points,
          width: 7,
          color: index == 0 ? Colors.green : Colors.red,
        ),
      );

      _policeCount = selected.police;
      _hospitalCount = selected.hospital;
      _gasCount = selected.gas;
      _selectedDistance = selected.distance;
      _selectedDuration = selected.duration;
    });

    _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(
        _boundsFromLatLngList(selected.points),
        60,
      ),
    );
  }

  LatLngBounds _boundsFromLatLngList(List<LatLng> list) {
    double x0 = list.first.latitude;
    double x1 = list.first.latitude;
    double y0 = list.first.longitude;
    double y1 = list.first.longitude;

    for (LatLng latLng in list) {
      if (latLng.latitude > x1) x1 = latLng.latitude;
      if (latLng.latitude < x0) x0 = latLng.latitude;
      if (latLng.longitude > y1) y1 = latLng.longitude;
      if (latLng.longitude < y0) y0 = latLng.longitude;
    }

    return LatLngBounds(
      northeast: LatLng(x1, y1),
      southwest: LatLng(x0, y0),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: _initialPosition,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            polylines: _polylines,
            onMapCreated: (controller) {
              _mapController = controller;
            },
          ),

          /// ROUTE CARDS
          if (_routeOptions.isNotEmpty && !_isRouteLocked)
            Positioned(
              bottom: 180,
              left: 0,
              right: 0,
              child: SizedBox(
                height: 160,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _routeOptions.length,
                  itemBuilder: (context, index) {
                    final route = _routeOptions[index];
                    final isSafest = index == 0;

                    return GestureDetector(
                      onTap: () => _selectAndLockRoute(index),
                      child: Container(
                        width: 260,
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSafest ? Colors.green : Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isSafest ? "Safest Route" : "Alternative Route",
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            Text("Distance: ${route.distance}",
                                style: const TextStyle(color: Colors.white)),
                            Text("ETA: ${route.duration}",
                                style: const TextStyle(color: Colors.white)),
                            const SizedBox(height: 6),
                            Text("🚓 ${route.police}",
                                style: const TextStyle(color: Colors.white)),
                            Text("🏥 ${route.hospital}",
                                style: const TextStyle(color: Colors.white)),
                            Text("⛽ ${route.gas}",
                                style: const TextStyle(color: Colors.white)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

          Positioned(
            top: 50,
            left: 16,
            right: 16,
            child: _buildSearchBar(),
          ),

          /// SELECTED ROUTE INFO BOX
          // if (_isRouteLocked)
          //   Positioned(
          //     bottom: 120,
          //     left: 20,
          //     right: 20,
          //     child: Container(
          //       padding: const EdgeInsets.all(12),
          //       decoration: BoxDecoration(
          //         color: Colors.black87,
          //         borderRadius: BorderRadius.circular(12),
          //       ),
          //       child: Column(
          //         crossAxisAlignment: CrossAxisAlignment.start,
          //         children: [
          //           Text(
          //             _selectedRouteIndex == 0
          //                 ? "Safest Route Selected"
          //                 : "Alternative Route Selected",
          //             style: TextStyle(
          //               color: _selectedRouteIndex == 0
          //                   ? Colors.green
          //                   : Colors.red,
          //               fontWeight: FontWeight.bold,
          //             ),
          //           ),
          //           const SizedBox(height: 6),
          //           Text(
          //             "Distance: $_selectedDistance",
          //             style: const TextStyle(color: Colors.white),
          //           ),
          //           Text(
          //             "ETA: $_selectedDuration",
          //             style: const TextStyle(color: Colors.white),
          //           ),
          //         ],
          //       ),
          //     ),
          //   ),

/// SELECTED ROUTE INFO BOX
          if (_isRouteLocked)
            Positioned(
              bottom: 120,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Route Selected",
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text("Distance: $_selectedDistance",
                        style: const TextStyle(color: Colors.white)),
                    Text("ETA: $_selectedDuration",
                        style: const TextStyle(color: Colors.white)),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                      onPressed: _isTracking ? null : _startTracking,
                      child: Text(_isTracking ? "Tracking..." : "START"),
                    ),
                  ],
                ),
              ),
            ),
          /// CALL BUTTON
          Positioned(
            bottom: 30,
            left: 20,
            child: FloatingActionButton(
              backgroundColor: Colors.blue,
              onPressed: () async {
                if (_currentLatLng == null) return;

                final policePhone =
                    await _policeService.getNearestPolicePhone(_currentLatLng!);

                String? numberToCall;

                if (policePhone != null && policePhone.isNotEmpty) {
                  numberToCall = policePhone;
                } else {
                  final prefs = await SharedPreferences.getInstance();
                  numberToCall = prefs.getString("emergency_number");
                }

                if (numberToCall != null && numberToCall.isNotEmpty) {
                  _openDialer(numberToCall);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text("No emergency number available")),
                  );
                }
              },
              child: const Icon(Icons.call),
            ),
          ),

          /// SOS BUTTON
          /// SOS BUTTON
          Positioned(
            bottom: 30,
            right: 20,
            child: FloatingActionButton(
              backgroundColor: Colors.red,
              onPressed: () async {
                if (_currentLatLng == null) return;

                final prefs = await SharedPreferences.getInstance();
                final savedNumber = prefs.getString("emergency_number");

                if (savedNumber != null && savedNumber.isNotEmpty) {
                  await _sosService.triggerEmergency(
                    savedNumber,
                    _currentLatLng!,
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("No emergency contact saved"),
                    ),
                  );
                }
              },
              child: const Icon(Icons.sos),
            ),
          ),

          if (_isCalculating)
            Positioned.fill(
              child: Container(
                color: Colors.black54,
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Colors.green),
                      SizedBox(height: 12),
                      Text(
                        "Selecting best routes...",
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _startTracking() {
    setState(() {
      _isTracking = true;
    });

    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((Position position) {
      LatLng newPosition = LatLng(position.latitude, position.longitude);

      _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: newPosition,
            zoom: 17,
          ),
        ),
      );
    });
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: "Enter destination...",
                hintStyle: TextStyle(color: Colors.white54),
                border: InputBorder.none,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: _searchDestination,
          )
        ],
      ),
    );
  }

  Future<void> _openDialer(String number) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: number);

    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(
        phoneUri,
        mode: LaunchMode.externalApplication,
      );
    }
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    super.dispose();
  }
}
