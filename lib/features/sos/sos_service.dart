import 'package:url_launcher/url_launcher.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class SosService {
  Future<void> triggerEmergency(
    String phoneNumber,
    LatLng location,
  ) async {
    final message = "🚨 EMERGENCY! I need help.\n"
        "My location:\n"
        "https://www.google.com/maps/search/?api=1&query="
        "${location.latitude},${location.longitude}";

    final Uri smsUri = Uri(
      scheme: 'sms',
      path: phoneNumber,
      queryParameters: {
        'body': message,
      },
    );

    await launchUrl(smsUri);
  }

 Future<void> sendTrackingLink(
    String phoneNumber,
    String trackingLink,
  ) async {
    final message = "🚨 EMERGENCY!\n\nTrack me live here:\n$trackingLink";

    final Uri smsUri = Uri(
      scheme: 'sms',
      path: phoneNumber,
      queryParameters: {
        'body': message,
      },
    );

    await launchUrl(smsUri);
  }
}
