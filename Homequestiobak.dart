import 'package:finalproject/Homescreen.dart';
import 'package:finalproject/RandomeParactise.dart';
import 'package:finalproject/questionplay.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class StudyBeforeTestingScreen extends StatelessWidget {
  const StudyBeforeTestingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color _primaryBlue = Color(0xFF1B61FF);
    const Color _backgroundColor = Color(0xFFFDF8F3);

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Question Bank",
          style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.psychology_outlined, color: _primaryBlue),
            onPressed: () {},
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          children: [
            const Spacer(flex: 2),
            Container(
              height: 200,
              width: 200,
              child: Image.asset(
                "logo/Homeqphoto.png",
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.menu_book_outlined, size: 150, color: Colors.orangeAccent);
                },
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              "Study Before Testing",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            const Text(
              "You must complete at least 2 lectures of the study material first to unlock this practice",
              style: TextStyle(fontSize: 14, color: Colors.grey, height: 1.5),
              textAlign: TextAlign.center,
            ),
            const Spacer(flex: 3),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const CongratsReadyScreen()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryBlue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text("Let's Study", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}

// الشاشة الثانية: Congrats! You're Fully Ready
class CongratsReadyScreen extends StatelessWidget {
  const CongratsReadyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color _primaryBlue = Color(0xFF1B61FF);

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F3),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Question Bank", style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          const Icon(Icons.psychology_outlined, color: _primaryBlue),
          const SizedBox(width: 15),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          children: [
            const Spacer(flex: 2),
            Container(
              height: 180,
              child: Image.asset(
                "logo/startlogo.png",
                errorBuilder: (c, e, s) => const Icon(Icons.play_circle_filled, size: 150, color: Colors.blue),
              ),
            ),
            const SizedBox(height: 40),
            const Text(
              "Congrats! You're Fully Ready.",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            const Text(
              "Requirements met! Time to apply your knowledge\nTap Start Practice below!",
              style: TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const Spacer(flex: 3),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const QuestionBankParactise()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryBlue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Start Random Practice", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: OutlinedButton(
                onPressed: () {
                  // هنا شلنا كلمة const عشان نقدر نبعت الـ initialIndex
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => HomeScreen(initialIndex: 1)),
                  );
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.grey.shade300),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Create Custom Practice", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}