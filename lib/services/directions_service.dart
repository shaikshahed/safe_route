// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:flutter_polyline_points/flutter_polyline_points.dart';

// class DirectionsService {
//   final String apiKey;

//   DirectionsService(this.apiKey);

//   Future<List<List<LatLng>>> getRoutes(
//       LatLng origin, LatLng destination) async {
//     String url = "https://maps.googleapis.com/maps/api/directions/json?"
//         "origin=${origin.latitude},${origin.longitude}"
//         "&destination=${destination.latitude},${destination.longitude}"
//         "&alternatives=true"
//         "&key=$apiKey";

//     final response = await http.get(Uri.parse(url));
//     final data = jsonDecode(response.body);
//     print("Directions API Response: $data");
//     if (data["routes"] == null || data["routes"].isEmpty) {
//       return [];
//     }

//     PolylinePoints polylinePoints = PolylinePoints();
//     List<List<LatLng>> allRoutes = [];

//     for (var route in data["routes"]) {
//       String encodedPolyline = route["overview_polyline"]["points"];

//       List<PointLatLng> result = polylinePoints.decodePolyline(encodedPolyline);

//       List<LatLng> polylineCoordinates = result
//           .map((point) => LatLng(point.latitude, point.longitude))
//           .toList();

//       allRoutes.add(polylineCoordinates);
//     }

//     return allRoutes;
//   }
// }

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';

class DirectionsService {
  final String apiKey;

  DirectionsService(this.apiKey);

  Future<List<Map<String, dynamic>>> getRoutesWithDetails(
      LatLng origin, LatLng destination) async {
    String url = "https://maps.googleapis.com/maps/api/directions/json?"
        "origin=${origin.latitude},${origin.longitude}"
        "&destination=${destination.latitude},${destination.longitude}"
        "&alternatives=true"
        "&key=$apiKey";

    final response = await http.get(Uri.parse(url));
    final data = jsonDecode(response.body);

    print("Directions API Response: $data");

    if (data["routes"] == null || data["routes"].isEmpty) {
      return [];
    }

    PolylinePoints polylinePoints = PolylinePoints();
    List<Map<String, dynamic>> allRoutes = [];

    for (var route in data["routes"]) {
      // 🔹 Get polyline
      String encodedPolyline = route["overview_polyline"]["points"];

      List<PointLatLng> result = polylinePoints.decodePolyline(encodedPolyline);

      List<LatLng> polylineCoordinates = result
          .map((point) => LatLng(point.latitude, point.longitude))
          .toList();

      // 🔹 Get distance & duration
      String distance = route["legs"][0]["distance"]["text"];
      String duration = route["legs"][0]["duration"]["text"];

      allRoutes.add({
        "points": polylineCoordinates,
        "distance": distance,
        "duration": duration,
      });
    }

    return allRoutes;
  }
}
