import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// iOS-specific map screen using native MKMapView from MapKit
/// Based on Apple's MKMapView: https://developer.apple.com/documentation/mapkit/mkmapview
class IOSMapScreen extends StatefulWidget {
  const IOSMapScreen({super.key});

  @override
  State<IOSMapScreen> createState() => _IOSMapScreenState();
}

class _IOSMapScreenState extends State<IOSMapScreen> {
  static const String viewType = 'sg_toilet_finder/mapkit';
  MethodChannel? _methodChannel;
  bool _isLoading = true;
  String _statusMessage = 'Loading map...';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SG Toilet Finder'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          // Map type selector
          PopupMenuButton<String>(
            icon: const Icon(Icons.layers),
            onSelected: (String type) {
              _setMapType(type);
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'standard',
                child: Text('Standard'),
              ),
              const PopupMenuItem<String>(
                value: 'satellite',
                child: Text('Satellite'),
              ),
              const PopupMenuItem<String>(
                value: 'hybrid',
                child: Text('Hybrid'),
              ),
            ],
          ),
          // Get current location button
          IconButton(
            icon: const Icon(Icons.my_location),
            tooltip: 'Get current location',
            onPressed: _getCurrentLocation,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Native iOS MapKit view
          if (defaultTargetPlatform == TargetPlatform.iOS)
            UiKitView(
              viewType: viewType,
              layoutDirection: TextDirection.ltr,
              creationParamsCodec: const StandardMessageCodec(),
              onPlatformViewCreated: _onPlatformViewCreated,
            )
          else
            Center(
              child: Text(
                'MapKit is only available on iOS',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          
          // Loading indicator
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: Center(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(_statusMessage),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addSampleMarker,
        icon: const Icon(Icons.add_location),
        label: const Text('Add Marker'),
      ),
    );
  }

  /// Called when the native platform view is created
  void _onPlatformViewCreated(int id) {
    _methodChannel = MethodChannel('${viewType}_$id');
    _methodChannel!.setMethodCallHandler(_handleMethodCall);
    
    setState(() {
      _isLoading = false;
      _statusMessage = 'Map loaded';
    });
    
    print('MapKit view created with ID: $id');
  }

  /// Handle method calls from native iOS code
  Future<dynamic> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onLocationUpdate':
        final args = call.arguments as Map;
        final lat = args['latitude'];
        final lng = args['longitude'];
        print('Location updated: $lat, $lng');
        
        setState(() {
          _statusMessage = 'Location: ${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
        });
        break;
        
      case 'onLocationPermissionGranted':
        print('Location permission granted');
        _showSnackBar('Location permission granted');
        break;
        
      case 'onLocationPermissionDenied':
        print('Location permission denied');
        _showSnackBar('Location permission denied. Please enable in Settings.');
        break;
        
      case 'onLocationError':
        final error = call.arguments as String;
        print('Location error: $error');
        _showSnackBar('Location error: $error');
        break;
        
      default:
        print('Unknown method: ${call.method}');
    }
  }

  /// Get current location from native code
  Future<void> _getCurrentLocation() async {
    if (_methodChannel == null) return;
    
    try {
      final result = await _methodChannel!.invokeMethod('getCurrentLocation');
      if (result != null) {
        final lat = result['latitude'];
        final lng = result['longitude'];
        print('Current location: $lat, $lng');
        _showSnackBar('Location: ${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}');
        
        // Center map on current location
        await _methodChannel!.invokeMethod('centerOnLocation', {
          'latitude': lat,
          'longitude': lng,
        });
      }
    } catch (e) {
      print('Error getting location: $e');
      _showSnackBar('Error getting location: $e');
    }
  }

  /// Set map type (standard, satellite, hybrid)
  Future<void> _setMapType(String type) async {
    if (_methodChannel == null) return;
    
    try {
      await _methodChannel!.invokeMethod('setMapType', {'type': type});
      _showSnackBar('Map type: $type');
    } catch (e) {
      print('Error setting map type: $e');
    }
  }

  /// Add a sample marker to the map
  Future<void> _addSampleMarker() async {
    if (_methodChannel == null) return;
    
    try {
      // Add marker at Singapore city center
      await _methodChannel!.invokeMethod('addMarker', {
        'latitude': 1.3521,
        'longitude': 103.8198,
        'title': 'Singapore City Center',
      });
      _showSnackBar('Marker added');
    } catch (e) {
      print('Error adding marker: $e');
      _showSnackBar('Error adding marker: $e');
    }
  }

  /// Show a snackbar message
  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _methodChannel?.setMethodCallHandler(null);
    super.dispose();
  }
}

