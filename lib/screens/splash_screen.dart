import 'package:flutter/material.dart';
import 'dart:async';
import 'package:bus_tracker_app/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgController;
  late AnimationController _contentController;
  late Timer _navigationTimer;

  late Animation<Color?> _bgColor;
  late Animation<double> _iconScale;
  late Animation<double> _textOpacity;

  @override
  void initState() {
    super.initState();

    // Background fade controller
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    // Icon + Text animation controller
    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _bgColor = ColorTween(
      begin: Colors.black,
      end: Colors.white,
    ).animate(_bgController);

    _iconScale = Tween<double>(begin: 0.5, end: 1.2).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeOutBack),
    );

    _textOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeIn),
    );

    _bgController.forward();
    _contentController.forward();

    _navigationTimer = Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _navigationTimer.cancel();
    _bgController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_bgController, _contentController]),
      builder: (context, child) {
        return Scaffold(
          backgroundColor: _bgColor.value,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Transform.scale(
                  scale: _iconScale.value,
                  child: Icon(
                    Icons.directions_bus,
                    size: 80,
                    color: _bgColor.value == Colors.white
                        ? Colors.blueGrey
                        : Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                Opacity(
                  opacity: _textOpacity.value,
                  child: Text(
                    "Welcome",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: _bgColor.value == Colors.white
                          ? Colors.black
                          : Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}