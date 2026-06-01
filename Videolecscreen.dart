import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:finalproject/Navbar.dart';
import 'package:finalproject/Pdfreading.dart';
import 'package:finalproject/Questionbank.dart';
import 'package:finalproject/Mindmap.dart';
import 'package:finalproject/Podcast.dart';
import 'package:finalproject/Apiconstant.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

class VideoLectureScreen extends StatefulWidget {
  final String courseName;
  final String lectureNumber;
  final int lectureId;

  const VideoLectureScreen({super.key, required this.courseName, required this.lectureNumber, required this.lectureId});

  @override
  State<VideoLectureScreen> createState() => _VideoLectureScreenState();
}

class _VideoLectureScreenState extends State<VideoLectureScreen> {
  bool isLoading = true;
  String errorMessage = '';
  String status = '';
  String? videoUrl;
  VideoPlayerController? _controller;
  bool _showControls = true;
  Timer? _hideTimer;

  @override
  void initState() { super.initState(); _fetchVideo(); }

  @override
  void dispose() { _hideTimer?.cancel(); _controller?.dispose(); super.dispose(); }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 5), () {
      if (mounted && _controller != null && _controller!.value.isPlaying) {
        setState(() => _showControls = false);
      }
    });
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _startHideTimer();
  }

  Future<void> _fetchVideo() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/Lectures/${widget.lectureId}/video'),
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        status = data['status'] ?? '';
        videoUrl = data['videoUrl'];

        if (status == 'ready' && videoUrl != null && videoUrl!.isNotEmpty) {
          _controller = VideoPlayerController.networkUrl(Uri.parse(videoUrl!));
          await _controller!.initialize();
          _controller!.addListener(() { if (mounted) setState(() {}); });
        }
        if (mounted) setState(() => isLoading = false);
      } else {
        if (mounted) setState(() { errorMessage = 'فشل تحميل الفيديو: ${response.statusCode}'; isLoading = false; });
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

  void _openFullScreen() {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => _FullScreenVideo(controller: _controller!),
    ));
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
      body: Column(children: [
        Expanded(child: _buildContent()),
        QuickNavBar(
          selectedIndex: 0, lectureId: widget.lectureId, showNotes: false,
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
        CircularProgressIndicator(color: Color(0xFF2962FF)), SizedBox(height: 16),
        Text("Loading Video...", style: TextStyle(color: Colors.grey)),
      ]));
    }
    if (errorMessage.isNotEmpty) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.error_outline, size: 60, color: Colors.red), const SizedBox(height: 16),
        Text(errorMessage, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center), const SizedBox(height: 16),
        ElevatedButton(onPressed: () { setState(() { isLoading = true; errorMessage = ''; }); _fetchVideo(); }, child: const Text("إعادة المحاولة")),
      ]));
    }
    if (status != 'ready' || _controller == null) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.video_library_outlined, size: 70, color: Colors.orange), const SizedBox(height: 16),
        const Text("Video is being prepared...", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8), Text("Status: $status", style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 20),
        ElevatedButton.icon(onPressed: () { setState(() => isLoading = true); _fetchVideo(); },
            icon: const Icon(Icons.refresh, color: Colors.white), label: const Text("Refresh", style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2962FF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)))),
      ]));
    }

    return SingleChildScrollView(child: Column(children: [
      _buildVideoPlayer(isFullScreen: false),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(widget.courseName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(widget.lectureNumber, style: const TextStyle(color: Colors.grey, fontSize: 14)),
      ])),
    ]));
  }

  Widget _buildVideoPlayer({required bool isFullScreen}) {
    return GestureDetector(
      onTap: _toggleControls,
      child: Container(
        margin: isFullScreen ? EdgeInsets.zero : const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: isFullScreen ? BorderRadius.zero : BorderRadius.circular(16),
          color: Colors.black,
          boxShadow: isFullScreen ? [] : [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))],
        ),
        child: ClipRRect(
          borderRadius: isFullScreen ? BorderRadius.zero : BorderRadius.circular(16),
          child: Stack(alignment: Alignment.center, children: [
            AspectRatio(aspectRatio: _controller!.value.aspectRatio, child: VideoPlayer(_controller!)),

            // Controls overlay
            AnimatedOpacity(
              opacity: _showControls ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 300),
              child: IgnorePointer(
                ignoring: !_showControls,
                child: Stack(children: [
                  // خلفية شفافة
                  Positioned.fill(child: Container(color: Colors.black.withOpacity(0.35))),

                  // أزرار التحكم في النص
                  Center(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    _controlBtn(Icons.replay_10, () { _controller!.seekTo(_controller!.value.position - const Duration(seconds: 10)); _startHideTimer(); }),
                    const SizedBox(width: 30),
                    GestureDetector(
                      onTap: () { _controller!.value.isPlaying ? _controller!.pause() : _controller!.play(); _startHideTimer(); },
                      child: Container(padding: const EdgeInsets.all(14),
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: Icon(_controller!.value.isPlaying ? Icons.pause : Icons.play_arrow, size: 35, color: const Color(0xFF2962FF)),
                      ),
                    ),
                    const SizedBox(width: 30),
                    _controlBtn(Icons.forward_10, () { _controller!.seekTo(_controller!.value.position + const Duration(seconds: 10)); _startHideTimer(); }),
                  ])),

                  // زرار Full Screen (أعلى يمين)
                  Positioned(top: 10, right: 10, child: GestureDetector(
                    onTap: () { if (isFullScreen) { Navigator.pop(context); } else { _openFullScreen(); } _startHideTimer(); },
                    child: Container(padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), borderRadius: BorderRadius.circular(8)),
                      child: Icon(isFullScreen ? Icons.fullscreen_exit : Icons.fullscreen, color: Colors.white, size: 24),
                    ),
                  )),

                  // شريط التقدم + الوقت (تحت)
                  Positioned(bottom: 0, left: 0, right: 0, child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter,
                        colors: [Colors.black.withOpacity(0.7), Colors.transparent])),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      VideoProgressIndicator(_controller!, allowScrubbing: true,
                          colors: const VideoProgressColors(playedColor: Color(0xFF2962FF), bufferedColor: Colors.white38, backgroundColor: Colors.white24)),
                      const SizedBox(height: 4),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text(_formatDuration(_controller!.value.position), style: const TextStyle(color: Colors.white, fontSize: 11)),
                        Text(_formatDuration(_controller!.value.duration), style: const TextStyle(color: Colors.white, fontSize: 11)),
                      ]),
                    ]),
                  )),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _controlBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(onTap: onTap,
      child: Container(padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
          child: Icon(icon, color: Colors.white, size: 28)),
    );
  }
}

