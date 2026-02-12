import 'dart:convert';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

class PoliceService {
  Future<String?> getNearestPolicePhone(LatLng currentLocation) async {
    final url = "https://maps.googleapis.com/maps/api/place/nearbysearch/json"
        "?location=${currentLocation.latitude},${currentLocation.longitude}"
        "&radius=2000"
        "&type=police"
        "&key=YOUR_API_KEY";

    final response = await http.get(Uri.parse(url));
    final data = json.decode(response.body);

    if (data["results"].isEmpty) return null;

    final placeId = data["results"][0]["place_id"];

    // Now get phone number using Place Details API
    final detailsUrl = "https://maps.googleapis.com/maps/api/place/details/json"
        "?place_id=$placeId"
        "&fields=formatted_phone_number"
        "&key=AIzaSyAj2ESkcXJvAAYhuy-_f1koygR_4iKEGNI";

    final detailsResponse = await http.get(Uri.parse(detailsUrl));
    final detailsData = json.decode(detailsResponse.body);

    return detailsData["result"]?["formatted_phone_number"];
  }
}
