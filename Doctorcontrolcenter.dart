import 'package:finalproject/Settingscreen.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:finalproject/Apiconstant.dart';
import 'package:finalproject/Pdfreading.dart';
import 'package:finalproject/NotificationScreen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => const MaterialApp(debugShowCheckedModeBanner: false, home: DoctorControlCenterScreen());
}

class LectureData {
  int id; String name; List<String> files;
  LectureData({required this.id, required this.name, required this.files});
}

class DoctorControlCenterScreen extends StatefulWidget {
  const DoctorControlCenterScreen({super.key});
  @override
  State<DoctorControlCenterScreen> createState() => _DoctorControlCenterScreenState();
}

class _DoctorControlCenterScreenState extends State<DoctorControlCenterScreen> {
  bool isLectureAdded = false;
  final TextEditingController _nameController = TextEditingController();
  PlatformFile? _file1, _file2;
  String _file1Name = "Upload File", _file2Name = "Upload File";
  List<LectureData> lecturesHistory = [];
  bool isLoading = true;
  String subjectTitleFromApi = "Parallel Processing";
  int currentSubjectId = 1;
  static const Color primaryBlue = Color(0xFFB3D1FF);
  static const Color btnBlue = Color(0xFF0A68FF);
  int _unreadNotifCount = 0;

  @override
  void initState() { super.initState(); _fetchDashboardData(); _fetchUnreadCount(); }

  Future<void> _fetchUnreadCount() async {
    final count = await NotificationHelper.getUnreadCount();
    if (mounted) setState(() => _unreadNotifCount = count);
  }

