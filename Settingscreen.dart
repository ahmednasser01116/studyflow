import 'package:finalproject/Loginscreen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// ====================== الإضافة الوحيدة ======================
import 'package:finalproject/Apiconstant.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool isDarkMode = false;
  String currentName = "Loading...";
  String currentEmail = "Loading...";
  String currentPhone = "Not set";
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchProfileData();
  }

  Future<void> _fetchProfileData() async {
    // ✅ التعديل الوحيد: استخدام ApiConstants
    final url = Uri.parse('${ApiConstants.baseUrl}/Profile');

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      if (token == null) {
        _showSnackBar("Session expired. Please login again.");
        setState(() => isLoading = false);
        return;
      }

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          currentName = data['fullName'] ?? "No Name";
          currentEmail = data['email'] ?? "No Email";
          currentPhone = data['phoneNumber'] ?? "PhoneNumber";
          isLoading = false;
        });
      } else {
        _showSnackBar("Server Error: ${response.statusCode}");
        setState(() => isLoading = false);
      }
    } catch (e) {
      _showSnackBar("Connection error. Check your internet.");
      setState(() => isLoading = false);
    }
  }

  Future<void> _updateProfileField({
    required String endpoint,
    required Map<String, dynamic> body,
    required String successMessage,
  }) async {
    // ✅ التعديل الوحيد: استخدام ApiConstants
    final url = Uri.parse('${ApiConstants.baseUrl}/Profile/$endpoint');

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        _showSnackBar(successMessage);
        _fetchProfileData();
      } else {
        _showSnackBar("Update failed: ${response.statusCode}");
      }
    } catch (e) {
      _showSnackBar("Connection error during update.");
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
          (route) => false,
    );
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _showEditDialog(String title, String initialValue, Function(String) onSave, {bool isPassword = false}) {
    TextEditingController controller = TextEditingController(text: isPassword ? "" : initialValue);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text("Edit $title"),
        content: TextField(
          controller: controller,
          obscureText: isPassword,
          decoration: InputDecoration(
            hintText: "Enter new $title",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                onSave(controller.text);
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: const Text("Save", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = isDarkMode ? const Color(0xFF121212) : const Color(0xFFFDF8F3);
    final textColor = isDarkMode ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: _squareButton(Icons.arrow_back_ios_new, () => Navigator.pop(context)),
        ),
        title: Text("Settings", style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.blue.shade100, width: 2),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Color(0xFFE0E0E0),
                    child: Icon(Icons.person, color: Colors.black),
                  ),
                  const SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(currentName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black)),
                      Text(currentEmail, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            _buildEditField(currentName, Icons.edit_note_rounded, () {
              _showEditDialog("Full Name", currentName, (newValue) {
                _updateProfileField(
                  endpoint: "fullname",
                  body: {"fullName": newValue},
                  successMessage: "Name updated successfully!",
                );
              });
            }),

            _buildEditField(currentPhone, Icons.edit_note_rounded, () {
              _showEditDialog("Phone Number", currentPhone, (newValue) {
                _updateProfileField(
                  endpoint: "phone",
                  body: {"phoneNumber": newValue},
                  successMessage: "Phone updated successfully!",
                );
              });
            }),

            _buildEditField("************", Icons.edit_note_rounded, () {
              _showEditDialog("Password", "", (newValue) {
                _updateProfileField(
                  endpoint: "password",
                  body: {"password": newValue},
                  successMessage: "Password changed successfully!",
                );
              }, isPassword: true);
            }),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Dark Mode", style: TextStyle(fontSize: 16, color: Colors.black)),
                  Switch(
                    value: isDarkMode,
                    activeColor: Colors.blue,
                    onChanged: (val) => setState(() => isDarkMode = val),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton(
                onPressed: _logout,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  fixedSize: const Size(140, 45),
                ),
                child: const Text("Log Out", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditField(String value, IconData icon, VoidCallback onEdit) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Expanded(child: Text(value, style: const TextStyle(color: Colors.black87, fontSize: 16))),
          GestureDetector(onTap: onEdit, child: Icon(icon, color: Colors.black87, size: 22)),
        ],
      ),
    );
  }

  Widget _squareButton(IconData icon, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
      child: IconButton(icon: Icon(icon, color: Colors.black, size: 18), onPressed: onTap),
    );
  }
}