import 'package:finalproject/RandomeParactise.dart';
import 'package:flutter/material.dart';

class AttemptHistoryScreen extends StatefulWidget {
  const AttemptHistoryScreen({super.key});

  @override
  State<AttemptHistoryScreen> createState() => _AttemptHistoryScreenState();
}

class _AttemptHistoryScreenState extends State<AttemptHistoryScreen> {
  String? selectedSubject;

  // --- دالة الانتقال لصفحة الأسئلة ---
  // لو isViewMode بـ true هيروح يراجع، لو false هيبدأ امتحان جديد
  void _navigateToQuiz({bool isViewMode = false}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuestionBankParactise(
          // هنا بنبعت للـ Constructor بتاع صفحة الأسئلة إننا عايزين وضع العرض
          // تأكد إن ملف RandomeParactise بيستقبل الـ parameters دي
          isInitialViewMode: isViewMode,
        ),
      ),
    );
  }

  void _showCustomTestSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(width: 40),
                      const Expanded(
                        child: Text(
                          "You can select one or more subjects below to build your custom test",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.close, color: Colors.red, size: 24),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  _buildSubjectItem("Parallel Processing", setSheetState),
                  _buildSubjectItem("Internet of Things", setSheetState),
                  _buildSubjectItem("Cloud Computing", setSheetState),
                  _buildSubjectItem("Data Communication", setSheetState),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: selectedSubject == null
                          ? null
                          : () {
                        Navigator.pop(context); // نقفل الشيت
                        _navigateToQuiz(isViewMode: false); // نبدأ امتحان جديد
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: selectedSubject == null
                            ? const Color(0xFF90B6FF).withOpacity(0.5)
                            : const Color(0xFF1B61FF),
                        disabledBackgroundColor: const Color(0xFF90B6FF).withOpacity(0.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text("Start", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSubjectItem(String name, StateSetter setSheetState) {
    bool isSelected = selectedSubject == name;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      child: OutlinedButton(
        onPressed: () => setSheetState(() => selectedSubject = name),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 15),
          side: BorderSide(color: isSelected ? const Color(0xFF1B61FF) : Colors.grey.shade200, width: isSelected ? 2 : 1),
          backgroundColor: isSelected ? const Color(0xFF1B61FF).withOpacity(0.05) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(name, style: TextStyle(color: isSelected ? const Color(0xFF1B61FF) : Colors.black87, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F3),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: const Text("Question Bank", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildStatsHeader(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Align(alignment: Alignment.centerLeft, child: Text("Attempt Histroy", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _buildAttemptCard("Attempt 2", "6/10", "12 Aug"),
                _buildAttemptCard("Attempt 1", "10/10", "9 Aug"),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildActionButton("Start Random Practice", const Color(0xFF1B61FF), Colors.white, () => _navigateToQuiz(isViewMode: false)),
                const SizedBox(height: 12),
                _buildActionButton("Create Custom Practice", Colors.white, Colors.black, _showCustomTestSheet, isOutlined: true),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildStatsHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.blue.shade50)),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _StatItem(label: "Attempts", value: "2"),
            VerticalDivider(color: Colors.grey),
            _StatItem(label: "Avg Score", value: "70%"),
            VerticalDivider(color: Colors.grey),
            _StatItem(label: "Last Score", value: "60%"),
          ],
        ),
      ),
    );
  }

  Widget _buildAttemptCard(String title, String score, String date) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade100)),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            width: double.infinity,
            decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: const BorderRadius.vertical(top: Radius.circular(12))),
            child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(score, style: const TextStyle(color: Colors.grey)),
                Text(date, style: const TextStyle(color: Colors.grey)),
                // --- هنا التصليح: زر الـ View Result شغال دلوقت ---
                GestureDetector(
                  onTap: () => _navigateToQuiz(isViewMode: true),
                  child: const Text(
                    "View Result",
                    style: TextStyle(color: Color(0xFF1B61FF), fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String text, Color bg, Color txt, VoidCallback onTap, {bool isOutlined = false}) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: isOutlined
          ? OutlinedButton(onPressed: onTap, style: OutlinedButton.styleFrom(side: BorderSide(color: Colors.grey.shade200), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: Text(text, style: TextStyle(color: txt, fontSize: 16)))
          : ElevatedButton(onPressed: onTap, style: ElevatedButton.styleFrom(backgroundColor: bg, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0), child: Text(text, style: TextStyle(color: txt, fontSize: 16, fontWeight: FontWeight.bold))),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label, value;
  const _StatItem({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Column(children: [Text(label, style: const TextStyle(fontWeight: FontWeight.bold)), Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))]);
  }
}