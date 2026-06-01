import 'dart:async';
import 'package:flutter/material.dart';
import 'package:finalproject/onboardingscreen.dart';
import 'package:finalproject/Homescreen.dart';           // ← للطالب
import 'package:finalproject/Doctorcontrolcenter.dart'; // ← للدكتور
import 'package:finalproject/Loginscreen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    // 1. إعداد الـ Animation (نفس اللي كان موجود)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _controller.forward(); // ابدأ الحركة

    // 2. بعد 5 ثواني يتحقق من التوكن ويروح للشاشة المناسبة
    Timer(const Duration(seconds: 5), () {
      _navigateAfterSplash();
    });
  }

  Future<void> _navigateAfterSplash() async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('token');
    final String? role = prefs.getString('role');   // student أو doctor

    if (!mounted) return;

    if (token != null && token.isNotEmpty) {
      if (role == 'student') {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      } else if (role == 'doctor') {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const DoctorControlCenterScreen()),
        );
      } else {
        // لو الـ role مش معروف
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      }
    } else {
      // مفيش تسجيل دخول
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFC107),
              Color(0xFF4285F4),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _animation,
            child: ScaleTransition(
              scale: _animation,
              child: Image.asset(
                'logo/5d5a80752cc009c9202c6c935faaf97e99b90674.png',
                width: 600,
                height: 350,
              ),
            ),
          ),
        ),
      ),
    );
  }
}