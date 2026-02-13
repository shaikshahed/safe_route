import 'package:flutter/material.dart';
import 'package:safe_route/features/ai/ai_chat_screen.dart';
import 'package:safe_route/features/ai/ai_chat_sheet.dart';
import 'package:safe_route/features/sos/contact_screen.dart';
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
      appBar: AppBar(
        title: const Text("SafeRoute"),
        backgroundColor: Colors.grey[800],
        actions: [
          // IconButton(
          //   onPressed: _openAIChat,
          //   icon: const Icon(Icons.auto_awesome),
          // ),
          GestureDetector(
            onTap: (){
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AIChatScreen(
                    police: _policeCount,
                    hospital: _hospitalCount,
                    gas: _gasCount,
                    distance: _selectedDistance,
                    duration: _selectedDuration,
                  ),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                // AI themed gradient (Deep Purple to Electric Blue)
                gradient: const LinearGradient(
                  colors: [Color(0xFF673AB7), Color(0xFF2196F3)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.purple.withOpacity(0.3),
                    blurRadius: 10,
                    spreadRadius: 2,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.auto_awesome, color: Colors.white, size: 18),
                  SizedBox(width: 2),
                  Text(
                    "AI",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight:
                          FontWeight.bold, // Extra bold for designer look
                      fontSize: 14,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(Icons.edit),
              tooltip: "Update Emergency Contact",
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ContactScreen(),
                  ),
                );

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Emergency contact updated"),
                  ),
                );
              },
            ),
          ),
        ],
      ),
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
            top: 5,
            left: 16,
            right: 16,
            child: _buildSearchBar(),
          ),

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

          // /// AI CHAT BUTTON
          // Positioned(
          //   bottom: 100, // slightly above SOS button
          //   right: 20,
          //   child: FloatingActionButton(
          //     backgroundColor: Colors.purple,
          //     onPressed: _openAIChat,
          //     child: const Icon(Icons.smart_toy),
          //   ),
          // ),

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

  // void _openAIChat() {
  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     builder: (_) => AIChatSheet(
  //       police: _policeCount,
  //       hospital: _hospitalCount,
  //       gas: _gasCount,
  //       distance: _selectedDistance,
  //       duration: _selectedDuration,
  //     ),
  //   );
  // }
}