  Future<void> _handleDirectFileUpload(int lectureId) async {
    PlatformFile? pickedFile = await _pickFileDetailed();
    if (pickedFile != null) {
      showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator(color: btnBlue)));
      bool success = await _uploadFilesToServer(lectureId, [pickedFile]);
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(success ? "✅ File uploaded successfully!" : "❌ Failed to upload file."),
        backgroundColor: success ? Colors.green : Colors.red,
      ));
      if (success) await _fetchDashboardData();
    }
  }

  Future<void> _fetchDashboardData() async {
    final url = Uri.parse('${ApiConstants.baseUrl}/Subjects/$currentSubjectId/dashboard');
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await http.get(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List<LectureData> apiLectures = [];
        if (data['lectures'] != null) {
          for (var item in data['lectures']) {
            List<String> filesList = [];
            if (item['files'] != null && (item['files'] as List).isNotEmpty) {
              for (var f in item['files']) { filesList.add(f['fileName'] ?? f['url']?.split('/').last ?? "Unnamed File"); }
            } else { filesList = ["No files uploaded"]; }
            apiLectures.add(LectureData(id: item['id'] ?? 0, name: item['title'] ?? "Untitled Lecture", files: filesList));
          }
        }
        setState(() { subjectTitleFromApi = data['subjectName'] ?? "Course"; lecturesHistory = apiLectures; isLectureAdded = lecturesHistory.isNotEmpty; isLoading = false; });
      } else { setState(() => isLoading = false); }
    } catch (e) { setState(() => isLoading = false); }
  }

  Future<void> _deleteLecture(int lecId) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/Lectures/$lecId');
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator(color: btnBlue)));
      final response = await http.delete(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'});
      if (mounted) Navigator.pop(context);
      if (response.statusCode == 200 || response.statusCode == 204) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ Lecture deleted!"), backgroundColor: Colors.green));
        _fetchDashboardData();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("❌ Failed: ${response.statusCode}"), backgroundColor: Colors.red));
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("⚠️ Error: $e"), backgroundColor: Colors.orange));
    }
  }

  Future<bool> _uploadFilesToServer(int lectureId, List<PlatformFile> files) async {
    if (lectureId == 0) return false;
    final url = Uri.parse('${ApiConstants.baseUrl}/Lectures/upload/$lectureId');
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    var request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';
    for (var file in files) {
      if (file.bytes != null) { request.files.add(http.MultipartFile.fromBytes('files', file.bytes!, filename: file.name)); }
      else if (file.path != null) { request.files.add(await http.MultipartFile.fromPath('files', file.path!, filename: file.name)); }
    }
    try {
      var sr = await request.send().timeout(const Duration(seconds: 40));
      var response = await http.Response.fromStream(sr);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) { return false; }
  }

  Future<void> _addLectureAndUpload() async {
    final url = Uri.parse('${ApiConstants.baseUrl}/Lectures');
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    try {
      final response = await http.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}, body: json.encode({"title": _nameController.text, "subjectId": currentSubjectId}));
      if (response.statusCode == 200 || response.statusCode == 201) {
        final ld = json.decode(response.body);
        int newId = ld['id'] ?? 0;
        if (newId != 0) {
          List<PlatformFile> ftu = [];
          if (_file1 != null) ftu.add(_file1!);
          if (_file2 != null) ftu.add(_file2!);
          if (ftu.isNotEmpty) await _uploadFilesToServer(newId, ftu);
        }
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ Lecture added!"), backgroundColor: Colors.green));
        await _fetchDashboardData();
      } else {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("❌ Failed: ${response.statusCode}"), backgroundColor: Colors.red));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("⚠️ Error: $e"), backgroundColor: Colors.orange));
    }
  }

  Future<PlatformFile?> _pickFileDetailed() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf', 'doc', 'docx', 'ppt', 'pptx'], withData: true);
      return result?.files.single;
    } catch (e) { return null; }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F0),
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
            child: Stack(children: [
              IconButton(icon: const Icon(Icons.notifications_outlined, color: Colors.black), onPressed: () async {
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
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
            child: IconButton(icon: const Icon(Icons.settings_outlined, color: Colors.black), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsScreen()))),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchDashboardData, color: btnBlue,
        child: isLoading ? const Center(child: CircularProgressIndicator()) : ListView(
          physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.symmetric(horizontal: 20.0),
          children: [
            const Text("Welcome back, Doctor", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const Text("Your course control center", style: TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 24),
            Center(child: GestureDetector(
              onTap: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => AllLecturesPage(lectures: lecturesHistory, courseName: subjectTitleFromApi, onDelete: (id) async => await _deleteLecture(id), onDirectUpload: (id) async => await _handleDirectFileUpload(id))));
                _fetchDashboardData();
              }, child: _buildAdaptiveCourseCard(),
            )),
            const SizedBox(height: 16), _buildAddLectureButton(context), const SizedBox(height: 32),
            if (isLectureAdded && lecturesHistory.isNotEmpty) _buildLastLecture() else _buildNoFiles(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAdaptiveCourseCard() => Container(
    constraints: const BoxConstraints(maxWidth: 400, minHeight: 110),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(color: primaryBlue, borderRadius: BorderRadius.circular(16)),
    child: Row(children: [
      Container(width: 56, height: 56, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.all(8),
          child: Image.asset('logo/Frame 1000004345.png', errorBuilder: (c, e, s) => const Icon(Icons.book, color: Colors.blue))),
      const SizedBox(width: 16),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(subjectTitleFromApi, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1D2125))),
        const SizedBox(height: 4),
        Text("${lecturesHistory.length} Lectures", style: const TextStyle(color: Color(0xFF64748B), fontSize: 14)),
      ])),
    ]),
  );

  Widget _buildLastLecture() {
    final l = lecturesHistory.last;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text("Last lecture added", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const Divider(height: 24),
          ...l.files.map((f) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
            const Icon(Icons.insert_drive_file, color: Color(0xFF2D3142), size: 20), const SizedBox(width: 8),
            Expanded(child: Text(f, style: const TextStyle(color: Colors.grey, fontSize: 14))),
            GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PDFViewScreen(courseName: subjectTitleFromApi, lectureNumber: l.name, lectureId: l.id))), child: const Icon(Icons.visibility, color: btnBlue, size: 20)),
            const SizedBox(width: 12), const Icon(Icons.delete, color: Colors.red, size: 20),
          ]))),
        ]),
      ),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _actionBtn("Delete This Lecture", Colors.white, Colors.black, true, () => _showDeleteConfirm(l.id))),
        const SizedBox(width: 12),
        Expanded(child: _actionBtn("Upload File", btnBlue, Colors.white, false, () => _handleDirectFileUpload(l.id))),
      ]),
    ]);
  }

  void _showDeleteConfirm(int id) => showDialog(context: context, builder: (_) => AlertDialog(
    title: const Text("Delete Lecture"), content: const Text("Are you sure?"),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
      TextButton(onPressed: () async { Navigator.pop(context); await _deleteLecture(id); }, child: const Text("Delete", style: TextStyle(color: Colors.red))),
    ],
  ));

  Widget _actionBtn(String t, Color bg, Color fg, bool border, VoidCallback onTap) => GestureDetector(onTap: onTap, child: Container(height: 48,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10), border: border ? Border.all(color: Colors.grey.shade300) : null),
      child: Center(child: Text(t, style: TextStyle(color: fg, fontWeight: FontWeight.bold)))));

  void _showAddSheet(BuildContext context) {
    _nameController.clear(); _file1Name = "Upload File"; _file2Name = "Upload File"; _file1 = null; _file2 = null;
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setS) {
        bool isReady = _nameController.text.isNotEmpty && (_file1 != null || _file2 != null);
        return Container(
          padding: EdgeInsets.only(top: 20, left: 24, right: 24, bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text("Add New Lecture", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close, color: Colors.red)),
            ]),
            const SizedBox(height: 20), const Text("Lecture Name", style: TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 8),
            TextField(controller: _nameController, onChanged: (_) => setS(() {}), decoration: InputDecoration(hintText: "Lecture Name", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
            const SizedBox(height: 20), const Text("Upload File", style: TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 12),
            _uploadBox(_file1Name, () async { _file1 = await _pickFileDetailed(); if (_file1 != null) setS(() => _file1Name = _file1!.name); }),
            const SizedBox(height: 12),
            _uploadBox(_file2Name, () async { _file2 = await _pickFileDetailed(); if (_file2 != null) setS(() => _file2Name = _file2!.name); }),
            const SizedBox(height: 24),
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: isReady ? () async {
                Navigator.pop(ctx);
                showDialog(context: this.context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator(color: btnBlue)));
                await _addLectureAndUpload();
                if (mounted) Navigator.of(this.context, rootNavigator: true).pop();
              } : null,
              style: ElevatedButton.styleFrom(backgroundColor: isReady ? btnBlue : const Color(0x800A68FF), padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
              child: const Text("Add Lecture", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            )),
          ]),
        );
      }),
    );
  }

  Widget _uploadBox(String text, VoidCallback onTap) => GestureDetector(onTap: onTap, child: Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(12)),
    child: Row(children: [Text(text, style: const TextStyle(color: Colors.grey)), const Spacer(), const Icon(Icons.cloud_upload, color: Color(0xFF2D3142))]),
  ));

  Widget _buildAddLectureButton(BuildContext context) => SizedBox(width: double.infinity, child: ElevatedButton(
    onPressed: () => _showAddSheet(context),
    style: ElevatedButton.styleFrom(backgroundColor: btnBlue, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
    child: const Text("Add New Lecture", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
  ));

  Widget _buildNoFiles() => Center(child: Padding(padding: const EdgeInsets.only(top: 40), child: Column(children: [
    Image.asset('logo/f971744e92453338ceda426a9fed54460256f230 (1).png', height: 160, errorBuilder: (c, e, s) => const Icon(Icons.folder_open, size: 80, color: Colors.blue)),
    const SizedBox(height: 16), const Text("No files uploaded yet", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
    const Text("Start by adding your first chapter materials.", style: TextStyle(color: Colors.grey, fontSize: 14)),
  ])));
}

// ==================== صفحة كل المحاضرات ====================
class AllLecturesPage extends StatefulWidget {
  final List<LectureData> lectures;
  final String courseName;
  final Future<void> Function(int) onDelete;
  final Future<void> Function(int) onDirectUpload;
  const AllLecturesPage({super.key, required this.lectures, required this.courseName, required this.onDelete, required this.onDirectUpload});
  @override
  State<AllLecturesPage> createState() => _AllLecturesPageState();
}

class _AllLecturesPageState extends State<AllLecturesPage> {
  static const Color btnBlue = Color(0xFF0A68FF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F0),
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, centerTitle: true,
        title: const Text("Lectures", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.black), onPressed: () => Navigator.pop(context)),
      ),
      body: widget.lectures.isEmpty ? const Center(child: Text("No lectures available.")) : ListView.builder(
        padding: const EdgeInsets.all(20), itemCount: widget.lectures.length,
        itemBuilder: (context, index) {
          final lec = widget.lectures[index];
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text("Lecture ${index + 1} - ${lec.name}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const Divider(height: 24),
                ...lec.files.map((file) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(children: [
                  const Icon(Icons.insert_drive_file, color: Color(0xFF2D3142)), const SizedBox(width: 10),
                  Expanded(child: Text(file, style: const TextStyle(color: Colors.grey, fontSize: 14), overflow: TextOverflow.ellipsis)),
                  GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PDFViewScreen(courseName: widget.courseName, lectureNumber: lec.name, lectureId: lec.id))), child: const Icon(Icons.visibility, color: btnBlue)),
                  const SizedBox(width: 14),
                  GestureDetector(onTap: () { setState(() => lec.files.remove(file)); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("File removed"))); }, child: const Icon(Icons.delete, color: Colors.red)),
                ]))),
              ]),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _actionBtn("Delete", Colors.white, Colors.black, true, () => _showDel(lec.id))),
              const SizedBox(width: 12),
              Expanded(child: _actionBtn("Upload File", btnBlue, Colors.white, false, () async => await widget.onDirectUpload(lec.id))),
            ]),
            const SizedBox(height: 28),
          ]);
        },
      ),
    );
  }

  void _showDel(int id) => showDialog(context: context, builder: (_) => AlertDialog(
    title: const Text("Delete Lecture"), content: const Text("Are you sure?"),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
      TextButton(onPressed: () async { Navigator.pop(context); await widget.onDelete(id); setState(() => widget.lectures.removeWhere((e) => e.id == id)); }, child: const Text("Delete", style: TextStyle(color: Colors.red))),
    ],
  ));

  Widget _actionBtn(String t, Color bg, Color fg, bool border, VoidCallback onTap) => GestureDetector(onTap: onTap, child: Container(height: 46,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10), border: border ? Border.all(color: Colors.grey.shade300) : null),
      child: Center(child: Text(t, style: TextStyle(color: fg, fontWeight: FontWeight.bold)))));
}
