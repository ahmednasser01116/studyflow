import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:open_file_plus/open_file_plus.dart';
import 'package:finalproject/Navbar.dart';
import 'package:finalproject/Questionbank.dart';
import 'package:finalproject/Mindmap.dart';
import 'package:finalproject/Videolecscreen.dart';
import 'package:finalproject/Podcast.dart';
import 'package:finalproject/Apiconstant.dart';

class PDFViewScreen extends StatefulWidget {
  final String courseName;
  final String lectureNumber;
  final int lectureId;

  const PDFViewScreen({
    super.key,
    required this.courseName,
    required this.lectureNumber,
    required this.lectureId,
  });

  @override
  State<PDFViewScreen> createState() => _PDFViewScreenState();
}

class _PDFViewScreenState extends State<PDFViewScreen> {
  bool isLoading = true;
  bool isDownloaded = false;
  String? localPath;
  String? pdfFileName;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    _downloadPdf();
  }

  Future<void> _downloadPdf() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final url = '${ApiConstants.baseUrl}/Lectures/${widget.lectureId}/pdf';
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final String fullUrlFromServer = data['fullUrl'];
        pdfFileName = data['fileName'] ?? 'lecture.pdf';

        final dir = await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/lecture_${widget.lectureId}.pdf');

        if (await file.exists()) {
          setState(() { localPath = file.path; isDownloaded = true; isLoading = false; });
          return;
        }

        final pdfResponse = await http.get(Uri.parse(fullUrlFromServer));
        if (pdfResponse.statusCode == 200) {
          await file.writeAsBytes(pdfResponse.bodyBytes);
          setState(() { localPath = file.path; isDownloaded = true; isLoading = false; });
        } else {
          setState(() { errorMessage = 'فشل تحميل الملف: ${pdfResponse.statusCode}'; isLoading = false; });
        }
      } else {
        setState(() { errorMessage = 'فشل الاتصال: ${response.statusCode}'; isLoading = false; });
      }
    } catch (e) {
      setState(() { errorMessage = 'حدث خطأ: $e'; isLoading = false; });
    }
  }

  Future<void> _openPdf() async {
    if (localPath != null) {
      await OpenFile.open(localPath!);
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
      ),
      body: Column(
        children: [
          Expanded(
            child: isLoading
                ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              CircularProgressIndicator(color: Colors.orange),
              SizedBox(height: 16),
              Text('جاري تحميل الملف...', style: TextStyle(color: Colors.grey)),
            ]))
                : errorMessage.isNotEmpty
                ? Center(child: Padding(padding: const EdgeInsets.all(16), child: Text(errorMessage, style: const TextStyle(color: Colors.red, fontSize: 16))))
                : isDownloaded
                ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.picture_as_pdf, size: 80, color: Colors.orange),
              const SizedBox(height: 20),
              Text(pdfFileName ?? 'PDF File', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('✅ تم التحميل بنجاح', style: TextStyle(color: Colors.green, fontSize: 14)),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _openPdf,
                icon: const Icon(Icons.open_in_new, color: Colors.white),
                label: const Text('فتح الملف', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0A68FF),
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ]))
                : const Center(child: Text('لا يوجد ملف PDF متاح')),
          ),
          QuickNavBar(
            selectedIndex: 1, lectureId: widget.lectureId, showNotes: false,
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
}
