import 'dart:convert';
import 'package:finalproject/Loginscreen.dart';
import 'package:finalproject/Apiconstant.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class CreateAccountPage extends StatefulWidget {
  const CreateAccountPage({super.key});

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  // ألوانك وتصميمك الأصلي بدون تغيير
  final Color backgroundColor = const Color(0xFFF5F5F5);
  final Color buttonBlue = const Color(0xFF82B1FF);
  final Color buttonDarkBlue = const Color(0xFF007BFF);
  final Color textDarkBlue = const Color(0xFF2D3E50);
  final Color inputBorderColor = Colors.grey.shade300;

  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  String? _selectedUniversityName; // لعرض الاسم في الواجهة
  int? _selectedUniversityId;     // لإرسال الـ ID للباك أند

  List<dynamic> _universities = []; // قائمة الجامعات من السيرفر
  bool _isButtonEnabled = false;
  bool _isLoading = false;
  bool _isLoadingUniversities = false;

  @override
  void initState() {
    super.initState();
    _fetchUniversities(); // سحب الجامعات فور فتح الصفحة
    _fullNameController.addListener(_updateSignUpButtonState);
    _emailController.addListener(_updateSignUpButtonState);
    _passwordController.addListener(_updateSignUpButtonState);
    _confirmPasswordController.addListener(_updateSignUpButtonState);
  }

  // جلب الجامعات من قاعدة البيانات
  Future<void> _fetchUniversities() async {
    setState(() => _isLoadingUniversities = true);
    try {
      final response = await http.get(
        Uri.parse("${ApiConstants.baseUrl}/Universities"),
        headers: {"accept": "*/*"},
      );
      if (response.statusCode == 200) {
        setState(() => _universities = jsonDecode(response.body));
      }
    } catch (e) {
      print("Error fetching universities: $e");
    } finally {
      setState(() => _isLoadingUniversities = false);
    }
  }

  void _updateSignUpButtonState() {
    final bool isEnabled = _fullNameController.text.isNotEmpty &&
        _emailController.text.isNotEmpty &&
        _passwordController.text.isNotEmpty &&
        _confirmPasswordController.text.isNotEmpty &&
        _selectedUniversityId != null;

    setState(() => _isButtonEnabled = isEnabled);
  }

  // عملية التسجيل (Sign Up)
  Future<void> _handleSignUp() async {
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Passwords do not match!")));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("${ApiConstants.baseUrl}${ApiConstants.register}"),
        headers: {
          "Content-Type": "application/json",
          "accept": "*/*" // ضروري جداً للباك أند
        },
        body: jsonEncode({
          "fullName": _fullNameController.text, // Keys مطابقة للـ Swagger
          "email": _emailController.text.trim(),
          "password": _passwordController.text,
          "role": "student", // تحديد كـ طالب بناءً على طلبك
          "universityId": _selectedUniversityId, // إرسال الـ ID الرقمي
          "nationalId": "" // فارغ للطالب
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("User Registered Successfully")));
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage()));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${response.body}")));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Connection Error!")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // --- Widgets بنفس الـ Design بتاعك ---

  Widget _buildTextField({required String hintText, bool isPassword = false, required TextEditingController controller}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: inputBorderColor),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          border: InputBorder.none,
          hintText: hintText,
          hintStyle: TextStyle(color: Colors.grey.shade400),
        ),
      ),
    );
  }

  void _showUniversityBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
          ),
          padding: const EdgeInsets.all(20.0),
          child: _isLoadingUniversities
              ? const SizedBox(height: 100, child: Center(child: CircularProgressIndicator()))
              : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ),
              const Text("Select University", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.4),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _universities.length,
                  itemBuilder: (context, index) {
                    final uni = _universities[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: _buildUniversityOption(context, uni['name'], uni['id']),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildUniversityOption(BuildContext context, String name, int id) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          setState(() {
            _selectedUniversityName = name;
            _selectedUniversityId = id;
            _updateSignUpButtonState();
          });
          Navigator.pop(context);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey.shade100,
          foregroundColor: Colors.black87,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: inputBorderColor)),
          elevation: 0,
        ),
        child: Text(name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0,
          leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.black54), onPressed: () => Navigator.pop(context))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Image.asset("logo/5d5a80752cc009c9202c6c935faaf97e99b90674.png", height: 250, width: 250)),
              const Text("Create Account", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const Text("Sign up to get started", style: TextStyle(fontSize: 16, color: Colors.grey)),
              const SizedBox(height: 10),
              _buildTextField(hintText: "Full name", controller: _fullNameController),
              const SizedBox(height: 10),
              _buildTextField(hintText: "Email", controller: _emailController),
              const SizedBox(height: 10),
              _buildTextField(hintText: "Password", isPassword: true, controller: _passwordController),
              const SizedBox(height: 10),
              _buildTextField(hintText: "Confirm password", isPassword: true, controller: _confirmPasswordController),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => _showUniversityBottomSheet(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: inputBorderColor)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(_selectedUniversityName ?? "Choose your university",
                          style: TextStyle(color: _selectedUniversityName == null ? Colors.grey.shade400 : Colors.black87))),
                      const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity, height: 50,
                child: ElevatedButton(
                  onPressed: (_isButtonEnabled && !_isLoading) ? _handleSignUp : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isButtonEnabled ? buttonDarkBlue : buttonBlue,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text("Sign Up", style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}