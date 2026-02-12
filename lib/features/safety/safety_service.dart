import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart';

class SafetyService {
  final String apiKey;

  SafetyService(this.apiKey);

 Future<Map<String, int>> calculateSafetyDetails(
      List<LatLng> routePoints) async {
    int policeCount = 0;
    int hospitalCount = 0;
    int gasStationCount = 0;

    List<LatLng> sampledPoints = [];

    int step = routePoints.length ~/ 2; // 2 sample points
    if (step == 0) step = 1;

    for (int i = 0; i < routePoints.length; i += step) {
      sampledPoints.add(routePoints[i]);
    }

    for (LatLng point in sampledPoints) {
      // 🚓 POLICE
      String policeUrl =
          "https://maps.googleapis.com/maps/api/place/nearbysearch/json?"
          "location=${point.latitude},${point.longitude}"
          "&radius=600"
          "&type=police"
          "&key=$apiKey";

      final policeResponse = await http.get(Uri.parse(policeUrl));

      final policeData = jsonDecode(policeResponse.body);

      policeCount += (policeData["results"] as List).length;

      // 🏥 HOSPITAL
      String hospitalUrl =
          "https://maps.googleapis.com/maps/api/place/nearbysearch/json?"
          "location=${point.latitude},${point.longitude}"
          "&radius=600"
          "&type=hospital"
          "&key=$apiKey";

      final hospitalResponse = await http.get(Uri.parse(hospitalUrl));

      final hospitalData = jsonDecode(hospitalResponse.body);

      hospitalCount += (hospitalData["results"] as List).length;

      // ⛽ GAS STATION
      String gasUrl =
          "https://maps.googleapis.com/maps/api/place/nearbysearch/json?"
          "location=${point.latitude},${point.longitude}"
          "&radius=600"
          "&type=gas_station"
          "&key=$apiKey";

      final gasResponse = await http.get(Uri.parse(gasUrl));

      final gasData = jsonDecode(gasResponse.body);

      gasStationCount += (gasData["results"] as List).length;
    }

    int score = (policeCount * 5) + (hospitalCount * 3) + (gasStationCount * 2);

    return {
      "score": score,
      "police": policeCount,
      "hospital": hospitalCount,
      "gas": gasStationCount,
    };
  }
}
