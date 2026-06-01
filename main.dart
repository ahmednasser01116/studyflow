import 'package:finalproject/Aichatscreen.dart';
import 'package:finalproject/Chooserole.dart';
import 'package:finalproject/Splashscreen.dart';
import 'package:finalproject/coursesscreen.dart';
import 'package:finalproject/onboardingscreen.dart';
import 'package:flutter/material.dart';
import 'package:finalproject/Landingscreen.dart';
import 'package:finalproject/Loginscreen.dart';
import 'package:finalproject/Signscreen.dart';
import 'package:finalproject/Homescreen.dart';
import 'package:finalproject/NotificationScreen.dart';
import 'Doctorcontrolcenter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initLocalNotifications();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'StudyFlow',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const SplashScreen(),
    );
  }
}
