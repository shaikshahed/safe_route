import 'package:flutter/material.dart';
import 'package:safe_route/features/sos/live_tracking_service.dart';
import 'package:safe_route/features/sos/sos_service.dart';
import 'package:safe_route/features/sos/tracking_screen.dart';
import '../safety/safety_service.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';

import '../../services/location_service.dart';
import '../../services/directions_service.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;

  final LocationService _locationService = LocationService();
  late DirectionsService _directionsService;
  late SafetyService _safetyService;
  int? _selectedSafetyScore;
  late SosService _sosService;
  final LiveTrackingService _liveTrackingService = LiveTrackingService();
  bool _isCalculating = false;
  int _policeCount = 0;
  int _hospitalCount = 0;
  int _gasCount = 0;

  LatLng? _currentLatLng;
  Set<Polyline> _polylines = {};
  final TextEditingController _searchController = TextEditingController();

  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(17.3850, 78.4867), // Temporary Hyderabad
    zoom: 12,
  );

  @override
  void initState() {
    super.initState();

    _directionsService =
        DirectionsService("AIzaSyAj2ESkcXJvAAYhuy-_f1koygR_4iKEGNI");

    _safetyService = SafetyService("AIzaSyAj2ESkcXJvAAYhuy-_f1koygR_4iKEGNI");
    _sosService = SosService(); // 👈 ADD THIS LINE
    // _liveTrackingService.startTracking();
    _loadCurrentLocation();
  }

  Future<void> _loadCurrentLocation() async {
    final position = await _locationService.getCurrentLocation();

    if (position == null) return;

    setState(() {
      _currentLatLng = LatLng(position.latitude, position.longitude);
    });

    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(_currentLatLng!, 15),
    );
  }

  Future<void> _searchDestination() async {
    if (_currentLatLng == null) return;
    if (_searchController.text.isEmpty) return;

    // 🔥 START LOADING
    setState(() {
      _isCalculating = true;
    });

    List<Location> locations =
        await locationFromAddress(_searchController.text);

    if (locations.isEmpty) {
      setState(() {
        _isCalculating = false;
      });
      return;
    }

    LatLng destination = LatLng(
      locations.first.latitude,
      locations.first.longitude,
    );

    final allRoutes =
        await _directionsService.getRoutes(_currentLatLng!, destination);

    if (allRoutes.isEmpty) {
      setState(() {
        _isCalculating = false;
      });
      return;
    }

    int bestScore = -1;
    int safestRouteIndex = 0;

    for (int i = 0; i < allRoutes.length; i++) {
      final details = await _safetyService.calculateSafetyDetails(allRoutes[i]);

      int score = details["score"] ?? 0;

      print("Route $i score: $score");
      print("Police: ${details["police"]}, "
          "Hospital: ${details["hospital"]}, "
          "Gas: ${details["gas"]}");

      if (score > bestScore) {
        bestScore = score;
        safestRouteIndex = i;

        _policeCount = details["police"] ?? 0;
        _hospitalCount = details["hospital"] ?? 0;
        _gasCount = details["gas"] ?? 0;
      }
    }

    print("Safest route index: $safestRouteIndex");
    _selectedSafetyScore = bestScore;

    setState(() {
      _polylines.clear();

      _polylines.add(
        Polyline(
          polylineId: const PolylineId("safest_route"),
          points: allRoutes[safestRouteIndex],
          width: 7,
          color: Colors.green,
        ),
      );

      // 🔥 STOP LOADING
      _isCalculating = false;
    });

    _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(
        _boundsFromLatLngList(allRoutes[safestRouteIndex]),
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

              if (_currentLatLng != null) {
                _mapController!.animateCamera(
                  CameraUpdate.newLatLngZoom(_currentLatLng!, 15),
                );
              }
            },
          ),
          if (_selectedSafetyScore != null)
            Positioned(
              bottom: 110,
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
                    const Text(
                      "Safest Route Selected",
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Text(
                    //   "Safety Score: $_selectedSafetyScore",
                    //   style: const TextStyle(color: Colors.white),
                    // ),
                    // const SizedBox(height: 6),
                    Text(
                      "🚓 Police: $_policeCount",
                      style: const TextStyle(color: Colors.white70),
                    ),
                    Text(
                      "🏥 Hospitals: $_hospitalCount",
                      style: const TextStyle(color: Colors.white70),
                    ),
                    Text(
                      "⛽ Gas Stations: $_gasCount",
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
          Positioned(
            top: 50,
            left: 16,
            right: 16,
            child: _buildSearchBar(),
          ),
          // Positioned(
          //   bottom: 30,
          //   right: 20,
          //   child: FloatingActionButton(
          //     backgroundColor: Colors.red,
          //     onPressed: () async {
          //       final trackingId = await _liveTrackingService.startTracking();

          //       final trackingLink = "https://yourapp.com/track/$trackingId";

          //       await _sosService.triggerEmergency(
          //         "+919100200708",
          //         _currentLatLng!,
          //       );

          //       ScaffoldMessenger.of(context).showSnackBar(
          //         const SnackBar(
          //           content: Text("Live tracking started!"),
          //         ),
          //       );
          //     },
          //     child: const Icon(Icons.sos),
          //   ),
          // ),
          Positioned(
            bottom: 30,
            right: 20,
            child: Column(
              children: [
                FloatingActionButton(
                  backgroundColor: Colors.blue,
                  heroTag: "track_btn",
                  onPressed: () async {
                    final trackingId =
                        await _liveTrackingService.startTracking();

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TrackingScreen(trackingId: trackingId),
                      ),
                    );
                  },
                  child: const Icon(Icons.visibility),
                ),
                const SizedBox(height: 12),
                FloatingActionButton(
                  backgroundColor: Colors.red,
                  heroTag: "sos_btn",
                  onPressed: () async {
                    if (_currentLatLng == null) return;

                    // // 1️⃣ Start live tracking
                    // final trackingId =
                    //     await _liveTrackingService.startTracking();

                    // // 2️⃣ Create tracking link
                    // final trackingLink = "saferoute://track/$trackingId";

                    // // 3️⃣ Send SMS with link
                    // await _sosService.sendTrackingLink(
                    //   "+918260073454", // change number later
                    //   trackingLink,
                    // );
                    final trackingId =
                        await _liveTrackingService.startTracking();

                    final trackingLink =
                        "https://shaikshahed.github.io/?id=$trackingId";

                    await _sosService.sendTrackingLink(
                      "+918260073454",
                      trackingLink,
                    );

                    // 4️⃣ Optional: open tracking screen for sender
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TrackingScreen(trackingId: trackingId),
                      ),
                    );

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("🚨 SOS Sent with Live Tracking"),
                      ),
                    );
                  },
                  child: const Icon(Icons.sos),
                ),
              ],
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
                      CircularProgressIndicator(
                        color: Colors.green,
                      ),
                      SizedBox(height: 12),
                      Text(
                        "Calculating Safest Route...",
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
}
