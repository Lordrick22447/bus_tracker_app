import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddBusScreen extends StatefulWidget {
  const AddBusScreen({super.key});

  @override
  State<AddBusScreen> createState() => _AddBusScreenState();
}

class _AddBusScreenState extends State<AddBusScreen> {
  final TextEditingController controller =
      TextEditingController();

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> addBus() async {
    String name = controller.text.trim();
    if (name.isEmpty || name.contains("/")) {
      showMessage(name.isEmpty
          ? "Please enter a bus name"
          : "Bus name cannot contain /");
      return;
    }

    final busRef = FirebaseFirestore.instance.collection('buses').doc(name);
    final existing = await busRef.get();
    if (!mounted) return;
    if (existing.exists) {
      showMessage("A bus with this name already exists");
      return;
    }

    // The location is added when a driver starts tracking.
    await busRef.set({'driver': '', 'isOnline': false});

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Bus")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: controller,
              decoration:
                  const InputDecoration(labelText: "Bus Name"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: addBus,
              child: const Text("Add Bus"),
            ),
          ],
        ),
      ),
    );
  }
}