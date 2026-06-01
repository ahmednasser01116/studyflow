import 'dart:async';
import 'package:finalproject/Aichatscreen.dart';
import 'package:finalproject/Homequestiobak.dart';
import 'package:finalproject/Lecturecontentscreen.dart';
import 'package:finalproject/coursesscreen.dart';
import 'package:finalproject/Settingscreen.dart';
import 'package:finalproject/plannerscreen.dart';
import 'package:finalproject/NotificationScreen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:finalproject/Apiconstant.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, title: 'Learning App UI',
      theme: ThemeData(scaffoldBackgroundColor: const Color(0xFFFDF8F3), primarySwatch: Colors.blue, fontFamily: 'Arial'),
      home: const HomeScreen(),
    );
  }
}

class CourseFromApi {
  final int id, totalLectures, completedLectures, progressPercentage;
  final String name, description, doctorName;
  CourseFromApi({required this.id, required this.name, required this.description, required this.doctorName, required this.totalLectures, required this.completedLectures, required this.progressPercentage});
  factory CourseFromApi.fromJson(Map<String, dynamic> json) => CourseFromApi(
    id: json['id'] ?? 0, name: json['name'] ?? 'Unknown Course', description: json['description'] ?? '',
    doctorName: json['doctorName'] ?? 'Unknown Doctor', totalLectures: json['totalLectures'] ?? 0,
    completedLectures: json['completedLectures'] ?? 0, progressPercentage: json['progressPercentage'] ?? 0,
  );
  double get progress => progressPercentage / 100.0;
  String get progressString => "$progressPercentage%";
}

