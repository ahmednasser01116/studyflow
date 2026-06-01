import 'package:finalproject/Chooserole.dart';
import 'package:finalproject/Loginscreen.dart';
import 'package:finalproject/Signscreen.dart';
import 'package:flutter/material.dart';

void main() => runApp(const StudyFlowApp());

class StudyFlowApp extends StatelessWidget {
  const StudyFlowApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'StudyFlow Landing',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const LandingScreen(),
    );
  }
}

class LandingScreen extends StatelessWidget {
  const LandingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                // 1. مسافة من الأعلى
                SizedBox(height: screenHeight * 0.15),

                // 2. --- منطقة الشعار (اللوجو) ---
                Image.asset(
                  // ⚠️ تنبيه: استبدل هذا المسار بالمسار الصحيح لصورة اللوجو عندك
                  'logo/5d5a80752cc009c9202c6c935faaf97e99b90674.png',
                  // --- 💡 تم التعديل هنا ---
                  width: 350,
                  height: 350,// تم تكبير العرض
                  fit: BoxFit.contain,
                ),

                // --- 💡 تم التعديل هنا ---
                SizedBox(height: screenHeight * 0.0001), // تم تقليل المسافة لتقريب النص

                // 3. --- منطقة العنوان الرئيسي ---
                Column(
                  children: [
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 36,
                          height: 1.2,
                          color: Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                        children: [
                          const TextSpan(text: 'Your '),
                          TextSpan(
                            text: 'Academic',
                            style: TextStyle(color: Colors.blue.shade700),
                          ),
                          const TextSpan(text: '\n'),
                          TextSpan(
                            text: 'balance',
                            style: TextStyle(
                              color: Colors.blue.shade700,
                            ),
                          ),
                          const TextSpan(text: ' starts here'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Study smarter, with a clear mind',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),

                // 4. --- الـ Spacer ---
                const Spacer(),

                // 5. --- منطقة الأزرار ---
                Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton(
                        onPressed: () {
                          // تم إصلاح الخطأ هنا وتوجيه الـ Navigator بشكل صحيح
                          Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => RoleSelectionScreen())
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.grey.shade300, width: 1.8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: Colors.white,
                        ),
                        child: const Text(
                          'Sign Up',
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => LoginPage())
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          elevation: 4,
                          backgroundColor: Colors.blue.shade700,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Sign In',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // 6. مسافة في الأسفل
                SizedBox(height: screenHeight * 0.05),
              ],
            ),
          ),
        ),
      ),
    );
  }
}