// ==================== Full Screen Page ====================
class _FullScreenVideo extends StatefulWidget {
  final VideoPlayerController controller;
  const _FullScreenVideo({required this.controller});

  @override
  State<_FullScreenVideo> createState() => _FullScreenVideoState();
}

class _FullScreenVideoState extends State<_FullScreenVideo> {
  bool _showControls = true;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    widget.controller.addListener(_listener);
    _startHideTimer();
  }

  void _listener() { if (mounted) setState(() {}); }

  @override
  void dispose() {
    _hideTimer?.cancel();
    widget.controller.removeListener(_listener);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 5), () {
      if (mounted && widget.controller.value.isPlaying) setState(() => _showControls = false);
    });
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _startHideTimer();
  }

  String _fmt(Duration d) {
    String mm = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    String ss = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "${d.inHours > 0 ? '${d.inHours}:' : ''}$mm:$ss";
  }

  Widget _btn(IconData icon, VoidCallback onTap) => GestureDetector(onTap: onTap,
      child: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
          child: Icon(icon, color: Colors.white, size: 28)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _toggleControls,
        child: Stack(alignment: Alignment.center, children: [
          Center(child: AspectRatio(aspectRatio: widget.controller.value.aspectRatio, child: VideoPlayer(widget.controller))),

          AnimatedOpacity(opacity: _showControls ? 1.0 : 0.0, duration: const Duration(milliseconds: 300),
              child: IgnorePointer(ignoring: !_showControls, child: Stack(children: [
                Positioned.fill(child: Container(color: Colors.black.withOpacity(0.35))),

                Center(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _btn(Icons.replay_10, () { widget.controller.seekTo(widget.controller.value.position - const Duration(seconds: 10)); _startHideTimer(); }),
                  const SizedBox(width: 35),
                  GestureDetector(
                    onTap: () { widget.controller.value.isPlaying ? widget.controller.pause() : widget.controller.play(); _startHideTimer(); },
                    child: Container(padding: const EdgeInsets.all(16), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: Icon(widget.controller.value.isPlaying ? Icons.pause : Icons.play_arrow, size: 40, color: const Color(0xFF2962FF))),
                  ),
                  const SizedBox(width: 35),
                  _btn(Icons.forward_10, () { widget.controller.seekTo(widget.controller.value.position + const Duration(seconds: 10)); _startHideTimer(); }),
                ])),

                // Exit fullscreen
                Positioned(top: 20, right: 20, child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.fullscreen_exit, color: Colors.white, size: 28)),
                )),

                // Progress bar
                Positioned(bottom: 20, left: 20, right: 20, child: Column(mainAxisSize: MainAxisSize.min, children: [
                  VideoProgressIndicator(widget.controller, allowScrubbing: true,
                      colors: const VideoProgressColors(playedColor: Color(0xFF2962FF), bufferedColor: Colors.white38, backgroundColor: Colors.white24)),
                  const SizedBox(height: 6),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text(_fmt(widget.controller.value.position), style: const TextStyle(color: Colors.white, fontSize: 12)),
                    Text(_fmt(widget.controller.value.duration), style: const TextStyle(color: Colors.white, fontSize: 12)),
                  ]),
                ])),
              ]))),
        ]),
      ),
    );
  }
}
