import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';

class DriverScreen extends StatefulWidget {
  final String busId;
  final String? driverEmail;

  const DriverScreen({
    super.key,
    required this.busId,
    this.driverEmail,
  });

  @override
  State<DriverScreen> createState() => _DriverScreenState();
}

class _DriverScreenState extends State<DriverScreen> {
  bool isTracking = false;
  bool isStarting = false;
  StreamSubscription<Position>? positionStream;
  Timer? heartbeat;

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// Returns null when location can be used, otherwise the reason it can't.
  Future<String?> checkLocationAccess() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return "Please turn on location (GPS) first";
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      return "Location is blocked. Allow it in the phone's app settings";
    }
    if (permission == LocationPermission.denied) {
      return "Location permission is needed to start tracking";
    }
    return null;
  }

  DocumentReference<Map<String, dynamic>> get busRef =>
      FirebaseFirestore.instance.collection('buses').doc(widget.busId);

  // Bus and driver are written together so their status always matches.
  void saveStatus({required bool online}) {
    final email = widget.driverEmail ?? '';
    final batch = FirebaseFirestore.instance.batch();

    if (email.isNotEmpty) {
      batch.set(
        FirebaseFirestore.instance.collection('drivers').doc(email),
        {
          'status': online ? 'online' : 'offline',
          'busId': online ? widget.busId : '',
        },
        SetOptions(merge: true),
      );
    }

    batch.set(
      busRef,
      {
        'driver': online ? email : '',
        'isOnline': online,
        if (online) 'timestamp': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    batch.commit();
  }

  Future<void> startTracking() async {
    setState(() => isStarting = true);

    String? problem;
    try {
      problem = await checkLocationAccess();
    } catch (_) {
      problem = "Could not access location. Please try again";
    }

    if (!mounted) return;
    setState(() => isStarting = false);

    if (problem != null) {
      showMessage(problem);
      return;
    }

    saveStatus(online: true);

    positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 3,
      ),
    ).listen(
      (Position position) {
        busRef.set({
          'latitude': position.latitude,
          'longitude': position.longitude,
          'timestamp': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      },
      onError: (_) {
        if (!mounted || !isTracking) return;
        stopTracking();
        setState(() => isTracking = false);
        showMessage("Tracking stopped: location is unavailable");
      },
    );

    // A stopped bus sends no new positions, so keep its timestamp fresh.
    heartbeat = Timer.periodic(const Duration(seconds: 30), (_) {
      busRef.set({
        'timestamp': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });

    setState(() => isTracking = true);
  }

  void stopTracking() {
    positionStream?.cancel();
    positionStream = null;
    heartbeat?.cancel();
    heartbeat = null;
    saveStatus(online: false);
  }

  @override
  void dispose() {
    if (isTracking) stopTracking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      appBar: AppBar(
        title: const Text("Driver Panel"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),

      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [

              Icon(
                isTracking ? Icons.location_on : Icons.location_off,
                size: 80,
                color: isTracking ? Colors.green : Colors.red,
              ),

              const SizedBox(height: 20),

              Text(
                isTracking ? "Tracking Started" : "Tracking Stopped",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                isTracking
                    ? "Your location is being sent to students"
                    : "Press start to send your live location",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54),
              ),

              const SizedBox(height: 40),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isTracking ? Colors.red : Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 50, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                onPressed: isStarting
                    ? null
                    : () {
                        if (isTracking) {
                          stopTracking();
                          setState(() => isTracking = false);
                        } else {
                          startTracking();
                        }
                      },

                child: Text(
                  isTracking ? "Stop Tracking" : "Start Tracking",
                  style: const TextStyle(fontSize: 16),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}
