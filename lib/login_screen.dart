import 'package:flutter/material.dart';
import 'package:bus_tracker_app/bus_list_screen.dart';
import 'package:bus_tracker_app/screens/admin_dashboard.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

String hashPassword(String password) {
  final bytes = utf8.encode(password);
  final digest = sha256.convert(bytes);
  return digest.toString();
}

void showError(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  String selectedRole = "Driver";

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // DRIVER LOGIN (HASH PASSWORD)
  Future<void> loginDriver() async {

    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    final doc = await FirebaseFirestore.instance
        .collection('drivers')
        .doc(email)
        .get();

    if (!mounted) return;

    if (!doc.exists) {
      showError(context, "Driver not found");
      return;
    }

    String storedHash = doc['passwordHash'];
    String inputHash = hashPassword(password);

    if (storedHash != inputHash) {
      showError(context, "Incorrect password");
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BusListScreen(isDriver: true, driverEmail: email),
      ),
    );
  }

  // ADMIN LOGIN (NORMAL PASSWORD)
  Future<void> loginAdmin() async {

    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    final doc = await FirebaseFirestore.instance
        .collection('admins')
        .doc(email)
        .get();

    if (!mounted) return;

    if (!doc.exists) {
      showError(context, "Admin not found");
      return;
    }

    String storedPassword = doc['password'];

    if (storedPassword != password) {
      showError(context, "Incorrect admin password");
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AdminDashboard(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              const Text(
                "Login",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 30),

              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Password",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              DropdownButtonFormField(
                initialValue: selectedRole,
                items: const [
                  DropdownMenuItem(value: "Driver", child: Text("Driver")),
                  DropdownMenuItem(value: "Admin", child: Text("Admin")),
                ],
                onChanged: (value) {
                  setState(() {
                    selectedRole = value!;
                  });
                },
                decoration: const InputDecoration(
                  labelText: "Login as",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 25),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueGrey,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                onPressed: () {

                  if (emailController.text.isEmpty || passwordController.text.isEmpty) {
                    showError(context, "Please enter email and password");
                    return;
                  }

                  if (selectedRole == "Driver") {
                    loginDriver();
                  }

                  if (selectedRole == "Admin") {
                    loginAdmin();
                  }

                },

                child: const Text(
                  "Login",
                  style: TextStyle(fontSize: 16),
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey,
                  foregroundColor: Colors.white,
                ),

                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const BusListScreen(isDriver: false),
                    ),
                  );
                },

                child: const Text("Continue as User"),
              ),

            ],
          ),
        ),
      ),
    );
  }
}