class HomeScreen extends StatefulWidget {
  final int initialIndex;
  const HomeScreen({super.key, this.initialIndex = 0});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<CourseFromApi> myCourses = [];
  bool isLoading = true;
  int? expandedCourseIndex;
  late int _selectedIndex;
  int _unreadNotifCount = 0;
  Timer? _notifTimer;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _fetchMyCourses();
    _fetchUnreadCount();
    _notifTimer = Timer.periodic(const Duration(seconds: 10), (_) => _fetchUnreadCount());
  }

  @override
  void dispose() {
    _notifTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchUnreadCount() async {
    await NotificationHelper.checkAndShowNewNotifications();
    final count = await NotificationHelper.getUnreadCount();
    if (mounted) setState(() => _unreadNotifCount = count);
  }

  Future<void> _fetchMyCourses() async {
    setState(() => isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('token');
    if (token == null || token.isEmpty) {
      setState(() => isLoading = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("يرجى تسجيل الدخول أولاً")));
      return;
    }
    final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.myCourses}');
    try {
      final response = await http.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() { myCourses = data.map((item) => CourseFromApi.fromJson(item)).toList(); isLoading = false; if (myCourses.isNotEmpty) expandedCourseIndex = 0; });
      } else {
        setState(() => isLoading = false);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("فشل تحميل الكورسات: ${response.statusCode}")));
      }
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("حدث خطأ: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _selectedIndex, children: [_buildOriginalHome(), _buildMyCoursesPage(), PlannerScreen()])),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildOriginalHome() {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    return Stack(children: [
      SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _buildHeader(), const SizedBox(height: 25),
          if (expandedCourseIndex != null && expandedCourseIndex! < myCourses.length) _buildExpandedContent(myCourses[expandedCourseIndex!]),
          const SizedBox(height: 25),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text("My Courses", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextButton(onPressed: () {}, child: const Text("View all", style: TextStyle(color: Colors.grey, fontSize: 12))),
          ]),
          if (myCourses.isEmpty) const Center(child: Padding(padding: EdgeInsets.all(20), child: Text("No courses enrolled yet", style: TextStyle(color: Colors.grey))))
          else ...List.generate(myCourses.length, (index) => _buildCourseListItem(index)),
          const SizedBox(height: 120),
        ]),
      ),
      Positioned(right: 25, bottom: 120, child: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AIChatScreen())),
        backgroundColor: const Color(0xFF2962FF), mini: true,
        child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
      )),
    ]);
  }

  Widget _buildMyCoursesPage() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Padding(padding: EdgeInsets.all(20.0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('My Courses', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2D3142))),
        SizedBox(height: 4), Text('4 courses in progress', style: TextStyle(fontSize: 16, color: Colors.grey)),
      ])),
      Expanded(child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: myCourses.map((c) => _newCourseCard(context, c.name, c.doctorName, c.description, c.progress, c.id, c.name)).toList()..add(const SizedBox(height: 120)),
      )),
    ]);
  }

  Widget _newCourseCard(BuildContext context, String title, String doctor, String description, double progress, int subjectId, String courseTitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(color: Colors.transparent, child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CourseDetailsScreen(courseTitle: courseTitle, subjectId: subjectId))),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.withOpacity(0.2))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Row(children: [const Icon(Icons.grid_view_rounded, color: Color(0xFF2D3142), size: 20), const SizedBox(width: 10), Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold))]),
              const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
            ]),
            const SizedBox(height: 4), Text(doctor, style: const TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8), Text(description, style: TextStyle(color: Colors.grey[600], fontSize: 12, height: 1.4)),
            const SizedBox(height: 15),
            LinearProgressIndicator(value: progress, backgroundColor: Colors.blue[50], valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange), minHeight: 6),
          ]),
        ),
      )),
    );
  }

  Widget _buildHeader() {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text("Welcome Ahmed", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        Text("Let's turn today's chaos into achievement", style: TextStyle(color: Colors.grey, fontSize: 13)),
      ]),
      Row(children: [
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
          child: Stack(children: [
            IconButton(icon: const Icon(Icons.notifications_outlined, color: Colors.black87), onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationScreen()));
              _fetchUnreadCount();
            }),
            if (_unreadNotifCount > 0) Positioned(right: 6, top: 6, child: Container(
              padding: const EdgeInsets.all(4), decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              child: Text(_unreadNotifCount > 9 ? '9+' : '$_unreadNotifCount', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            )),
          ]),
        ),
        const SizedBox(width: 8),
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
          child: IconButton(icon: const Icon(Icons.settings_outlined, color: Colors.black87), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
        ),
      ]),
    ]);
  }

  Widget _buildExpandedContent(CourseFromApi course) {
    return Column(children: [
      Container(width: double.infinity, padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(colors: [Color(0xFF2962FF), Color(0xFFFF6D00)])),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(course.name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            Text(course.progressString, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          ]),
          Text("You've completed ${course.completedLectures} of ${course.totalLectures} lectures", style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 15),
          ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: course.progress, backgroundColor: Colors.white24, valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0D47A1)), minHeight: 10)),
        ]),
      ),
      const SizedBox(height: 15),
      _actionCard("Continue where you left off", course.name, "Continue Studying", course),
      const SizedBox(height: 12),
      Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.shade100)),
        child: Row(children: [
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text("Question Bank", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            Text("Test your knowledge", style: TextStyle(color: Colors.grey, fontSize: 12)),
          ])),
          ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => StudyBeforeTestingScreen())),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2962FF), padding: const EdgeInsets.symmetric(horizontal: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              child: const Text("Start Practicing", style: TextStyle(color: Colors.white, fontSize: 12))),
        ]),
      ),
    ]);
  }

  Widget _actionCard(String title, String sub, String btn, CourseFromApi course) {
    return Container(padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey.shade100)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        Text(sub, style: const TextStyle(color: Colors.grey, fontSize: 12)), const SizedBox(height: 12),
        SizedBox(width: double.infinity, child: ElevatedButton.icon(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CourseDetailsScreen(courseTitle: sub, subjectId: course.id))),
          icon: const Icon(Icons.play_circle_fill, color: Colors.white),
          label: Text(btn, style: const TextStyle(color: Colors.white)),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2962FF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
        )),
      ]),
    );
  }

  Widget _buildCourseListItem(int index) {
    final course = myCourses[index];
    return Container(margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
      child: ListTile(
        leading: const Icon(Icons.grid_view_rounded, color: Colors.black87),
        title: Text(course.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Padding(padding: const EdgeInsets.only(top: 8.0), child: LinearProgressIndicator(value: course.progress, backgroundColor: Colors.blue.shade50, valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange), minHeight: 3)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CourseDetailsScreen(courseTitle: course.name, subjectId: course.id))),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(margin: const EdgeInsets.fromLTRB(20, 0, 20, 25), padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(40), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, spreadRadius: 1)]),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [_navItem(Icons.home_rounded, "Home", 0), _navItem(Icons.school_outlined, "Courses", 1), _navItem(Icons.calendar_month_outlined, "Planner", 2)]),
    );
  }

  Widget _navItem(IconData icon, String label, int index) {
    bool s = _selectedIndex == index;
    return GestureDetector(onTap: () => setState(() => _selectedIndex = index),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: s ? const Color(0xFF2962FF) : Colors.grey.shade500, size: 28),
        Text(label, style: TextStyle(color: s ? const Color(0xFF2962FF) : Colors.grey.shade500, fontSize: 12, fontWeight: s ? FontWeight.bold : FontWeight.normal)),
      ]),
    );
  }
}
