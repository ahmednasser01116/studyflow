import 'package:finalproject/Quizattemp.dart';
import 'package:flutter/material.dart';

class QuestionBankParactise extends StatefulWidget {
  final bool isInitialViewMode; // أضف السطر ده

  const QuestionBankParactise({
    super.key,
    this.isInitialViewMode = false, // وأضف السطر ده كقيمة افتراضية
  });

  @override
  State<QuestionBankParactise> createState() => _QuestionBankParactiseState();
}

class _QuestionBankParactiseState extends State<QuestionBankParactise> {
  int _currentIndex = 0;
  int _correctCount = 0;
  int _solvedCount = 0;
  int? _selectedOption;
  bool _showFeedback = false;
  bool _isLastAnswerCorrect = false;

  bool _showQuestionList = false;
  bool _isViewOnlyMode = false; // وضع العرض فقط (لمنع التعديل)

  // تخزين الاختيارات التي اختارها المستخدم
  List<int?> _userChoices = [];
  // تخزين نتائج الصح والخطأ
  List<bool> _userResults = [];

  final List<Map<String, dynamic>> _questions = [
    {
      "question": "What is the OpenMP ?",
      "options": [
        "A programming model and API for developing shared-memory parallel applications",
        "A distributed file system used primarily for clusters",
        "An operating system kernel designed for real-time systems.",
        "A protocol for secure network communication."
      ],
      "answer": 0
    },
    {
      "question": "Which of the following is a benefit of parallel processing?",
      "options": [
        "Reduced computation time",
        "Increased execution time",
        "Higher power consumption",
        "Simple hardware design"
      ],
      "answer": 0
    },
  ];


  @override
  @override
  void initState() {
    super.initState();
    // السطر اللي تحت ده هو اللي بيربط الحالة اللي جاية من برا بالصفحة
    _isViewOnlyMode = widget.isInitialViewMode;
    _userChoices = List.filled(_questions.length, null);
  }

