import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class StudyTask {
  final String subject;
  final String topic;
  final String taskType;
  final String status;
  final Color statusColor;

  StudyTask({
    required this.subject,
    required this.topic,
    required this.taskType,
    this.status = "In progress",
    this.statusColor = Colors.blue,
  });
}

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  DateTime selectedDate = DateTime.now();

  // قائمة المهام (اجعلها فارغة [] لتجربة شكل الصورة التعبيرية)
  List<StudyTask> tasks = [];

  String selectedSubject = "Choose the subject";
  String selectedTopic = "Choose the topic";
  String selectedTask = "Choose the task";

  @override
  Widget build(BuildContext context) {
    bool isFormComplete = selectedSubject != "Choose the subject" &&
        selectedTopic != "Choose the topic" &&
        selectedTask != "Choose the task";

    return Column(
      children: [
        _buildCalendarHeader(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            children: [
              const SizedBox(height: 10),

              // --- منطق عرض الصورة أو المهام ---
              if (tasks.isEmpty)
                _buildEmptyState() // عرض الصورة والرسالة لو القائمة فاضية
              else
                ...tasks.map((task) => _buildTaskCard(task)).toList(),

              const SizedBox(height: 25),

              _inputLabel("Choose the subject"),
              _customDropdown(selectedSubject, onTap: () => _showPicker(context, "Choose the subject",
                  ["Parallel Processing", "Internet of Things", "Data Communication", "Cloud Computing"],
                      (val) => setState(() => selectedSubject = val)), isPlaceholder: selectedSubject == "Choose the subject"),

              _inputLabel("Choose the topic"),
              _customDropdown(selectedTopic, onTap: () => _showPicker(context, "Choose the topic",
                  ["Lec 1", "Lec 2", "Lec 3", "Lec 4", "Lec 5", "Lec 6"],
                      (val) => setState(() => selectedTopic = val)), isPlaceholder: selectedTopic == "Choose the topic"),

              _inputLabel("Choose the task"),
              _customDropdown(selectedTask, onTap: () => _showPicker(context, "Choose the task",
                  ["Chapter PDF", "Chapter video", "Chapter podcast", "Chapter mind map", "Chapter test"],
                      (val) => setState(() => selectedTask = val)), isPlaceholder: selectedTask == "Choose the task"),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: isFormComplete ? () {
                    setState(() {
                      tasks.add(StudyTask(
                        subject: selectedSubject,
                        topic: selectedTopic,
                        taskType: selectedTask.replaceAll("Chapter ", ""),
                      ));
                      selectedSubject = "Choose the subject";
                      selectedTopic = "Choose the topic";
                      selectedTask = "Choose the task";
                    });
                  } : null,
                  icon: const Icon(Icons.add_circle_outline, color: Colors.white),
                  label: const Text("Add task", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isFormComplete ? const Color(0xFF2962FF) : const Color(0xFFBDD1FF),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: isFormComplete ? 2 : 0,
                  ),
                ),
              ),
              const SizedBox(height: 120),
            ],
          ),
        ),
      ],
    );
  }

  // --- الـ Widget الخاص بالحالة الفارغة (الصورة والرسالة) ---
  Widget _buildEmptyState() {
    return Column(
      children: [
        const SizedBox(height: 20),
        // مكان الصورة الـ Asset
        Image.asset(
          'logo/planner.png', // حط مسار صورتك هنا
          height: 150,
          errorBuilder: (context, error, stackTrace) {
            // أيقونة بديلة تظهر لو الصورة مش موجودة لسه
            return const Icon(Icons.assignment_outlined, size: 80, color: Colors.grey);
          },
        ),
        const SizedBox(height: 15),
        const Text(
          "Your plan for today is empty!",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D3142)),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Text(
            "Let's get started by adding your first task",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
        ),
      ],
    );
  }

  // [باقي دوال التصميم: _buildCalendarHeader, _buildTaskCard, _showPicker, إلخ... كما هي]
  // ... (تكملة الكود السابق لضمان العمل الكامل)

  Widget _buildCalendarHeader() {
    List<DateTime> days = List.generate(31, (index) => DateTime.now().add(Duration(days: index - 15)));
    return Padding(
      padding: const EdgeInsets.fromLTRB(25, 20, 0, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 25),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Today's plan", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    Text("Here's what you need to study today", style: TextStyle(color: Colors.grey, fontSize: 13)),
                  ],
                ),
                GestureDetector(
                  onTap: () async {
                    DateTime? pickedDate = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (pickedDate != null) setState(() => selectedDate = pickedDate);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade100)),
                    child: const Icon(Icons.calendar_month_outlined, color: Colors.black54),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          SizedBox(
            height: 70,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: days.length,
              itemBuilder: (context, index) {
                DateTime day = days[index];
                bool isSelected = day.day == selectedDate.day && day.month == selectedDate.month;
                return GestureDetector(
                  onTap: () => setState(() => selectedDate = day),
                  child: Container(
                    width: 50,
                    margin: const EdgeInsets.only(right: 15),
                    child: Column(
                      children: [
                        Text(DateFormat('EEE').format(day), style: TextStyle(color: isSelected ? const Color(0xFF2962FF) : Colors.grey, fontSize: 12)),
                        const SizedBox(height: 8),
                        Text(day.day.toString(), style: TextStyle(color: isSelected ? const Color(0xFF2962FF) : Colors.black, fontSize: 16, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                        if (isSelected) Container(margin: const EdgeInsets.only(top: 4), height: 4, width: 4, decoration: const BoxDecoration(color: Color(0xFF2962FF), shape: BoxShape.circle)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(StudyTask task) {
    return Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.shade100)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(task.subject, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2D3142))),
            Row(children: [Icon(Icons.circle, size: 8, color: task.statusColor), const SizedBox(width: 6), Text(task.status, style: const TextStyle(fontSize: 12, color: Colors.grey))])]),
          const SizedBox(height: 4),
          Text("${task.topic} ${task.taskType}", style: const TextStyle(color: Colors.grey, fontSize: 13))]));
  }

  void _showPicker(BuildContext context, String title, List<String> options, Function(String) onSelect) {
    showModalBottomSheet(context: context, backgroundColor: Colors.white, isScrollControlled: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
        builder: (context) => Container(padding: const EdgeInsets.all(25), constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D3142))),
                IconButton(icon: const Icon(Icons.close, color: Colors.red, size: 20), onPressed: () => Navigator.pop(context))]),
              const SizedBox(height: 15),
              Flexible(child: ListView.builder(shrinkWrap: true, itemCount: options.length, itemBuilder: (context, index) => _pickerItem(options[index], onSelect)))],
            )));
  }

  Widget _pickerItem(String name, Function(String) onSelect) {
    return Container(width: double.infinity, margin: const EdgeInsets.only(bottom: 12),
        child: OutlinedButton(onPressed: () { onSelect(name); Navigator.pop(context); },
            style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 18), side: BorderSide(color: Colors.blue.withOpacity(0.1)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: Text(name, style: const TextStyle(color: Color(0xFF2D3142), fontSize: 15, fontWeight: FontWeight.w500))));
  }

  Widget _customDropdown(String hint, {VoidCallback? onTap, bool isPlaceholder = false}) {
    return GestureDetector(onTap: onTap, child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade100)),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(hint, style: TextStyle(color: isPlaceholder ? Colors.grey : Colors.black87, fontSize: 14)),
          const Icon(Icons.keyboard_arrow_down, color: Colors.grey)])));
  }

  Widget _inputLabel(String label) => Padding(padding: const EdgeInsets.only(bottom: 8, top: 15), child: Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)));
}