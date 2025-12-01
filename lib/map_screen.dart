import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

/// Full screen map page displaying Google Maps
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? mapController;

  // Default location: Singapore (center)
  static const LatLng _center = LatLng(1.3521, 103.8198);

  // Set of markers to display on the map
  final Set<Marker> _markers = {};
  
  // Current location
  LatLng? _currentLocation;
  bool _isLoading = true;
  String _statusMessage = 'Getting your location...';

  @override
  void initState() {
    super.initState();
    _requestLocationAndNavigate();
  }

  /// Request location permission and get current location
  Future<void> _requestLocationAndNavigate() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _statusMessage = 'Location services are disabled';
          _isLoading = false;
        });
        _showLocationDialog('Location Services Disabled', 
            'Please enable location services to use this app.');
        return;
      }

      // Request location permission
      PermissionStatus permission = await Permission.location.request();
      
      if (permission.isGranted) {
        // Get current position
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        
        setState(() {
          _currentLocation = LatLng(position.latitude, position.longitude);
          _isLoading = false;
          _statusMessage = 'Location found!';
        });

        // Move camera to current location
        if (mapController != null) {
          mapController!.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(
                target: _currentLocation!,
                zoom: 15.0,
              ),
            ),
          );
        }

        // Add marker at current location
        _addCurrentLocationMarker();
        
      } else if (permission.isDenied) {
        setState(() {
          _statusMessage = 'Location permission denied';
          _isLoading = false;
        });
        _showLocationDialog('Permission Denied', 
            'Location permission is required to show your position on the map.');
      } else if (permission.isPermanentlyDenied) {
        setState(() {
          _statusMessage = 'Location permission permanently denied';
          _isLoading = false;
        });
        _showLocationDialog('Permission Permanently Denied', 
            'Please enable location permission in app settings.');
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Error getting location: $e';
        _isLoading = false;
      });
      print('Error getting location: $e');
    }
  }

  /// Add a marker at the current location
  void _addCurrentLocationMarker() {
    if (_currentLocation != null) {
      setState(() {
        _markers.add(
          Marker(
            markerId: const MarkerId('current_location'),
            position: _currentLocation!,
            infoWindow: const InfoWindow(
              title: 'You are here',
              snippet: 'Your current location',
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          ),
        );
      });
    }
  }

  /// Show dialog for location permission issues
  void _showLocationDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Open Settings'),
              onPressed: () {
                openAppSettings();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
    
    // If we already have the location, move camera to it
    if (_currentLocation != null) {
      controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: _currentLocation!,
            zoom: 15.0,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SG Toilet Finder'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          // Refresh location button
          IconButton(
            icon: const Icon(Icons.my_location),
            tooltip: 'Get current location',
            onPressed: () {
              setState(() {
                _isLoading = true;
                _statusMessage = 'Getting your location...';
              });
              _requestLocationAndNavigate();
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: _currentLocation ?? _center,
              zoom: _currentLocation != null ? 15.0 : 12.0,
            ),
            markers: _markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            mapType: MapType.normal,
            zoomControlsEnabled: true,
            compassEnabled: true,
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
    );
  }

  @override
  void dispose() {
    mapController?.dispose();
    super.dispose();
  }
}

