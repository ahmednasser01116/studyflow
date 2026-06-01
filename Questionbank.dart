import 'package:flutter/material.dart';
import 'package:finalproject/Navbar.dart';
import 'package:finalproject/Pdfreading.dart';
import 'package:finalproject/Questionbank.dart';
import 'package:finalproject/Mindmap.dart';
import 'package:finalproject/Videolecscreen.dart';
import 'package:finalproject/Podcast.dart';
import 'package:finalproject/questionplay.dart'; // تأكد من الاسم الصحيح للشاشة

class QuestionBankScreen extends StatefulWidget {
  final String courseName;
  final String lectureNumber;
  final int lectureId;

  const QuestionBankScreen({
    super.key,
    required this.courseName,
    required this.lectureNumber,
    required this.lectureId,
  });

  @override
  State<QuestionBankScreen> createState() => _QuestionBankScreenState();
}

class _QuestionBankScreenState extends State<QuestionBankScreen> {
  // دالة مساعدة لتنظيف النص وعرضه بشكل: Lecture X
  String formatLecture(String input) {
    String cleanNumber = input.replaceAll('Lecture', '').trim();
    return "Lecture $cleanNumber";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F3),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Text(
              widget.courseName,
              style: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              formatLecture(widget.lectureNumber),
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blue.shade100),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.psychology_outlined, color: Colors.blue),
            ),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // جزء الإحصائيات
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                          children: [
                            _buildStatItem("Solved", "0", "10 Questions"),
                            VerticalDivider(color: Colors.grey.shade200, thickness: 1, indent: 15, endIndent: 15),
                            _buildStatItem("Correct", "0", "Accuracy: 0%"),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // الصورة التوضيحية
                  Image.asset(
                    'logo/3b7c2374d099c4879bc4f06d8800bf5de53ff389.png',
                    height: 180,
                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.quiz, size: 80, color: Colors.blue),
                  ),

                  const SizedBox(height: 20),
                  const Text(
                    "Get Ready for the Final Exam!",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      "Boost your confidence with Question Bank practice",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // زر Start Practice
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => QuizPlayScreen(
                                courseName: widget.courseName,
                                lectureNumber: widget.lectureNumber,
                                lectureId: widget.lectureId,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B61FF),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: const Text(
                          "Start Practice",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // مفيش زرار إضافي هنا خالص، الزرار الوحيد هو اللي في QuickNavBar تحت
                ],
              ),
            ),
          ),

          // الـ QuickNavBar (مع تمرير lectureId لكل الشاشات)
          QuickNavBar(
            selectedIndex: 4,
            lectureId: widget.lectureId, // ← مهم جدًا عشان الزرار يعرف يبعت لأي محاضرة
            showNotes: false,
            destinationVideo: VideoLectureScreen(
              courseName: widget.courseName,
              lectureNumber: widget.lectureNumber,
              lectureId: widget.lectureId,
            ),
            destinationPDF: PDFViewScreen(
              courseName: widget.courseName,
              lectureNumber: widget.lectureNumber,
              lectureId: widget.lectureId,
            ),
            destinationMindMap: MindMapScreen(
              courseName: widget.courseName,
              lectureNumber: widget.lectureNumber,
              lectureId: widget.lectureId,
            ),
            destinationPodcast: PodcastScreen(
              courseName: widget.courseName,
              lectureNumber: widget.lectureNumber,
              lectureId: widget.lectureId,
            ),
            destinationQuestions: QuestionBankScreen(
              courseName: widget.courseName,
              lectureNumber: widget.lectureNumber,
              lectureId: widget.lectureId,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, String subText) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Column(
          children: [
            Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text(subText, style: const TextStyle(color: Colors.grey, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}