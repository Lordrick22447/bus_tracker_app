import 'package:flutter/material.dart';
import 'view_drivers_screen.dart';
import 'add_driver_screen.dart';
import 'edit_delete_driver_screen.dart';

class ManageDriversMenu extends StatelessWidget {
  const ManageDriversMenu({super.key});

  Widget buildCard(
      BuildContext context, String title, IconData icon, Color color, Widget page) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));
      },
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.symmetric(vertical: 25),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: Colors.white),
            const SizedBox(height: 10),
            Text(title,
                style: const TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.bold))
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Manage Drivers")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            buildCard(context, "View Drivers",
                Icons.visibility, Colors.blueGrey,
                const ViewDriversScreen()),
            buildCard(context, "Add Driver",
                Icons.person_add, Colors.green,
                const AddDriverScreen()),
            buildCard(context, "Edit / Delete Driver",
                Icons.edit, Colors.orange,
                const EditDeleteDriverScreen()),
          ],
        ),
      ),
    );
  }
}