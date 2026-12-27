import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bus_tracker_app/screens/driver_screen.dart';
import 'package:bus_tracker_app/screens/map_screen.dart';
import 'package:bus_tracker_app/login_screen.dart';

class BusListScreen extends StatelessWidget {
  final bool isDriver;
  final String? driverEmail;

  const BusListScreen({
    super.key,
    required this.isDriver,
    this.driverEmail,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      appBar: AppBar(
        title: const Text("Select Bus"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => const LoginScreen(),
              ),
              (route) => false,
            );
          },
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('buses').snapshots(),
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No buses added yet"));
          }

          final buses = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: buses.length,
            itemBuilder: (context, index) {

              final bus = buses[index];
              final busName = bus.id;

              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),

                child: ListTile(
                  leading: const Icon(
                    Icons.directions_bus,
                    color: Colors.blueGrey,
                    size: 30,
                  ),

                  title: Text(
                    busName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                  ),

                  onTap: () {

                    if (isDriver) {

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DriverScreen(
                            busId: busName,
                            driverEmail: driverEmail,
                          ),
                        ),
                      );

                    } else {

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MapScreen(
                            busId: busName,
                          ),
                        ),
                      );

                    }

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
