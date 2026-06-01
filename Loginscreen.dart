import 'dart:convert';
import 'package:finalproject/Chooserole.dart';
import 'package:finalproject/Homescreen.dart';
import 'package:finalproject/Doctorcontrolcenter.dart';
import 'package:finalproject/Apiconstant.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final Color backgroundColor = const Color(0xFFF5F5F5);
  final Color buttonDarkBlue = const Color(0xFF007BFF);

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isButtonEnabled = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_updateLoginButtonState);
    _passwordController.addListener(_updateLoginButtonState);
  }

  void _updateLoginButtonState() {
    setState(() {
      _isButtonEnabled = _emailController.text.isNotEmpty && _passwordController.text.isNotEmpty;
    });
  }

  Future<void> _loginAction() async {
    setState(() => _isLoading = true);

    final String fullUrl = ApiConstants.baseUrl + ApiConstants.login;

    try {
      final response = await http.post(
        Uri.parse(fullUrl),
        headers: {
          "Content-Type": "application/json",
          "accept": "*/*"
        },
        body: jsonEncode({
          "email": _emailController.text.trim(),
          "password": _passwordController.text,
        }),
      );

      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);

        // --- الجزء ده هو اللي كان بيعمل Connection Error لو ناقص ---
        // بنسيف التوكن "قبل" ما نغير الصفحة عشان نضمن إنه اتحفظ
        if (responseData['token'] != null) {
          final SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', responseData['token'].toString());
          print("Token Saved: ${responseData['token']}");
        }
        // --------------------------------------------------------

        String userRole = "";
        if (responseData['user'] != null && responseData['user']['roles'] != null) {
          List rolesList = responseData['user']['roles'];
          if (rolesList.isNotEmpty) {
            userRole = rolesList[0].toString();
          }
        }

        print("Detected Role: $userRole");

        if (!mounted) return; // تأمين للأبلكيشن عشان م يحصلش كراش وقت الـ Navigation

        if (userRole.toLowerCase() == "doctor") {
          Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const DoctorControlCenterScreen())
          );
        } else {
          Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen())
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Email or password incorrect")),
        );
      }
    } catch (e) {
      print("Login Error Details: $e"); // عشان تعرف السبب الحقيقي في الـ Console
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Connection Error: ${e.toString().split(':').last}")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Widget _buildTextField({required String hintText, bool isPassword = false, required TextEditingController controller}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          border: InputBorder.none,
          hintText: hintText,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                Image.asset("logo/5d5a80752cc009c9202c6c935faaf97e99b90674.png", height: 200),
                const SizedBox(height: 20),
                _buildTextField(hintText: "Email", controller: _emailController),
                const SizedBox(height: 16),
                _buildTextField(hintText: "Password", isPassword: true, controller: _passwordController),
                const SizedBox(height: 50),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: (_isButtonEnabled && !_isLoading) ? _loginAction : null,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: buttonDarkBlue,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Login", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}