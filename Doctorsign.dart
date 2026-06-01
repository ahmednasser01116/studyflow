import 'dart:convert';
import 'package:finalproject/Doctorcontrolcenter.dart';
import 'package:finalproject/Loginscreen.dart';
import 'package:finalproject/Apiconstant.dart'; // تأكد من اسم الملف صح عندك
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class CreateAccountDoctorPage extends StatefulWidget {
  const CreateAccountDoctorPage({super.key});

  @override
  State<CreateAccountDoctorPage> createState() => _CreateAccountDoctorPageState();
}

class _CreateAccountDoctorPageState extends State<CreateAccountDoctorPage> {
  final Color backgroundColor = Colors.white;
  final Color buttonBlue = const Color(0xFF82B1FF);
  final Color activeBlue = const Color(0xFF007BFF);
  final Color textGrey = const Color(0xFF7D7D7D);

  final PageController _pageController = PageController();
  int _currentPage = 0;

  // متحكمات المدخلات
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  final TextEditingController _nationalIdController = TextEditingController();

  // متغيرات الداتا الديناميكية
  String? _selectedUniversityName;
  int? _selectedUniversityId;
  String? _selectedSubjectName;
  int? _selectedSubjectId;

  List<dynamic> _universities = [];
  List<dynamic> _subjects = [];
  bool _isLoadingUniversities = false;
  bool _isLoadingSubjects = false;
  bool _isRegistering = false;

  @override
  void initState() {
    super.initState();
    _fetchUniversities();
    _fullNameController.addListener(() => setState(() {}));
    _emailController.addListener(() => setState(() {}));
    _passwordController.addListener(() => setState(() {}));
    _confirmController.addListener(() => setState(() {}));
    _nationalIdController.addListener(() => setState(() {}));
  }

  // 1. جلب الجامعات
  Future<void> _fetchUniversities() async {
    setState(() => _isLoadingUniversities = true);
    try {
      final response = await http.get(Uri.parse("${ApiConstants.baseUrl}/Universities"), headers: {"accept": "*/*"});
      if (response.statusCode == 200) {
        setState(() => _universities = jsonDecode(response.body));
      }
    } catch (e) { print("Uni Error: $e"); }
    finally { setState(() => _isLoadingUniversities = false); }
  }

  // 2. جلب المواد بناءً على الجامعة المختارة
  Future<void> _fetchSubjects(int universityId) async {
    setState(() {
      _isLoadingSubjects = true;
      _subjects = [];
      _selectedSubjectName = null;
      _selectedSubjectId = null;
    });
    try {
      final response = await http.get(
          Uri.parse("${ApiConstants.baseUrl}/Subjects/by-university/$universityId"),
          headers: {"accept": "*/*"}
      );
      if (response.statusCode == 200) {
        setState(() => _subjects = jsonDecode(response.body));
      }
    } catch (e) { print("Subject Error: $e"); }
    finally { setState(() => _isLoadingSubjects = false); }
  }

