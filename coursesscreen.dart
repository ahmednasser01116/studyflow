import 'package:finalproject/Aichatscreen.dart';
import 'package:finalproject/Homequestiobak.dart';
import 'package:finalproject/Lecturecontentscreen.dart';
import 'package:finalproject/coursesscreen.dart';
import 'package:finalproject/Settingscreen.dart';
import 'package:finalproject/plannerscreen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// ====================== الإضافة المهمة ======================
import 'package:finalproject/Apiconstant.dart';   // ← هذه الـ import كانت ناقصة

class CourseDetailsScreen extends StatefulWidget {
  final String courseTitle;
  final int subjectId;

  const CourseDetailsScreen({
    super.key,
    required this.courseTitle,
    required this.subjectId,
  });

  @override
  State<CourseDetailsScreen> createState() => _CourseDetailsScreenState();
}

class _CourseDetailsScreenState extends State<CourseDetailsScreen> {
  bool isLoading = true;
  int totalLectures = 0;
  int completedLectures = 0;
  List<LectureItem> lectures = [];
  int? expandedIndex;

  @override
  void initState() {
    super.initState();
    _fetchLectureDashboard();
  }

  Future<void> _fetchLectureDashboard() async {
    setState(() => isLoading = true);

    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('token');

    if (token == null || token.isEmpty) {
      setState(() => isLoading = false);
      return;
    }

    // ✅ التعديل الوحيد: استخدام ApiConstants بدل الـ URL القديم
    final url = Uri.parse(
      '${ApiConstants.baseUrl}/Lectures/student-dashboard/${widget.subjectId}',
    );

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          totalLectures = data['totalLectures'] ?? 0;
          completedLectures = data['completedLectures'] ?? 0;
          final List<dynamic> lecturesList = data['lectures'] ?? [];
          lectures = lecturesList.map((item) => LectureItem.fromJson(item)).toList();
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F0E9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: Text(
          widget.courseTitle,
          style: const TextStyle(color: Color(0xFF1A1C1E), fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _fetchLectureDashboard,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProgressCard(),
              const SizedBox(height: 30),
              const Text(
                "Course Content",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A1C1E)),
              ),
              const SizedBox(height: 15),
              ...List.generate(
                lectures.length,
                    (index) => _buildLectureItem(index, lectures[index]),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressCard() {
    double progress = totalLectures > 0 ? completedLectures / totalLectures : 0.0;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("You completed $completedLectures of $totalLectures lectures",
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: const Color(0xFFD1E2FF),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: () async {
                if (lectures.isNotEmpty) {
                  final nextLecture = lectures.firstWhere(
                        (lec) => lec.status.toLowerCase() != "completed",
                    orElse: () => lectures.last,
                  );
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LectureContentScreen(
                        lectureTitle: nextLecture.title,
                        courseName: widget.courseTitle,
                        lectureId: nextLecture.lectureId,
                      ),
                    ),
                  );
                  _fetchLectureDashboard();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1D61FF),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: const Text("Continue Studying", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildLectureItem(int index, LectureItem lecture) {
    bool isExpanded = expandedIndex == index;

    bool isAllTasksDone = lecture.progress.pdfCompleted &&
        lecture.progress.videoCompleted &&
        lecture.progress.audioCompleted &&
        lecture.progress.mindMapCompleted &&
        lecture.progress.questionBankCompleted;


    Color statusColor = isAllTasksDone ? Colors.green : (lecture.status.toLowerCase() == "inprogress" ? Colors.blue : Colors.orange);
    String statusText = isAllTasksDone ? "Completed" : (lecture.status.toLowerCase() == "inprogress" ? "In progress" : "Not started");

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: isAllTasksDone ? Colors.green.withOpacity(0.5) : Colors.grey.withOpacity(0.1)),
      ),
      child: ExpansionTile(
        onExpansionChanged: (bool expanded) => setState(() => expandedIndex = expanded ? index : null),
        title: InkWell(
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => LectureContentScreen(
                  lectureTitle: lecture.title,
                  courseName: widget.courseTitle,
                  lectureId: lecture.lectureId,
                ),
              ),
            );
            _fetchLectureDashboard();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                Expanded(child: Text(lecture.title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isAllTasksDone ? Colors.green : Colors.black87))),
                Container(width: 10, height: 10, decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Text(statusText, style: TextStyle(color: statusColor, fontSize: 13, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
        subtitle: const Text("View details", style: TextStyle(fontSize: 14, color: Colors.grey)),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              children: [
                _buildDetailRow("PDF", lecture.progress.pdfCompleted),
                _buildDetailRow("Video", lecture.progress.videoCompleted),
                _buildDetailRow("Mindmap", lecture.progress.mindMapCompleted),
                _buildDetailRow("Podcast", lecture.progress.audioCompleted),
                _buildDetailRow("Question Bank", lecture.progress.questionBankCompleted),
              ],

            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, bool isDone) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 15)),
          Icon(
            isDone ? Icons.check_circle : Icons.circle_outlined,
            color: isDone ? Colors.green : Colors.grey,
            size: 20,
          ),
        ],
      ),
    );
  }
}

// --- Models ---
class LectureItem {
  final int lectureId;
  final String title;
  final String status;
  final LectureProgress progress;

  LectureItem({required this.lectureId, required this.title, required this.status, required this.progress});

  factory LectureItem.fromJson(Map<String, dynamic> json) {
    return LectureItem(
      lectureId: json['lectureId'] ?? 0,
      title: json['lectureTitle'] ?? '',
      status: json['status'] ?? 'NotStarted',
      progress: LectureProgress.fromJson(json['progress'] ?? {}),
    );
  }
}

class LectureProgress {
  final bool pdfCompleted;
  final bool videoCompleted;
  final bool audioCompleted;
  final bool mindMapCompleted;
  final bool questionBankCompleted;

  LectureProgress({
    required this.pdfCompleted,
    required this.videoCompleted,
    required this.audioCompleted,
    required this.mindMapCompleted,
    required this.questionBankCompleted,
  });

  factory LectureProgress.fromJson(Map<String, dynamic> json) {
    return LectureProgress(
      pdfCompleted: json['pdfCompleted'] ?? false,
      videoCompleted: json['videoCompleted'] ?? false,
      audioCompleted: json['audioCompleted'] ?? false,
      mindMapCompleted: json['mindMapCompleted'] ?? false,
      questionBankCompleted: json['questionBankCompleted'] ?? false,
    );
  }
}
