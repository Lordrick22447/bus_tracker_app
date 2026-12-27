import 'package:flutter/material.dart';
import 'package:bus_tracker_app/screens/manage_buses_menu.dart';
import 'package:bus_tracker_app/screens/manage_driver_menu.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  Widget buildCard(
      BuildContext context,
      String title,
      IconData icon,
      Color color,
      Widget page) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
      child: Container(
        width: 260,
        padding: const EdgeInsets.symmetric(vertical: 30),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, size: 45, color: Colors.white),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            buildCard(
              context,
              "Manage Buses",
              Icons.directions_bus,
              Colors.blueGrey,
              const ManageBusesMenu(),
            ),

            const SizedBox(height: 25),

            buildCard(
              context,
              "Manage Drivers",
              Icons.person,
              Colors.teal,
              const ManageDriversMenu(),
            ),

          ],
        ),
      ),
    );
  }
}
