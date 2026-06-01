import 'dart:convert';
import 'package:finalproject/Lecturecontentscreen.dart';
import 'package:finalproject/coursesscreen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:finalproject/Apiconstant.dart';

class QuestionPlay extends StatefulWidget {
  final String courseName;
  final String lectureNumber;
  final int lectureId;
  final int? subjectId;

  const QuestionPlay({
    super.key,
    required this.courseName,
    required this.lectureNumber,
    required this.lectureId,
    this.subjectId,
  });

  @override
  State<QuestionPlay> createState() => _QuestionPlayState();
}

class _QuestionPlayState extends State<QuestionPlay> {
  int _screenState = 0; // 0: Loading/Check, 1: Quiz, 2: Result
  int _currentIndex = 0;
  final PageController _pageController = PageController();
  bool _showAnswersMode = false;

  // بيانات من الـ API
  bool isLoading = true;
  bool isAvailable = false;
  String errorMessage = '';
  List<Map<String, dynamic>> _questions = [];
  Map<int, int> _userAnswers = {}; // questionId -> selectedOptionId
  Map<String, dynamic>? _submitResult;
  Map<String, dynamic>? _historyData;

  @override
  void initState() {
    super.initState();
    _checkAvailability();
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> _checkAvailability() async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/Quiz/available/${widget.lectureId}'),
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          isAvailable = data['isAvailable'] == true;
          isLoading = false;
          _screenState = 0;
        });
        if (isAvailable) await _fetchHistory();
      } else {
        setState(() { errorMessage = 'فشل التحقق: ${response.statusCode}'; isLoading = false; });
      }
    } catch (e) {
      setState(() { errorMessage = 'خطأ: $e'; isLoading = false; });
    }
  }

  Future<void> _fetchHistory() async {
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/Quiz/history/${widget.lectureId}'),
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        setState(() => _historyData = json.decode(response.body));
      }
    } catch (_) {}
  }

  Future<void> _startQuiz() async {
    setState(() => isLoading = true);
    try {
      final token = await _getToken();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/Quiz/start/${widget.lectureId}'),
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List<dynamic> list = json.decode(response.body);
        setState(() {
          _questions = list.map((q) => q as Map<String, dynamic>).toList();
          _userAnswers = {};
          _submitResult = null;
          _showAnswersMode = false;
          _currentIndex = 0;
          _screenState = 1;
          isLoading = false;
        });
      } else {
        setState(() { errorMessage = 'فشل تحميل الأسئلة: ${response.statusCode}'; isLoading = false; });
      }
    } catch (e) {
      setState(() { errorMessage = 'خطأ: $e'; isLoading = false; });
    }
  }

  Future<void> _submitAnswers() async {
    try {
      final token = await _getToken();
      List<Map<String, int>> payload = [];
      _userAnswers.forEach((qId, optId) => payload.add({"questionId": qId, "selectedOptionId": optId}));

      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/Quiz/submit'),
        headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
        body: json.encode({"lectureId": widget.lectureId, "answers": payload}),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        setState(() { _submitResult = json.decode(response.body); _screenState = 2; });
        await _fetchHistory();
      } else {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("فشل الإرسال: ${response.statusCode}"), backgroundColor: Colors.red));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("خطأ: $e"), backgroundColor: Colors.red));
    }
  }

  bool _isCorrect(int qId) {
    if (_submitResult == null) return false;
    for (var d in (_submitResult!['details'] ?? [])) { if (d['questionId'] == qId) return d['isCorrect'] == true; }
    return false;
  }

  int? _getCorrectOptionId(int qId) {
    if (_submitResult == null) return null;
    for (var d in (_submitResult!['details'] ?? [])) { if (d['questionId'] == qId) return d['correctOptionId']; }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F3),
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20), onPressed: () => Navigator.pop(context)),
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
        ElevatedButton(onPressed: () { setState(() { isLoading = true; errorMessage = ''; }); _checkAvailability(); }, child: const Text("إعادة المحاولة")),
      ]))
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_screenState == 0) return isAvailable ? _buildStartScreen() : _buildLockedScreen();
    if (_screenState == 2) return _buildResultScreen();
    return _buildQuizFlow();
  }

  // ==================== شاشة القفل ====================
  Widget _buildLockedScreen() {
    return Center(child: Padding(padding: const EdgeInsets.all(30), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.lock_outline, size: 80, color: Colors.grey),
      const SizedBox(height: 20),
      const Text("Quiz Locked 🔒", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      Text("You need to complete all sections first:\n✅ Video\n✅ Audio\n✅ MindMap\n✅ Question Bank",
          textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600, fontSize: 15, height: 1.6)),
      const SizedBox(height: 30),
      SizedBox(width: double.infinity, height: 50, child: ElevatedButton(
        onPressed: () => Navigator.pop(context),
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B61FF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        child: const Text("Go Back", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      )),
    ])));
  }

  // ==================== شاشة البداية ====================
  Widget _buildStartScreen() {
    int attempts = _historyData?['attempts'] ?? 0;
    int avgScore = _historyData?['avgScore'] ?? 0;
    int lastScore = _historyData?['lastScore'] ?? 0;

    return Column(children: [
      _buildStatsHeader("$attempts", "$lastScore%", "$avgScore%"),
      const Spacer(),
      Image.asset('logo/ae8e76eda0a4a31c247f644e96a403b3ab29d48f.png', height: 200,
          errorBuilder: (c, e, s) => const Icon(Icons.assignment, size: 150, color: Colors.orange)),
      const SizedBox(height: 20),
      const Text("Ready to Test Your Knowledge?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const Padding(padding: EdgeInsets.symmetric(horizontal: 40, vertical: 10),
          child: Text("Tap \"Start Quiz\" to begin your challenge!", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey))),
      const Spacer(),
      Padding(padding: const EdgeInsets.all(20), child: SizedBox(width: double.infinity, height: 55,
        child: ElevatedButton(
          onPressed: _startQuiz,
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B61FF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
          child: const Text("Start Quiz", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      )),
    ]);
  }

  // ==================== شاشة الأسئلة ====================
  Widget _buildQuizFlow() {
    return Column(children: [
      Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: LinearProgressIndicator(
            value: (_currentIndex + 1) / _questions.length,
            backgroundColor: Colors.grey.shade200,
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF1B61FF)),
            minHeight: 6,
          )),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Align(alignment: Alignment.centerRight,
              child: Text("${_currentIndex + 1} / ${_questions.length}", style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)))),
      Expanded(child: PageView.builder(
        controller: _pageController, physics: const NeverScrollableScrollPhysics(),
        itemCount: _questions.length,
        onPageChanged: (i) => setState(() => _currentIndex = i),
        itemBuilder: (ctx, index) => _questionCard(_questions[index], index),
      )),
      _buildNavButtons(),
    ]);
  }

  Widget _questionCard(Map<String, dynamic> q, int index) {
    int qId = q['id'];
    String text = q['text'] ?? '';
    String type = q['type'] ?? 'MCQ';
    List<dynamic> options = q['options'] ?? [];

    return SingleChildScrollView(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text("Question ${index + 1}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: type == 'MCQ' ? Colors.blue.withOpacity(0.1) : Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Text(type == 'MCQ' ? 'MCQ' : 'True/False', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: type == 'MCQ' ? Colors.blue : Colors.orange))),
          ]),
          const Divider(height: 30),
          Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          ...options.map((opt) {
            int optId = opt['id'];
            bool isSel = _userAnswers[qId] == optId;
            Color borderC = isSel ? const Color(0xFF1B61FF) : Colors.grey.shade200;
            Color? bgC;
            Widget? icon;

            if (_showAnswersMode) {
              int? correctId = _getCorrectOptionId(qId);
              if (optId == correctId) { bgC = Colors.green.withOpacity(0.1); borderC = Colors.green; icon = const Icon(Icons.check_circle, color: Colors.green); }
              else if (isSel) { bgC = Colors.red.withOpacity(0.1); borderC = Colors.red; icon = const Icon(Icons.cancel, color: Colors.red); }
            }

            return GestureDetector(
              onTap: _showAnswersMode ? null : () => setState(() => _userAnswers[qId] = optId),
              child: Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: bgC ?? (isSel && !_showAnswersMode ? const Color(0xFF1B61FF).withOpacity(0.08) : Colors.transparent),
                    borderRadius: BorderRadius.circular(10), border: Border.all(color: borderC, width: 1.5)),
                child: Row(children: [
                  icon ?? Icon(isSel ? Icons.radio_button_checked : Icons.radio_button_off, color: isSel ? const Color(0xFF1B61FF) : Colors.grey, size: 20),
                  const SizedBox(width: 10),
                  Expanded(child: Text(opt['text'] ?? '', style: const TextStyle(fontSize: 13))),
                ]),
              ),
            );
          }).toList(),
        ]),
      ),
    ));
  }

  Widget _buildNavButtons() {
    bool isLast = _currentIndex == _questions.length - 1;
    int curQId = _questions[_currentIndex]['id'];
    bool hasAns = _userAnswers.containsKey(curQId);

    return Padding(padding: const EdgeInsets.all(20), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      _currentIndex > 0 ? TextButton.icon(onPressed: () => _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.ease),
          icon: const Icon(Icons.arrow_back_ios, size: 16), label: const Text("Previous")) : const SizedBox(),
      SizedBox(width: 160, height: 50, child: ElevatedButton(
        onPressed: (!hasAns && !_showAnswersMode) ? null : () async {
          if (isLast) {
            if (_showAnswersMode) { setState(() { _showAnswersMode = false; _screenState = 2; }); }
            else {
              showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator(color: Color(0xFF1B61FF))));
              await _submitAnswers();
              if (mounted) Navigator.pop(context);
            }
          } else { _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.ease); }
        },
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B61FF).withOpacity((!hasAns && !_showAnswersMode) ? 0.5 : 1.0),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        child: Text(isLast ? (_showAnswersMode ? "To Result" : "Finish") : "Next", style: const TextStyle(color: Colors.white)),
      )),
    ]));
  }

  // ==================== شاشة النتيجة ====================
  Widget _buildResultScreen() {
    int score = _submitResult?['score'] ?? 0;
    int total = _submitResult?['total'] ?? _questions.length;
    int percentage = _submitResult?['percentage'] ?? 0;
    int attempts = _historyData?['attempts'] ?? 0;

    return SingleChildScrollView(child: Column(children: [
      _buildStatsHeader("$attempts", "$percentage%", "$score / $total"),
      const Padding(padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Align(alignment: Alignment.centerLeft, child: Text("Question List", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))),
      GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 2.8, mainAxisSpacing: 10, crossAxisSpacing: 10),
          itemCount: _questions.length,
          itemBuilder: (ctx, i) {
            int qId = _questions[i]['id'];
            bool answered = _userAnswers.containsKey(qId);
            bool correct = _isCorrect(qId);
            return Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade100)),
              child: Row(children: [
                const SizedBox(width: 10),
                Icon(answered ? (correct ? Icons.check_circle : Icons.cancel) : Icons.remove_circle_outline,
                    color: answered ? (correct ? Colors.green : Colors.red) : Colors.grey, size: 22),
                const SizedBox(width: 10), Text("Question ${i + 1}"),
              ]),
            );
          }),
      Padding(padding: const EdgeInsets.all(20), child: Row(children: [
        Expanded(child: OutlinedButton(
          onPressed: () { setState(() { _showAnswersMode = true; _screenState = 1; _currentIndex = 0; }); _pageController.jumpToPage(0); },
          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          child: const Text("View Answers", style: TextStyle(color: Colors.black87)),
        )),
        const SizedBox(width: 15),
        Expanded(child: ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B61FF), padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          child: const Text("Back To Course", style: TextStyle(color: Colors.white)),
        )),
      ])),
    ]));
  }

  Widget _buildStatsHeader(String attempts, String score, String info) {
    return Padding(padding: const EdgeInsets.all(20), child: Row(children: [
      _stat("Attempts", attempts), const SizedBox(width: 10),
      _stat("Score", score), const SizedBox(width: 10),
      _stat("Result", info),
    ]));
  }

  Widget _stat(String t, String v) => Expanded(child: Container(padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.shade200)),
    child: Column(children: [Text(t, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)), const SizedBox(height: 6),
      Text(v, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))]),
  ));
}