  void _handleOptionSelected(int index) {
    if (_showFeedback || _isViewOnlyMode) return; // منع التعديل في وضع العرض

    setState(() {
      _selectedOption = index;
      _userChoices[_currentIndex] = index;
      _showFeedback = true;

      bool isCorrect = index == _questions[_currentIndex]['answer'];
      _isLastAnswerCorrect = isCorrect;

      _userResults.add(isCorrect);
      if (isCorrect) _correctCount++;
    });

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) setState(() => _showFeedback = false);
    });
  }

  void _nextQuestion() {
    setState(() {
      if (!_isViewOnlyMode) _solvedCount++;

      if (_currentIndex < _questions.length - 1) {
        _currentIndex++;
        _selectedOption = _userChoices[_currentIndex];
        _showFeedback = false;
      } else {
        _showQuestionList = true;
      }
    });
  }

  // دالة لتشغيل زر View Result لعرض سؤال محدد
  void _viewSpecificQuestion(int index) {
    setState(() {
      _currentIndex = index;
      _selectedOption = _userChoices[index];
      _showQuestionList = false;
      _isViewOnlyMode = true; // تفعيل وضع القراءة فقط
    });
  }

  void _resetQuiz() {
    setState(() {
      _currentIndex = 0;
      _correctCount = 0;
      _solvedCount = 0;
      _selectedOption = null;
      _showFeedback = false;
      _showQuestionList = false;
      _isViewOnlyMode = false;
      _userResults.clear();
      _userChoices = List.filled(_questions.length, null);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F3),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(
          color: Colors.black,
          onPressed: () {
            if (_isViewOnlyMode) {
              setState(() => _showQuestionList = true); // العودة للقائمة من وضع العرض
            } else {
              Navigator.pop(context);
            }
          },
        ),
        title: const Text("Question Bank", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildStatBox("Solved", "$_solvedCount", "${_questions.length} Questions"),
                    const SizedBox(width: 15),
                    _buildStatBox("Correct", "$_correctCount", "Accuracy: ${(_questions.isEmpty ? 0 : (_correctCount / _questions.length * 100)).toInt()}%"),
                  ],
                ),
                const SizedBox(height: 25),
                Expanded(
                  child: _showQuestionList
                      ? _buildQuestionListResult()
                      : _buildQuestionCard(),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: _showQuestionList
                      ? _buildResultButtons()
                      : _buildNextButton(),
                ),
              ],
            ),
          ),
          if (_showFeedback)
            Positioned(
              top: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 8),
                decoration: BoxDecoration(
                  color: _isLastAnswerCorrect ? const Color(0xFF19C18F) : Colors.redAccent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(_isLastAnswerCorrect ? "True" : "False",
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Question ${_currentIndex + 1}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              if (_isViewOnlyMode)
                const Badge(label: Text("View Mode"), backgroundColor: Colors.orange),
            ],
          ),
          const Divider(),
          const SizedBox(height: 10),
          Text(_questions[_currentIndex]['question'], style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          ...List.generate(4, (index) => _buildOptionTile(index)),
        ],
      ),
    );
  }

  Widget _buildQuestionListResult() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Question List", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 15),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, childAspectRatio: 2.8, crossAxisSpacing: 10, mainAxisSpacing: 10,
            ),
            itemCount: _questions.length,
            itemBuilder: (context, index) {
              bool isCorrect = index < _userResults.length ? _userResults[index] : false;
              return InkWell(
                onTap: () => _viewSpecificQuestion(index), // الضغط لمشاهدة السؤال
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade100),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 10),
                      Icon(isCorrect ? Icons.check_circle : Icons.cancel, color: isCorrect ? Colors.green : Colors.red),
                      const SizedBox(width: 10),
                      Text("Question ${index + 1}", style: const TextStyle(fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildResultButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () {
              // عند الضغط يفتح أول سؤال في وضع العرض
              _viewSpecificQuestion(0);
            },
            style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text("View Result", style: TextStyle(color: Colors.black)),
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              // هذا هو أمر الانتقال لشاشة الـ Attempt History
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AttemptHistoryScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1B61FF),
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("Practice Again", style: TextStyle(color: Colors.white)),
          ),
        ),
      ],
    );
  }

  Widget _buildNextButton() {
    bool isLast = _currentIndex == _questions.length - 1;
    return Align(
      alignment: Alignment.centerRight,
      child: SizedBox(
        width: 150,
        height: 50,
        child: ElevatedButton(
          onPressed: (_selectedOption == null) ? null : _nextQuestion,
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B61FF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          child: Text(isLast ? (_isViewOnlyMode ? "Back to List" : "Finish") : "Next Question", style: const TextStyle(color: Colors.white)),
        ),
      ),
    );
  }

  Widget _buildStatBox(String title, String value, String sub) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.blue.shade50)),
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(sub, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile(int index) {
    bool isSelected = _selectedOption == index;
    // تحديد لون الخيار في وضع العرض (أخضر للصح، أحمر للخطأ)
    Color? getTileColor() {
      if (!_isViewOnlyMode) return isSelected ? const Color(0xFF1B61FF).withOpacity(0.05) : Colors.transparent;
      if (index == _questions[_currentIndex]['answer']) return Colors.green.withOpacity(0.1);
      if (isSelected && index != _questions[_currentIndex]['answer']) return Colors.red.withOpacity(0.1);
      return Colors.transparent;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: getTileColor(),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isSelected ? const Color(0xFF1B61FF) : Colors.grey.shade100),
      ),
      child: RadioListTile<int>(
        value: index,
        groupValue: _selectedOption,
        activeColor: const Color(0xFF1B61FF),
        title: Text(_questions[_currentIndex]['options'][index], style: const TextStyle(fontSize: 13)),
        // تعطيل الضغط إذا كنا في وضع العرض
        onChanged: _isViewOnlyMode ? null : (val) => _handleOptionSelected(val!),
      ),
    );
  }
}