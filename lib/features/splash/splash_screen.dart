// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:safe_route/features/sos/contact_screen.dart';
// import 'package:safe_route/features/map/map_screen.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});

//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen> {
//   @override
//   void initState() {
//     super.initState();
//     _checkEmergencyContact();
//   }

//   Future<void> _checkEmergencyContact() async {
//     await Future.delayed(const Duration(seconds: 2));

//     final prefs = await SharedPreferences.getInstance();
//     final savedNumber = prefs.getString("emergency_number");

//     if (!mounted) return;

//     if (savedNumber != null && savedNumber.isNotEmpty) {
//       // ✅ Go directly to MapScreen
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (_) => const MapScreen()),
//       );
//     } else {
//       // ❌ Go to ContactScreen
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (_) => const ContactScreen()),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return const Scaffold(
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.shield, size: 80, color: Color(0xFF00E676)),
//             SizedBox(height: 20),
//             Text(
//               "SafeRoute",
//               style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
//             ),
//             SizedBox(height: 8),
//             Text(
//               "Navigate Smart. Travel Safe.",
//               style: TextStyle(color: Colors.grey),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:safe_route/features/sos/contact_screen.dart';
import 'package:safe_route/features/map/map_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkEmergencyContact();
  }

  Future<void> _checkEmergencyContact() async {
    // Increased delay slightly to let the animation play
    await Future.delayed(const Duration(milliseconds: 2500));

    final prefs = await SharedPreferences.getInstance();
    final savedNumber = prefs.getString("emergency_number");

    if (!mounted) return;

    if (savedNumber != null && savedNumber.isNotEmpty) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MapScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ContactScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Colors.white, // Change background to match your animation
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // DotLottie animation view
            SizedBox(
              width: 300,
              height: 300,
              child: Lottie.asset(
                'assets/animations/safety_shield.json', // Your downloaded file
                width: 300,
                height: 300,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "SafeRoute",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00E676), // Use your brand green
              ),
            ),
            const Text(
              "Navigate Smart. Travel Safe.",
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
