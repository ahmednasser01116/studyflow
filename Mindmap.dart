import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:finalproject/Navbar.dart';
import 'package:finalproject/Pdfreading.dart';
import 'package:finalproject/Questionbank.dart';
import 'package:finalproject/Videolecscreen.dart';
import 'package:finalproject/Podcast.dart';
import 'package:finalproject/Apiconstant.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class MindMapScreen extends StatefulWidget {
  final String courseName;
  final String lectureNumber;
  final int lectureId;

  const MindMapScreen({
    super.key,
    required this.courseName,
    required this.lectureNumber,
    required this.lectureId,
  });

  @override
  State<MindMapScreen> createState() => _MindMapScreenState();
}

class _MindMapScreenState extends State<MindMapScreen> with SingleTickerProviderStateMixin {
  bool isLoading = true;
  String errorMessage = '';
  String? mindMapUrl;
  String status = '';

  // للتكبير والتصغير والتحريك
  final TransformationController _transformController = TransformationController();

  @override
  void initState() {
    super.initState();
    _fetchMindMap();
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  Future<void> _fetchMindMap() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/Lectures/${widget.lectureId}/mindmap'),
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          status = data['status'] ?? '';
          mindMapUrl = data['mindMapUrl'];
          isLoading = false;
        });
      } else {
        setState(() { errorMessage = 'فشل تحميل الـ MindMap: ${response.statusCode}'; isLoading = false; });
      }
    } catch (e) {
      setState(() { errorMessage = 'حدث خطأ: $e'; isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F3),
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20), onPressed: () => Navigator.pop(context)),
        title: Column(children: [
          Text(widget.courseName, style: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
          Text(widget.lectureNumber, style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
        ]),
        centerTitle: true, foregroundColor: Colors.black,
        actions: [
          if (mindMapUrl != null) IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black54),
            onPressed: () { _transformController.value = Matrix4.identity(); },
            tooltip: "Reset Zoom",
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: _buildContent()),
          QuickNavBar(
            selectedIndex: 2,
            lectureId: widget.lectureId,
            showNotes: false,
            destinationVideo: VideoLectureScreen(courseName: widget.courseName, lectureNumber: widget.lectureNumber, lectureId: widget.lectureId),
            destinationPDF: PDFViewScreen(courseName: widget.courseName, lectureNumber: widget.lectureNumber, lectureId: widget.lectureId),
            destinationMindMap: MindMapScreen(courseName: widget.courseName, lectureNumber: widget.lectureNumber, lectureId: widget.lectureId),
            destinationPodcast: PodcastScreen(courseName: widget.courseName, lectureNumber: widget.lectureNumber, lectureId: widget.lectureId),
            destinationQuestions: QuestionBankScreen(courseName: widget.courseName, lectureNumber: widget.lectureNumber, lectureId: widget.lectureId),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (isLoading) {
      return const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        CircularProgressIndicator(color: Color(0xFF2962FF)),
        SizedBox(height: 16),
        Text("Loading MindMap...", style: TextStyle(color: Colors.grey)),
      ]));
    }

    if (errorMessage.isNotEmpty) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.error_outline, size: 60, color: Colors.red), const SizedBox(height: 16),
        Text(errorMessage, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center), const SizedBox(height: 16),
        ElevatedButton(onPressed: () { setState(() { isLoading = true; errorMessage = ''; }); _fetchMindMap(); }, child: const Text("إعادة المحاولة")),
      ]));
    }

    if (status != 'ready' || mindMapUrl == null || mindMapUrl!.isEmpty) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.hourglass_top_rounded, size: 70, color: Colors.orange),
        const SizedBox(height: 16),
        const Text("MindMap is being prepared...", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text("Status: $status", style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: () { setState(() => isLoading = true); _fetchMindMap(); },
          icon: const Icon(Icons.refresh, color: Colors.white),
          label: const Text("Refresh", style: TextStyle(color: Colors.white)),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2962FF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
        ),
      ]));
    }

    // عرض الصورة مع إمكانية التكبير والتحريك
    return Column(children: [
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(children: [
          const Icon(Icons.pinch, size: 18, color: Colors.grey),
          const SizedBox(width: 6),
          Text("Pinch to zoom • Drag to move", style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
        ]),
      ),
      Expanded(
        child: InteractiveViewer(
          transformationController: _transformController,
          minScale: 0.5,
          maxScale: 5.0,
          child: Container(
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                mindMapUrl!,
                fit: BoxFit.contain,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  double? progress = loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                      : null;
                  return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    CircularProgressIndicator(value: progress, color: const Color(0xFF2962FF)),
                    const SizedBox(height: 12),
                    Text("${((progress ?? 0) * 100).toInt()}%", style: const TextStyle(color: Colors.grey)),
                  ]));
                },
                errorBuilder: (context, error, stackTrace) => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.broken_image, size: 60, color: Colors.red), const SizedBox(height: 12),
                  const Text("Failed to load image", style: TextStyle(color: Colors.red)),
                  const SizedBox(height: 12),
                  ElevatedButton(onPressed: () => setState(() {}), child: const Text("Retry")),
                ])),
              ),
            ),
          ),
        ),
      ),
    ]);
  }
}
