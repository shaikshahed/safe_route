// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:safe_route/features/map/map_screen.dart';
// import 'package:safe_route/features/sos/tracking_screen.dart';
// import 'package:safe_route/firebase_options.dart';
// import 'core/theme/app_theme.dart';
// import 'features/splash/splash_screen.dart';
// import 'package:app_links/app_links.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();

//   if (Firebase.apps.isEmpty) {
//     await Firebase.initializeApp(
//       options: DefaultFirebaseOptions.currentPlatform,
//     );
//   }

//   runApp(const ProviderScope(child: SafeRouteApp()));
// }

// class SafeRouteApp extends StatefulWidget {
//   const SafeRouteApp({super.key});

//   @override
//   State<SafeRouteApp> createState() => _SafeRouteAppState();
// }

// class _SafeRouteAppState extends State<SafeRouteApp> {
//   late final AppLinks _appLinks;
//   @override
//   void initState() {
//     super.initState();
//     initDeepLinkListener();
//   }

//   void initDeepLinkListener() async {
//     _appLinks = AppLinks();

//     // 🔹 When app is opened from closed state
//     final initialLink = await _appLinks.getInitialLinkString();
//     if (initialLink != null) {
//       _handleLink(initialLink);
//     }

//     // 🔹 When app is already running
//     _appLinks.stringLinkStream.listen((link) {
//       if (link != null) {
//         _handleLink(link);
//       }
//     });
//   }

//   // void _handleLink(String link) {
//   //   final uri = Uri.parse(link);

//   //   if (uri.pathSegments.contains("track")) {
//   //     final trackingId = uri.pathSegments.last;

//   //     Navigator.push(
//   //       context,
//   //       MaterialPageRoute(
//   //         builder: (_) => TrackingScreen(trackingId: trackingId),
//   //       ),
//   //     );
//   //   }
//   // }

//   void _handleLink(String link) {
//     final uri = Uri.parse(link);

//     if (uri.host == "track") {
//       final trackingId = uri.pathSegments.last;

//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => TrackingScreen(trackingId: trackingId),
//         ),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       home: const MapScreen(),
//     );
//   }
// }

// // 60:bd:2c:27:85:ad


import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safe_route/features/map/map_screen.dart';
import 'package:safe_route/features/sos/tracking_screen.dart';
import 'package:safe_route/firebase_options.dart';
import 'package:app_links/app_links.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  runApp(const ProviderScope(child: SafeRouteApp()));
}

class SafeRouteApp extends StatefulWidget {
  const SafeRouteApp({super.key});

  @override
  State<SafeRouteApp> createState() => _SafeRouteAppState();
}

class _SafeRouteAppState extends State<SafeRouteApp> {
  late final AppLinks _appLinks;

  @override
  void initState() {
    super.initState();
    _initDeepLinkListener();
  }

  void _initDeepLinkListener() async {
    _appLinks = AppLinks();

    // 🔹 When app opened from terminated state
    final initialUri = await _appLinks.getInitialLinkString();
    if (initialUri != null) {
      _handleLink(Uri.parse(initialUri));
    }

    // 🔹 When app already running
    _appLinks.uriLinkStream.listen((uri) {
      if (uri != null) {
        _handleLink(uri);
      }
    });
  }

  void _handleLink(Uri uri) {
    // Example link:
    // https://yourusername.github.io/track?id=UUID

    if (uri.path.contains("track")) {
      final trackingId = uri.queryParameters["id"];

      if (trackingId != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TrackingScreen(
              trackingId: trackingId,
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MapScreen(),
    );
  }
}
