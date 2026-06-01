import 'package:finalproject/Doctorcontrolcenter.dart';
import 'package:finalproject/Doctorsign.dart';
import 'package:finalproject/Homescreen.dart';
import 'package:finalproject/Signscreen.dart';
import 'package:flutter/material.dart';
// تأكد من استيراد صفحاتك هنا لتجنب الأخطاء
// import 'package:finalproject/DoctorPage.dart';
// import 'package:finalproject/StudentPage.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  // متغير لحفظ الدور المختار: 0 للأستاذ، 1 للطالب
  int? selectedRole;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F3),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          // جعل العناصر في منتصف العرض أفقياً
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Spacer(flex: 2), // مسافة لدفع المحتوى لمنتصف الشاشة رأسياً

            const Text(
              "Welcome!",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "Pick your role to continue",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.black87),
            ),

            const SizedBox(height: 50),

            // صف الأزرار (Professor & Student)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // زر الأستاذ (Index 0)
                Expanded(
                  child: _buildRoleCard(
                    index: 0,
                    title: "professor",
                    imagePath: 'logo/75a818c5e65ea887e6cb49d1875890866e6c33f6.png',
                  ),
                ),
                const SizedBox(width: 15),
                // زر الطالب (Index 1)
                Expanded(
                  child: _buildRoleCard(
                    index: 1,
                    title: "Student",
                    imagePath: 'logo/5a0f88e140443559007f42c279ee687bb4ab51f0.png',
                  ),
                ),
              ],
            ),

            const Spacer(flex: 3),

            // زرار Next مع منطق الانتقال بناءً على الدور المختار
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: selectedRole != null ? () {
                  // منطق الانتقال
                  if (selectedRole == 0) {
                    // الانتقال لصفحة الدكتور
                     Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateAccountDoctorPage()));
                    print("Go to Doctor Page");
                  } else if (selectedRole == 1) {
                    // الانتقال لصفحة الطالب
                     Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateAccountPage()));
                    print("Go to Student Page");
                  }
                } : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4285F4),
                  disabledBackgroundColor: const Color(0xFF4285F4).withOpacity(0.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 0,
                ),
                child: const Text(
                  "Next",
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // Widget مخصص لبناء كارت الاختيار بشكل متناسق في المنتصف
  Widget _buildRoleCard({required int index, required String title, required String imagePath}) {
    bool isSelected = selectedRole == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedRole = index;
        });
      },
      child: Container(
        height: 130,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? const Color(0xFF4285F4) : Colors.grey.shade200,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              imagePath,
              height: 55,
              width: 55,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.person, size: 50, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: isSelected ? const Color(0xFF4285F4) : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}