  // 3. عملية التسجيل النهائي للدكتور (تم التعديل للتحويل للـ Login)
  Future<void> _handleDoctorRegister() async {
    if (_passwordController.text != _confirmController.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Passwords do not match!")));
      return;
    }

    setState(() => _isRegistering = true);
    try {
      final response = await http.post(
        Uri.parse("${ApiConstants.baseUrl}${ApiConstants.register}"),
        headers: {"Content-Type": "application/json", "accept": "*/*"},
        body: jsonEncode({
          "fullName": _fullNameController.text,
          "email": _emailController.text.trim(),
          "password": _passwordController.text,
          "role": "doctor",
          "universityId": _selectedUniversityId,
          "nationalId": _nationalIdController.text,
          "subjectId": _selectedSubjectId
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // ✅ إظهار رسالة نجاح
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Doctor Account Created! Please Login.")),
        );

        // ✅ التحويل لصفحة الـ Login ومسح الـ Navigation Stack
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
              (route) => false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${response.body}")));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Connection Error!")));
    } finally {
      setState(() => _isRegistering = false);
    }
  }

  bool _isPageComplete() {
    if (_currentPage == 0) {
      return _fullNameController.text.isNotEmpty &&
          _emailController.text.isNotEmpty &&
          _passwordController.text.isNotEmpty &&
          _confirmController.text.length >= 6;
    } else {
      return _selectedUniversityId != null &&
          _selectedSubjectId != null &&
          _nationalIdController.text.isNotEmpty;
    }
  }

  // --- UI Methods ---

  void _showUniversityPicker() {
    _showCustomBottomSheet(
      title: "Choose your university",
      isLoading: _isLoadingUniversities,
      options: _universities,
      onSelected: (name, id) {
        setState(() {
          _selectedUniversityName = name;
          _selectedUniversityId = id;
        });
        _fetchSubjects(id);
      },
    );
  }

  void _showSubjectPicker() {
    if (_selectedUniversityId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please choose university first")));
      return;
    }
    _showCustomBottomSheet(
      title: "Choose your subject",
      isLoading: _isLoadingSubjects,
      options: _subjects,
      onSelected: (name, id) {
        setState(() {
          _selectedSubjectName = name;
          _selectedSubjectId = id;
        });
      },
    );
  }

  void _showCustomBottomSheet({required String title, required List<dynamic> options, required Function(String, int) onSelected, bool isLoading = false}) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 15),
              if (isLoading) const CircularProgressIndicator(),
              if (!isLoading && options.isEmpty) const Text("No data found"),
              ...options.map((opt) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  onPressed: () {
                    onSelected(opt['name'], opt['id']);
                    Navigator.pop(context);
                  },
                  child: Text(opt['name'], style: const TextStyle(color: Colors.black87)),
                ),
              )).toList(),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isEnabled = _isPageComplete();

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () {
            if (_currentPage > 0) {
              _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
            } else { Navigator.pop(context); }
          },
        ),
      ),
      body: Column(
        children: [
          Center(child: Image.asset("logo/5d5a80752cc009c9202c6c935faaf97e99b90674.png", height: 200)),
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (int page) => setState(() => _currentPage = page),
              children: [_buildStepOne(), _buildStepTwo()],
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(2, (index) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _currentPage == index ? 20 : 8, height: 8,
              decoration: BoxDecoration(color: _currentPage == index ? activeBlue : activeBlue.withOpacity(0.3), borderRadius: BorderRadius.circular(4)),
            )),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                onPressed: (isEnabled && !_isRegistering)
                    ? () {
                  if (_currentPage == 0) {
                    _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                  } else {
                    _handleDoctorRegister();
                  }
                } : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: activeBlue,
                  disabledBackgroundColor: buttonBlue.withOpacity(0.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: _isRegistering
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(_currentPage == 0 ? "Next" : "Sign Up", style: const TextStyle(color: Colors.white)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepOne() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Create Account", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 25),
          _buildTextField(hintText: "Full name", controller: _fullNameController),
          _buildTextField(hintText: "Email", controller: _emailController),
          _buildTextField(hintText: "Password", isPassword: true, controller: _passwordController),
          _buildTextField(hintText: "Confirm password", isPassword: true, controller: _confirmController),
        ],
      ),
    );
  }

  Widget _buildStepTwo() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Academic information", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 15),
          _buildDropdownField(hint: "Choose your university", value: _selectedUniversityName, onTap: _showUniversityPicker),
          _buildDropdownField(hint: "Choose your subject", value: _selectedSubjectName, onTap: _showSubjectPicker),
          _buildTextField(hintText: "National ID", controller: _nationalIdController),
        ],
      ),
    );
  }

  Widget _buildTextField({required String hintText, bool isPassword = false, required TextEditingController controller, Widget? suffixIcon}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
      child: TextField(
        controller: controller, obscureText: isPassword,
        decoration: InputDecoration(contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16), border: InputBorder.none, hintText: hintText),
      ),
    );
  }

  Widget _buildDropdownField({required String hint, required String? value, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(value ?? hint, style: TextStyle(color: value == null ? Colors.grey.shade400 : Colors.black87)),
            const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}