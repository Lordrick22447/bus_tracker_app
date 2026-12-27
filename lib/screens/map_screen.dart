import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class MapScreen extends StatefulWidget {
  final String busId;    

  const MapScreen({super.key, required this.busId});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  // Where the map opens until the bus has sent a location.
  static const LatLng defaultCenter = LatLng(9.5716, 76.7870);

  LatLng? busLocation;
  LatLng? studentLocation;
  String? locationProblem;

  List<LatLng> routePoints = [];
  double? routeKm;
  double? routeMinutes;

  LatLng? _routedFrom;
  DateTime? _lastRouteRequest;
  bool _mapReady = false;

  final MapController _mapController = MapController();
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _busSubscription;

  @override
  void initState() {
    super.initState();
    listenToBusLocation();
    getStudentLocation();
  }

  @override
  void dispose() {
    _busSubscription?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  void listenToBusLocation() {
    _busSubscription = FirebaseFirestore.instance
        .collection('buses')
        .doc(widget.busId)
        .snapshots()
        .listen((snapshot) {
      final data = snapshot.data();
      final lat = data?['latitude'];
      final lng = data?['longitude'];
      if (!mounted || lat is! num || lng is! num) return;

      final location = LatLng(lat.toDouble(), lng.toDouble());
      if (location != busLocation) {
        setState(() => busLocation = location);
        if (_mapReady) _mapController.move(location, 16);
      }

      fetchRoute();
    });
  }

  Future<void> getStudentLocation() async {
    String? problem;
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        problem = "Turn on location to see distance and arrival time";
      } else {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }

        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          problem = "Allow location to see distance and arrival time";
        } else {
          final position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
            ),
          );
          if (!mounted) return;
          setState(() {
            studentLocation = LatLng(position.latitude, position.longitude);
          });
          fetchRoute();
          return;
        }
      }
    } catch (_) {
      problem = "Could not get your location";
    }

    if (!mounted) return;
    setState(() => locationProblem = problem);
  }

  Future<void> fetchRoute() async {
    final bus = busLocation;
    final student = studentLocation;
    if (bus == null || student == null || bus == _routedFrom) return;

    // The public route server is shared, so don't ask on every small move.
    final now = DateTime.now();
    final last = _lastRouteRequest;
    if (last != null && now.difference(last).inSeconds < 5) return;
    _lastRouteRequest = now;

    final url =
        'https://router.project-osrm.org/route/v1/driving/'
        '${bus.longitude},${bus.latitude};'
        '${student.longitude},${student.latitude}'
        '?overview=full&geometries=geojson';

    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 4));
      if (!mounted || response.statusCode != 200) return;

      final route = json.decode(response.body)['routes'][0];
      final coordinates = route['geometry']['coordinates'] as List;
      final points = coordinates
          .map((coord) => LatLng(
                (coord[1] as num).toDouble(),
                (coord[0] as num).toDouble(),
              ))
          .toList();
      final km = (route['distance'] as num) / 1000;
      final minutes = (route['duration'] as num) / 60;

      setState(() {
        routePoints = points;
        routeKm = km;
        routeMinutes = minutes;
        _routedFrom = bus;
      });
    } catch (_) {
      // No route right now: the next bus update tries again.
    }
  }

  /// Straight-line distance, used until a road route is available.
  double? get straightLineKm {
    final bus = busLocation;
    final student = studentLocation;
    if (bus == null || student == null) return null;
    return const Distance(roundResult: false)
        .as(LengthUnit.Kilometer, bus, student);
  }

  @override
  Widget build(BuildContext context) {
    final double? distanceKm = routeKm ?? straightLineKm;
    final double? etaMinutes =
        routeMinutes ?? (distanceKm == null ? null : distanceKm * 3);

    final String distanceText;
    final String etaText;
    if (busLocation == null) {
      distanceText = "Waiting for the bus's location";
      etaText = "The driver has not shared a location yet";
    } else if (distanceKm == null || etaMinutes == null) {
      distanceText = "Distance: -";
      etaText = locationProblem ?? "Finding your location...";
    } else {
      distanceText = "Distance: ${distanceKm.toStringAsFixed(2)} km";
      etaText = "Estimated Arrival: ${etaMinutes.ceil()} mins";
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Live Bus Location"),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: busLocation ?? defaultCenter,
              initialZoom: 15,
              onMapReady: () {
                _mapReady = true;
                final location = busLocation;
                if (location != null) _mapController.move(location, 16);
              },
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName:
                    'com.example.bus_tracker_app',
              ),
              if (routePoints.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: routePoints,
                      color: Colors.blue,
                      strokeWidth: 5,
                    ),
                  ],
                ),

              MarkerLayer(
                markers: [
                  if (busLocation != null)
                    Marker(
                      point: busLocation!,
                      width: 60,
                      height: 60,
                      child: const Icon(
                        Icons.directions_bus,
                        color: Colors.red,
                        size: 40,
                      ),
                    ),
                  if (studentLocation != null)
                    Marker(
                      point: studentLocation!,
                      width: 50,
                      height: 50,
                      child: const Icon(
                        Icons.person_pin_circle,
                        color: Colors.green,
                        size: 35,
                      ),
                    ),
                ],
              ),
            ],
          ),

          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    blurRadius: 10,
                    color: Colors.black12,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    distanceText,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    etaText,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}