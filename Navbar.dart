import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:finalproject/Apiconstant.dart';

class QuickNavBar extends StatefulWidget {
  final int selectedIndex;
  final int lectureId;
  final Widget destinationVideo;
  final Widget destinationPDF;
  final Widget destinationMindMap;
  final Widget destinationPodcast;
  final Widget destinationQuestions;
  final bool showNotes;
  final VoidCallback? onMarkCompleted;

  const QuickNavBar({
    super.key,
    required this.selectedIndex,
    required this.lectureId,
    required this.destinationVideo,
    required this.destinationPDF,
    required this.destinationMindMap,
    required this.destinationPodcast,
    required this.destinationQuestions,
    this.showNotes = true,
    this.onMarkCompleted,
  });

  @override
  State<QuickNavBar> createState() => _QuickNavBarState();
}

class _QuickNavBarState extends State<QuickNavBar> {
  bool isCompleted = false;
  bool isLoading = false;
  bool isFetching = true;

  @override
  void initState() {
    super.initState();
    _fetchProgress();
  }

  String get _contentType {
    switch (widget.selectedIndex) {
      case 0: return "video";
      case 1: return "pdf";
      case 2: return "mindmap";
      case 3: return "audio";
      case 4: return "questionbank";
      default: return "unknown";
    }
  }

  String get _progressKey {
    switch (widget.selectedIndex) {
      case 0: return "videoCompleted";
      case 1: return "pdfCompleted";
      case 2: return "mindMapCompleted";
      case 3: return "audioCompleted";
      case 4: return "questionBankCompleted";
      default: return "";
    }
  }

  // جلب حالة الـ progress من الـ API
  Future<void> _fetchProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/Lectures/${widget.lectureId}/progress'),
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (mounted) setState(() { isCompleted = data[_progressKey] == true; isFetching = false; });
      } else {
        if (mounted) setState(() => isFetching = false);
      }
    } catch (_) {
      if (mounted) setState(() => isFetching = false);
    }
  }

  // Toggle الحالة
  Future<void> _toggleComplete() async {
    if (isLoading) return;
    setState(() => isLoading = true);

    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('token');

    if (token == null || token.isEmpty) {
      setState(() => isLoading = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("يرجى تسجيل الدخول أولاً")));
      return;
    }

    final url = Uri.parse('${ApiConstants.baseUrl}/Lectures/${widget.lectureId}/progress/$_contentType');

    try {
      final response = await http.post(url, headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'}, body: json.encode({}));

      if (response.statusCode == 200) {
        setState(() { isCompleted = !isCompleted; isLoading = false; });
        widget.onMarkCompleted?.call();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(isCompleted ? "تم إكمال $_contentType بنجاح! ✅" : "تم إلغاء إكمال $_contentType"),
            backgroundColor: isCompleted ? Colors.green : Colors.orange,
          ));
        }
      } else {
        setState(() => isLoading = false);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("فشل: ${response.statusCode}"), backgroundColor: Colors.red));
      }
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("خطأ: $e"), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFDF8F3),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (widget.showNotes) ...[
          const Text("Add Note", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 8),
          TextField(maxLines: 3, decoration: InputDecoration(
            hintText: "Take notes while you learn...", hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
            filled: true, fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
          )),
          const SizedBox(height: 15),
        ],

        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          _navIcon(context, 0, 'logo/vscode-icons_file-type-video.png', const Color(0xFFFFEBEE), widget.destinationVideo),
          _navIcon(context, 1, 'logo/material-icon-theme_pdf.png', const Color(0xFFFFF3E0), widget.destinationPDF),
          _navIcon(context, 2, 'logo/flat-color-icons_mind-map.png', const Color(0xFFE8EAF6), widget.destinationMindMap),
          _navIcon(context, 3, 'logo/emojione_headphone.png', const Color(0xFFE0F2F1), widget.destinationPodcast),
          _navIcon(context, 4, 'logo/bank (2) 1.png', const Color(0xFFECEFF1), widget.destinationQuestions),
        ]),

        const SizedBox(height: 15),

        GestureDetector(
          onTap: (isLoading || isFetching) ? null : _toggleComplete,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: double.infinity, height: 50,
            decoration: BoxDecoration(
              color: isCompleted ? const Color(0xFF1DB97F) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isCompleted ? Colors.transparent : Colors.grey.shade300),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5, offset: const Offset(0, 2))],
            ),
            child: (isLoading || isFetching)
                ? const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)))
                : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(isCompleted ? Icons.check_circle : Icons.check_circle_outline, color: isCompleted ? Colors.white : const Color(0xFF1DB97F)),
              const SizedBox(width: 8),
              Text(isCompleted ? "Completed" : "Mark As Completed",
                  style: TextStyle(color: isCompleted ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _navIcon(BuildContext context, int index, String assetPath, Color bg, Widget page) {
    bool isSelected = widget.selectedIndex == index;
    return GestureDetector(
      onTap: () { if (!isSelected) Navigator.push(context, MaterialPageRoute(builder: (context) => page)); },
      child: Container(padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? const Color(0xFF2962FF) : Colors.transparent, width: 2)),
        child: Image.asset(assetPath, width: 24, height: 24, fit: BoxFit.contain),
      ),
    );
  }
}
