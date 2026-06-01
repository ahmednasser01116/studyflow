import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(
  home: DoctorCoursesCenter(),
  debugShowCheckedModeBanner: false,
));

// موديل البيانات
class Lecture {
  final String title;
  final List<Map<String, dynamic>> files;
  Lecture({required this.title, required this.files});
}

class DoctorCoursesCenter extends StatefulWidget {
  const DoctorCoursesCenter({super.key});

  @override
  State<DoctorCoursesCenter> createState() => _DoctorCoursesCenterState();
}

class _DoctorCoursesCenterState extends State<DoctorCoursesCenter> {
  List<Lecture> globalLectures = [
    Lecture(title: "Lecture 1 - Introduction", files: [{"name": "Intro.pdf", "visible": true}]),
    Lecture(title: "Lecture 2 - OpenMP", files: [{"name": "OpenMP_Notes.pdf", "visible": true}]),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F0),
      appBar: AppBar(
        title: const Text("Control Center", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("My Courses", style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 12),

            // الكارت بالكامل هو الزرار الوحيد
            Material(
              color: const Color(0xFFB3D1FF), // لون الكارت
              borderRadius: BorderRadius.circular(15),
              child: InkWell(
                borderRadius: BorderRadius.circular(15),
                onTap: () {
                  // الانتقال للصفحة الثانية
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AllLecturesPage(lecturesList: globalLectures),
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
                  child: const Row(
                    children: [
                      Icon(Icons.folder_copy, size: 30, color: Colors.blueAccent),
                      SizedBox(width: 15),
                      // النص هنا "نص عادي" تماماً ملوش أي علاقة بالضغط
                      Text(
                        "Parallel Processing",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      Spacer(),
                      Icon(Icons.arrow_forward_ios, size: 18),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),
            const Text("Last Added Lecture", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),

            if (globalLectures.isNotEmpty)
              _lectureBlock(context, globalLectures.last)
            else
              const Center(child: Text("No lectures found")),
          ],
        ),
      ),
    );
  }

  Widget _lectureBlock(BuildContext context, Lecture lecture) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(lecture.title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const Divider(height: 20),
          ...lecture.files.map((file) => Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              children: [
                const Icon(Icons.description, color: Color(0xFF1B263B)),
                const SizedBox(width: 10),
                Expanded(child: Text(file['name'], style: const TextStyle(color: Colors.grey))),
                const Icon(Icons.visibility, color: Colors.blue, size: 20),
              ],
            ),
          )).toList(),
        ],
      ),
    );
  }
}

// ------------------- الصفحة الثانية -------------------
class AllLecturesPage extends StatelessWidget {
  final List<Lecture> lecturesList;
  const AllLecturesPage({super.key, required this.lecturesList});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F0),
      appBar: AppBar(title: const Text("All Lectures")),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: lecturesList.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const Icon(Icons.article, color: Colors.blue),
              title: Text(lecturesList[index].title),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
            ),
          );
        },
      ),
    );
  }
}