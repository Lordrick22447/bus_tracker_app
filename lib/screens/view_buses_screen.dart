import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'map_screen.dart';

class ViewBusesScreen extends StatefulWidget {
  const ViewBusesScreen({super.key});

  @override
  State<ViewBusesScreen> createState() => _ViewBusesScreenState();
}

class _ViewBusesScreenState extends State<ViewBusesScreen> {
  final Stream<QuerySnapshot> busesStream =
      FirebaseFirestore.instance.collection('buses').snapshots();
  late final Timer refreshTimer;

  @override
  void initState() {
    super.initState();
    // Re-check the timestamps even when no bus sends an update.
    refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    refreshTimer.cancel();
    super.dispose();
  }

  bool isBusLive(Timestamp? timestamp) {
    if (timestamp == null) return false;

    final now = DateTime.now();
    final busTime = timestamp.toDate();

    // Drivers report at least every 30 seconds, so 90 allows for missed ones.
    return now.difference(busTime).inSeconds < 90;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("View Buses")),

      body: StreamBuilder<QuerySnapshot>(
        stream: busesStream,

        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final buses = snapshot.data!.docs;

          if (buses.isEmpty) {
            return const Center(child: Text("No buses found"));
          }

          return ListView.builder(
            itemCount: buses.length,

            itemBuilder: (context, index) {
              final bus = buses[index];
              final busId = bus.id;

              final data = bus.data() as Map<String, dynamic>;

              Timestamp? timestamp;

              // SAFE timestamp handling
              if (data['timestamp'] is Timestamp) {
                timestamp = data['timestamp'];
              }

              final live = data['isOnline'] == true && isBusLive(timestamp);

              return Card(
                margin: const EdgeInsets.all(12),

                child: ListTile(
                  leading: const Icon(Icons.directions_bus),

                  title: Text(busId),

                  subtitle: Text(
                    live ? "Driver LIVE" : "Driver OFFLINE",
                    style: TextStyle(
                      color: live ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  trailing: const Icon(Icons.arrow_forward_ios),

                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MapScreen(busId: busId),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}