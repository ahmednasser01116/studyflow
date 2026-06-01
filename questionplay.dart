import 'dart:convert';
import 'package:finalproject/Questionbank.dart';
import 'package:flutter/material.dart';
import 'package:finalproject/Navbar.dart';
import 'package:finalproject/Pdfreading.dart';
import 'package:finalproject/Mindmap.dart';
import 'package:finalproject/Videolecscreen.dart';
import 'package:finalproject/Podcast.dart';
import 'package:finalproject/Apiconstant.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class QuizPlayScreen extends StatefulWidget {
  final String courseName;
  final String lectureNumber;
  final int lectureId;

  const QuizPlayScreen({
    super.key,
    required this.courseName,
    required this.lectureNumber,
    required this.lectureId,
  });

  @override
  State<QuizPlayScreen> createState() => _QuizPlayScreenState();
}

class _QuizPlayScreenState extends State<QuizPlayScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  // بيانات الأسئلة من الـ API
  List<Map<String, dynamic>> _questions = [];
  Map<int, int> _userAnswers = {}; // questionId -> selectedOptionId
  bool isLoading = true;
  String errorMessage = '';

  // نتيجة الـ Submit
  bool _isFinished = false;
  bool _showAnswersMode = false;
  Map<String, dynamic>? _submitResult;

  @override
  void initState() {
    super.initState();
    _fetchQuestions();
  }

  Future<void> _fetchQuestions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/Lectures/${widget.lectureId}/questions'),
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> list = data['data'] ?? [];
        setState(() {
          _questions = list.map((q) => q as Map<String, dynamic>).toList();
          isLoading = false;
        });
      } else {
        setState(() { errorMessage = 'فشل تحميل الأسئلة: ${response.statusCode}'; isLoading = false; });
      }
    } catch (e) {
      setState(() { errorMessage = 'حدث خطأ: $e'; isLoading = false; });
    }
  }

  Future<void> _submitAnswers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      List<Map<String, int>> answersPayload = [];
      _userAnswers.forEach((questionId, optionId) {
        answersPayload.add({"questionId": questionId, "selectedOptionId": optionId});
      });

      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/QuestionBank/submit'),
        headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
        body: json.encode({"lectureId": widget.lectureId, "answers": answersPayload}),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        setState(() {
          _submitResult = json.decode(response.body);
          _isFinished = true;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("فشل إرسال الإجابات: ${response.statusCode}"), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("خطأ: $e"), backgroundColor: Colors.red),
      );
    }
  }

  // هل السؤال اتجاوب صح؟ (من نتيجة الـ submit)
  bool _isQuestionCorrect(int questionId) {
    if (_submitResult == null) return false;
    final details = _submitResult!['details'] as List<dynamic>? ?? [];
    for (var d in details) {
      if (d['questionId'] == questionId) return d['isCorrect'] == true;
    }
    return false;
  }

  // جيب الـ correctOptionId من نتيجة الـ submit
  int? _getCorrectOptionId(int questionId) {
    if (_submitResult == null) return null;
    final details = _submitResult!['details'] as List<dynamic>? ?? [];
    for (var d in details) {
      if (d['questionId'] == questionId) return d['correctOptionId'];
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F3),
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: Column(children: [
          Text(widget.courseName, style: const TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
          Text("Lecture ${widget.lectureNumber}", style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ]),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF1B61FF)))
          : errorMessage.isNotEmpty
          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.error_outline, size: 60, color: Colors.red), const SizedBox(height: 16),
        Text(errorMessage, style: const TextStyle(color: Colors.red)), const SizedBox(height: 16),
        ElevatedButton(onPressed: () { setState(() { isLoading = true; errorMessage = ''; }); _fetchQuestions(); }, child: const Text("إعادة المحاولة")),
      ]))
          : _questions.isEmpty
          ? const Center(child: Text("لا توجد أسئلة متاحة لهذه المحاضرة", style: TextStyle(fontSize: 16, color: Colors.grey)))
          : Column(children: [
        Expanded(child: (_isFinished && !_showAnswersMode) ? _buildFinalResult() : _buildQuestionFlow()),
        QuickNavBar(
          selectedIndex: 4, lectureId: widget.lectureId, showNotes: false,
          destinationVideo: VideoLectureScreen(courseName: widget.courseName, lectureNumber: widget.lectureNumber, lectureId: widget.lectureId),
          destinationPDF: PDFViewScreen(courseName: widget.courseName, lectureNumber: widget.lectureNumber, lectureId: widget.lectureId),
          destinationMindMap: MindMapScreen(courseName: widget.courseName, lectureNumber: widget.lectureNumber, lectureId: widget.lectureId),
          destinationPodcast: PodcastScreen(courseName: widget.courseName, lectureNumber: widget.lectureNumber, lectureId: widget.lectureId),
          destinationQuestions: QuestionBankScreen(courseName: widget.courseName, lectureNumber: widget.lectureNumber, lectureId: widget.lectureId),
        ),
      ]),
    );
  }

  Widget _buildQuestionFlow() {
    int answered = _userAnswers.length;
    return Column(children: [
      _buildStatsRow("$answered", "${_questions.length} Questions"),
      Expanded(
        child: PageView.builder(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _questions.length,
          onPageChanged: (i) => setState(() => _currentIndex = i),
          itemBuilder: (context, index) => _questionCard(_questions[index], index),
        ),
      ),
      _buildActionButtons(),
    ]);
  }

  Widget _questionCard(Map<String, dynamic> q, int index) {
    int questionId = q['id'];
    String questionText = q['text'] ?? '';
    String type = q['type'] ?? 'MCQ';
    List<dynamic> options = q['options'] ?? [];

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text("Question ${index + 1}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: type == 'MCQ' ? Colors.blue.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(type == 'MCQ' ? 'MCQ' : 'True/False',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: type == 'MCQ' ? Colors.blue : Colors.orange)),
              ),
            ]),
            const Divider(height: 30),
            Text(questionText, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            ...options.map((opt) {
              int optId = opt['id'];
              String optText = opt['text'] ?? '';
              bool isSelected = _userAnswers[questionId] == optId;

              Color? tileColor;
              Color borderColor = isSelected ? const Color(0xFF1B61FF) : Colors.grey.shade200;
              Widget? trailing;

              if (_showAnswersMode) {
                int? correctId = _getCorrectOptionId(questionId);
                if (optId == correctId) {
                  tileColor = Colors.green.withOpacity(0.1);
                  borderColor = Colors.green;
                  trailing = const Icon(Icons.check_circle, color: Colors.green);
                } else if (isSelected && optId != correctId) {
                  tileColor = Colors.red.withOpacity(0.1);
                  borderColor = Colors.red;
                  trailing = const Icon(Icons.cancel, color: Colors.red);
                }
              }

              return GestureDetector(
                onTap: _showAnswersMode ? null : () => setState(() => _userAnswers[questionId] = optId),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: tileColor ?? (isSelected && !_showAnswersMode ? const Color(0xFF1B61FF).withOpacity(0.08) : Colors.transparent),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: borderColor, width: 1.5),
                  ),
                  child: Row(children: [
                    if (!_showAnswersMode) Icon(isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                        color: isSelected ? const Color(0xFF1B61FF) : Colors.grey, size: 20),
                    if (_showAnswersMode && trailing != null) trailing,
                    if (_showAnswersMode && trailing == null) const Icon(Icons.radio_button_off, color: Colors.grey, size: 20),
                    const SizedBox(width: 10),
                    Expanded(child: Text(optText, style: const TextStyle(fontSize: 13))),
                  ]),
                ),
              );
            }).toList(),
          ]),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    bool isLast = _currentIndex == _questions.length - 1;
    int currentQId = _questions[_currentIndex]['id'];
    bool hasAnswer = _userAnswers.containsKey(currentQId);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        if (_currentIndex > 0)
          TextButton.icon(
            onPressed: () => _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.ease),
            icon: const Icon(Icons.arrow_back_ios, size: 16), label: const Text("Previous"),
          )
        else const SizedBox(),
        SizedBox(
          width: 160, height: 50,
          child: ElevatedButton(
            onPressed: (!hasAnswer && !_showAnswersMode) ? null : () async {
              if (isLast) {
                if (_showAnswersMode) {
                  setState(() { _showAnswersMode = false; _isFinished = true; });
                } else {
                  // إرسال الإجابات
                  showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator(color: Color(0xFF1B61FF))));
                  await _submitAnswers();
                  if (mounted) Navigator.pop(context); // إغلاق اللودينج
                }
              } else {
                _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.ease);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1B61FF).withOpacity((!hasAnswer && !_showAnswersMode) ? 0.5 : 1.0),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(isLast ? (_showAnswersMode ? "To Result" : "Finish") : "Next Question", style: const TextStyle(color: Colors.white)),
          ),
        ),
      ]),
    );
  }

  Widget _buildFinalResult() {
    int correct = _submitResult?['correct'] ?? 0;
    int total = _submitResult?['total'] ?? _questions.length;
    int percentage = _submitResult?['percentage'] ?? 0;

    return SingleChildScrollView(child: Column(children: [
      _buildStatsRow("$correct / $total", "Accuracy: $percentage%"),
      const Padding(padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Align(alignment: Alignment.centerLeft, child: Text("Question List", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))),
      GridView.builder(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 2.8, mainAxisSpacing: 10, crossAxisSpacing: 10),
        itemCount: _questions.length,
        itemBuilder: (context, i) {
          int qId = _questions[i]['id'];
          bool isCorrect = _isQuestionCorrect(qId);
          bool wasAnswered = _userAnswers.containsKey(qId);
          return Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade100)),
            child: Row(children: [
              const SizedBox(width: 10),
              Icon(wasAnswered ? (isCorrect ? Icons.check_circle : Icons.cancel) : Icons.remove_circle_outline,
                  color: wasAnswered ? (isCorrect ? Colors.green : Colors.red) : Colors.grey, size: 22),
              const SizedBox(width: 10),
              Text("Question ${i + 1}")
            ]),
          );
        },
      ),
      Padding(padding: const EdgeInsets.all(20), child: Row(children: [
        Expanded(child: OutlinedButton(
          onPressed: () { setState(() { _showAnswersMode = true; _currentIndex = 0; }); _pageController.jumpToPage(0); },
          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          child: const Text("View Answers", style: TextStyle(color: Colors.black87)),
        )),
        const SizedBox(width: 15),
        Expanded(child: ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B61FF), padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          child: const Text("Back", style: TextStyle(color: Colors.white)),
        )),
      ])),
    ]));
  }

  Widget _buildStatsRow(String solved, String info) {
    return Padding(padding: const EdgeInsets.all(20), child: Row(children: [
      _miniStat("Solved", solved), const SizedBox(width: 15), _miniStat("Info", info),
    ]));
  }

  Widget _miniStat(String t, String v) {
    return Expanded(child: Container(padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.shade200)),
      child: Column(children: [Text(t, style: const TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 8), Text(v, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))]),
    ));
  }
}
