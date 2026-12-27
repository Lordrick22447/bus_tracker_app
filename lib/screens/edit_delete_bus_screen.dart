import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'confirm_delete.dart';

class EditDeleteBusScreen extends StatelessWidget {
  const EditDeleteBusScreen({super.key});

  void deleteBus(String id) {
    FirebaseFirestore.instance
        .collection('buses')
        .doc(id)
        .delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: const Text("Edit / Delete Bus")),
      body: StreamBuilder(
        stream:
            FirebaseFirestore.instance.collection('buses').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
                child: CircularProgressIndicator());
          }

          final buses = snapshot.data!.docs;

          return ListView.builder(
            itemCount: buses.length,
            itemBuilder: (context, index) {
              final bus = buses[index];
              return Card(
                margin: const EdgeInsets.all(12),
                child: ListTile(
                  title: Text(bus.id),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete,
                        color: Colors.red),
                    onPressed: () async {
                      if (await confirmDelete(context, bus.id)) {
                        deleteBus(bus.id);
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