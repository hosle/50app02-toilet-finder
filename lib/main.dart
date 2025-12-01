import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'map_screen.dart';
import 'ios_map_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SG Toilet Finder',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      // Use native MKMapView on iOS, Google Maps on Android
      home: _getPlatformMapScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
  
  /// Returns platform-specific map screen
  /// iOS: Native MKMapView from MapKit
  /// Android: Google Maps
  Widget _getPlatformMapScreen() {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return const IOSMapScreen();
    } else {
      return const MapScreen();
    }
  }
}
