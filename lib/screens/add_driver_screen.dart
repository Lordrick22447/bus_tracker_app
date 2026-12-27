import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

class AddDriverScreen extends StatefulWidget {
  const AddDriverScreen({super.key});

  @override
  State<AddDriverScreen> createState() => _AddDriverScreenState();
}

class _AddDriverScreenState extends State<AddDriverScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passController = TextEditingController();

  String hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passController.dispose();
    super.dispose();
  }

  Future<void> addDriver() async {
    String name = nameController.text.trim();
    String email = emailController.text.trim();
    String password = passController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      showMessage("Please fill in all fields");
      return;
    }
    if (!RegExp(r'^[^\s@/]+@[^\s@/]+\.[^\s@/]+$').hasMatch(email)) {
      showMessage("Please enter a valid email");
      return;
    }

    final driverRef =
        FirebaseFirestore.instance.collection('drivers').doc(email);
    final existing = await driverRef.get();
    if (!mounted) return;
    if (existing.exists) {
      showMessage("A driver with this email already exists");
      return;
    }

    await driverRef.set({
      'name': name,
      'email': email,
      'passwordHash': hashPassword(password),
      'status': 'offline',
      'busId': '',
    });

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Driver")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: "Name")),
            TextField(controller: emailController, decoration: const InputDecoration(labelText: "Email")),
            TextField(controller: passController, obscureText: true, decoration: const InputDecoration(labelText: "Password")),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: addDriver, child: const Text("Add Driver"))
          ],
        ),
      ),
    );
  }
}