import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'confirm_delete.dart';

class EditDeleteDriverScreen extends StatelessWidget {
  const EditDeleteDriverScreen({super.key});

  void deleteDriver(String id) {
    FirebaseFirestore.instance.collection('drivers').doc(id).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit / Delete Drivers")),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection('drivers').snapshots(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final drivers = snapshot.data!.docs;

          return ListView.builder(
            itemCount: drivers.length,
            itemBuilder: (context, index) {
              final driver = drivers[index];

              return Card(
                margin: const EdgeInsets.all(12),
                child: ListTile(
                  title: Text(driver['name']),
                  subtitle: Text(driver['email']),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      if (await confirmDelete(context, driver['name'])) {
                        deleteDriver(driver.id);
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}