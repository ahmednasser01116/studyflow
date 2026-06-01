import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:finalproject/Navbar.dart';
import 'package:finalproject/Questionbank.dart';
import 'package:finalproject/Mindmap.dart';
import 'package:finalproject/Videolecscreen.dart';
import 'package:finalproject/Podcast.dart';
import 'package:finalproject/Pdfreading.dart';
import 'package:finalproject/Quizstart.dart';
import 'package:finalproject/Apiconstant.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LectureContentScreen extends StatefulWidget {
  final String lectureTitle;
  final String courseName;
  final int lectureId;

  const LectureContentScreen({
    super.key,
    required this.lectureTitle,
    required this.courseName,
    required this.lectureId,
  });

  @override
  State<LectureContentScreen> createState() => _LectureContentScreenState();
}

class _LectureContentScreenState extends State<LectureContentScreen> {
  bool _isQuizAvailable = false;
  bool _isCheckingQuiz = true;

  @override
  void initState() {
    super.initState();
    _checkQuizAvailability();
  }

  Future<void> _checkQuizAvailability() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/Lectures/${widget.lectureId}/progress'),
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (mounted) setState(() { _isQuizAvailable = data['isCompleted'] == true; _isCheckingQuiz = false; });
      } else {
        if (mounted) setState(() => _isCheckingQuiz = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isCheckingQuiz = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F3),
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0, centerTitle: true,
        leading: Padding(padding: const EdgeInsets.all(8.0),
          child: Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
            child: IconButton(icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18), onPressed: () => Navigator.pop(context)),
          ),
        ),
        title: Column(children: [
          Text(widget.courseName, style: const TextStyle(color: Color(0xFF1A1C1E), fontWeight: FontWeight.bold, fontSize: 18)),
          Text(widget.lectureTitle, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        ]),
        actions: [
          Padding(padding: const EdgeInsets.only(right: 15),
            child: Container(padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.blue.shade100)),
              child: const Icon(Icons.psychology_outlined, color: Color(0xFF2962FF), size: 24),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text("Choose your study format", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A1C1E))),
          const SizedBox(height: 20),
          _buildStudyCard(context, title: "Video Lecture", subtitle: "Understand with animation", iconBgColor: const Color(0xFFFFEBEE), assetPath: "logo/vscode-icons_file-type-video.png",
              destination: VideoLectureScreen(courseName: widget.courseName, lectureNumber: widget.lectureTitle, lectureId: widget.lectureId)),
          _buildStudyCard(context, title: "PDF Reading", subtitle: "Review full study notes", iconBgColor: const Color(0xFFFFF3E0), assetPath: "logo/material-icon-theme_pdf.png",
              destination: PDFViewScreen(courseName: widget.courseName, lectureNumber: widget.lectureTitle, lectureId: widget.lectureId)),
          _buildStudyCard(context, title: "Mind Map", subtitle: "Organize and simplify complex topics", iconBgColor: const Color(0xFFE8EAF6), assetPath: "logo/flat-color-icons_mind-map.png",
              destination: MindMapScreen(courseName: widget.courseName, lectureNumber: widget.lectureTitle, lectureId: widget.lectureId)),
          _buildStudyCard(context, title: "Podcast", subtitle: "Listen to the full lecture anywhere", iconBgColor: const Color(0xFFE0F2F1), assetPath: "logo/emojione_headphone.png",
              destination: PodcastScreen(courseName: widget.courseName, lectureNumber: widget.lectureTitle, lectureId: widget.lectureId)),
          _buildStudyCard(context, title: "Question Bank", subtitle: "Practice with thousands of curated questions", iconBgColor: const Color(0xFFECEFF1), assetPath: "logo/bank (2) 1.png",
              destination: QuestionBankScreen(courseName: widget.courseName, lectureNumber: widget.lectureTitle, lectureId: widget.lectureId)),

          // الـ Exam Card - بيتحقق من الـ API
          _isCheckingQuiz ? _buildLoadingExamCard()
              : _isQuizAvailable ? _buildUnlockedExamCard(context) : _buildLockedExamCard(),
        ]),
      ),
    );
  }

  Widget _buildStudyCard(BuildContext context, {required String title, required String subtitle, required Color iconBgColor, required String assetPath, required Widget destination}) {
    return Container(margin: const EdgeInsets.only(bottom: 15),
      child: InkWell(
        onTap: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (context) => destination));
          // لما يرجع من أي شاشة، يتحقق تاني هل الـ Quiz اتفتح
          _checkQuizAvailability();
        },
        borderRadius: BorderRadius.circular(15),
        child: Container(padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.shade100)),
          child: Row(children: [
            Container(width: 50, height: 50,
              decoration: BoxDecoration(color: iconBgColor, borderRadius: BorderRadius.circular(10)),
              child: Padding(padding: const EdgeInsets.all(10.0),
                child: Image.asset(assetPath, errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported, color: Colors.grey)),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 13)),
            ])),
          ]),
        ),
      ),
    );
  }

  // ✅ كارد لما الـ Quiz متاح (مفتوح)
  Widget _buildUnlockedExamCard(BuildContext context) {
    return Container(margin: const EdgeInsets.only(bottom: 15),
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuestionPlay(
          courseName: widget.courseName, lectureNumber: widget.lectureTitle, lectureId: widget.lectureId,
        ))),
        borderRadius: BorderRadius.circular(15),
        child: Container(padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.green.shade200)),
          child: Row(children: [
            Container(width: 50, height: 50,
              decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(10)),
              child: const Padding(padding: EdgeInsets.all(10.0), child: Icon(Icons.assignment_turned_in, color: Colors.green)),
            ),
            const SizedBox(width: 15),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text("Exam", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green)),
              Text("Quiz is ready! Test yourself", style: TextStyle(color: Colors.grey, fontSize: 13)),
            ])),
            const Icon(Icons.arrow_forward_ios, color: Colors.green, size: 16),
          ]),
        ),
      ),
    );
  }

  // ⏳ كارد بيحمل
  Widget _buildLoadingExamCard() {
    return Container(margin: const EdgeInsets.only(bottom: 15), padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFFF9F9F9), borderRadius: BorderRadius.circular(15)),
      child: Row(children: [
        Container(width: 50, height: 50, decoration: BoxDecoration(color: const Color(0xFFF5F5DC), borderRadius: BorderRadius.circular(10)),
            child: const Padding(padding: EdgeInsets.all(10.0), child: Icon(Icons.description_outlined, color: Colors.grey))),
        const SizedBox(width: 15),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text("Exam", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey)),
          Text("Checking availability...", style: TextStyle(color: Colors.grey, fontSize: 13)),
        ])),
        const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.grey)),
      ]),
    );
  }

  // 🔒 كارد مقفول
  Widget _buildLockedExamCard() {
    return Container(margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
      child: Stack(children: [
        Container(padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: const Color(0xFFF9F9F9), borderRadius: BorderRadius.circular(15)),
          child: Row(children: [
            Container(width: 50, height: 50, decoration: BoxDecoration(color: const Color(0xFFF5F5DC), borderRadius: BorderRadius.circular(10)),
                child: const Padding(padding: EdgeInsets.all(10.0), child: Icon(Icons.description_outlined, color: Colors.grey))),
            const SizedBox(width: 15),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text("Exam", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey)),
              Text("Check your understanding", style: TextStyle(color: Colors.grey, fontSize: 13)),
            ])),
          ]),
        ),
        Positioned.fill(child: Container(
          decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(15)),
          child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.lock_outline, color: Colors.white, size: 24), SizedBox(width: 8),
            Text("Study the first part before the exam", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
          ]),
        )),
      ]),
    );
  }
}
