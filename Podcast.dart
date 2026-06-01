import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:finalproject/Navbar.dart';
import 'package:finalproject/Pdfreading.dart';
import 'package:finalproject/Questionbank.dart';
import 'package:finalproject/Mindmap.dart';
import 'package:finalproject/Videolecscreen.dart';
import 'package:finalproject/Apiconstant.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:just_audio/just_audio.dart';

class PodcastScreen extends StatefulWidget {
  final String courseName;
  final String lectureNumber;
  final int lectureId;

  const PodcastScreen({super.key, required this.courseName, required this.lectureNumber, required this.lectureId});

  @override
  State<PodcastScreen> createState() => _PodcastScreenState();
}

class _PodcastScreenState extends State<PodcastScreen> {
  bool isLoading = true;
  String errorMessage = '';
  String status = '';
  String? audioUrl;
  final AudioPlayer _player = AudioPlayer();
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isPlaying = false;

  String formatLecture(String input) => "Lecture ${input.replaceAll('Lecture', '').trim()}";

  @override
  void initState() { super.initState(); _fetchAudio(); }

  @override
  void dispose() { _player.dispose(); super.dispose(); }

  Future<void> _fetchAudio() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/Lectures/${widget.lectureId}/audio'),
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        status = data['status'] ?? '';
        audioUrl = data['audioUrl'];

        if (status == 'ready' && audioUrl != null && audioUrl!.isNotEmpty) {
          await _player.setUrl(audioUrl!);
          _duration = _player.duration ?? Duration.zero;

          _player.positionStream.listen((pos) { if (mounted) setState(() => _position = pos); });
          _player.durationStream.listen((dur) { if (mounted && dur != null) setState(() => _duration = dur); });
          _player.playerStateStream.listen((state) {
            if (mounted) setState(() => _isPlaying = state.playing);
            if (state.processingState == ProcessingState.completed) { _player.seek(Duration.zero); _player.pause(); }
          });
        }
        if (mounted) setState(() => isLoading = false);
      } else {
        if (mounted) setState(() { errorMessage = 'فشل تحميل الصوت: ${response.statusCode}'; isLoading = false; });
      }
    } catch (e) {
      if (mounted) setState(() { errorMessage = 'خطأ: $e'; isLoading = false; });
    }
  }

  String _formatDuration(Duration d) {
    String mm = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    String ss = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "${d.inHours > 0 ? '${d.inHours}:' : ''}$mm:$ss";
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
          Text(formatLecture(widget.lectureNumber), style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
        ]),
        centerTitle: true, foregroundColor: Colors.black,
      ),
      body: Column(children: [
        Expanded(child: _buildContent()),
        QuickNavBar(
          selectedIndex: 3, lectureId: widget.lectureId, showNotes: false,
          destinationVideo: VideoLectureScreen(courseName: widget.courseName, lectureNumber: widget.lectureNumber, lectureId: widget.lectureId),
          destinationPDF: PDFViewScreen(courseName: widget.courseName, lectureNumber: widget.lectureNumber, lectureId: widget.lectureId),
          destinationMindMap: MindMapScreen(courseName: widget.courseName, lectureNumber: widget.lectureNumber, lectureId: widget.lectureId),
          destinationPodcast: PodcastScreen(courseName: widget.courseName, lectureNumber: widget.lectureNumber, lectureId: widget.lectureId),
          destinationQuestions: QuestionBankScreen(courseName: widget.courseName, lectureNumber: widget.lectureNumber, lectureId: widget.lectureId),
        ),
      ]),
    );
  }

  Widget _buildContent() {
    if (isLoading) {
      return const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        CircularProgressIndicator(color: Color(0xFF0097A7)), SizedBox(height: 16),
        Text("Loading Audio...", style: TextStyle(color: Colors.grey)),
      ]));
    }
    if (errorMessage.isNotEmpty) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.error_outline, size: 60, color: Colors.red), const SizedBox(height: 16),
        Text(errorMessage, style: const TextStyle(color: Colors.red)), const SizedBox(height: 16),
        ElevatedButton(onPressed: () { setState(() { isLoading = true; errorMessage = ''; }); _fetchAudio(); }, child: const Text("إعادة المحاولة")),
      ]));
    }
    if (status != 'ready' || audioUrl == null) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.headphones_outlined, size: 70, color: Colors.orange), const SizedBox(height: 16),
        const Text("Audio is being prepared...", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8), Text("Status: $status", style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 20),
        ElevatedButton.icon(onPressed: () { setState(() => isLoading = true); _fetchAudio(); },
            icon: const Icon(Icons.refresh, color: Colors.white), label: const Text("Refresh", style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0097A7), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)))),
      ]));
    }

    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      // أيقونة
      Container(
        width: 160, height: 160,
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF0097A7), Color(0xFF00BCD4)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [BoxShadow(color: const Color(0xFF0097A7).withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
        ),
        child: const Icon(Icons.headphones_rounded, size: 80, color: Colors.white),
      ),
      const SizedBox(height: 30),
      Text("${formatLecture(widget.lectureNumber)} Audio", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      Text(widget.courseName, style: const TextStyle(fontSize: 14, color: Colors.grey)),
      const SizedBox(height: 30),

      // شريط التقدم
      Padding(padding: const EdgeInsets.symmetric(horizontal: 30),
        child: SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: const Color(0xFF0097A7), inactiveTrackColor: Colors.grey.shade300,
            thumbColor: const Color(0xFF0097A7), thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            trackHeight: 4,
          ),
          child: Slider(
            min: 0, max: _duration.inSeconds.toDouble().clamp(1, double.infinity),
            value: _position.inSeconds.toDouble().clamp(0, _duration.inSeconds.toDouble().clamp(1, double.infinity)),
            onChanged: (v) => _player.seek(Duration(seconds: v.toInt())),
          ),
        ),
      ),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 35),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(_formatDuration(_position), style: const TextStyle(color: Colors.grey, fontSize: 12)),
          Text(_formatDuration(_duration), style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ]),
      ),
      const SizedBox(height: 20),

      // أزرار التحكم
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        IconButton(onPressed: () => _player.seek(_position - const Duration(seconds: 10)), icon: const Icon(Icons.replay_10, size: 35, color: Colors.black54)),
        const SizedBox(width: 20),
        Container(
          decoration: BoxDecoration(color: const Color(0xFF0097A7), shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: const Color(0xFF0097A7).withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))]),
          child: IconButton(
            onPressed: () { _isPlaying ? _player.pause() : _player.play(); },
            icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 40),
            padding: const EdgeInsets.all(12),
          ),
        ),
        const SizedBox(width: 20),
        IconButton(onPressed: () => _player.seek(_position + const Duration(seconds: 10)), icon: const Icon(Icons.forward_10, size: 35, color: Colors.black54)),
      ]),
    ]);
  }
}
