import 'package:flutter/material.dart';
import 'view_buses_screen.dart';
import 'add_bus_screen.dart';
import 'edit_delete_bus_screen.dart';

class ManageBusesMenu extends StatelessWidget {
  const ManageBusesMenu({super.key});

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
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.symmetric(vertical: 25),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: Colors.white),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Manage Buses")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            buildCard(context, "View Buses",
                Icons.visibility, Colors.blueGrey,
                const ViewBusesScreen()),

            buildCard(context, "Add Bus",
                Icons.add_circle, Colors.green,
                const AddBusScreen()),

            buildCard(context, "Edit / Delete Bus",
                Icons.edit, Colors.orange,
                const EditDeleteBusScreen()),
          ],
        ),
      ),
    );
  }
}