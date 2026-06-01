import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:finalproject/Apiconstant.dart';

// ==================== تهيئة الإشعارات المحلية ====================
final FlutterLocalNotificationsPlugin localNotifPlugin = FlutterLocalNotificationsPlugin();

Future<void> initLocalNotifications() async {
  const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
  const initSettings = InitializationSettings(android: androidSettings);
  await localNotifPlugin.initialize(initSettings);
}

Future<void> showLocalNotification(String title, String body, int id) async {
  const androidDetails = AndroidNotificationDetails(
    'notifications_channel', 'Notifications',
    channelDescription: 'App notifications',
    importance: Importance.high,
    priority: Priority.high,
    playSound: true,
  );
  const details = NotificationDetails(android: androidDetails);
  await localNotifPlugin.show(id, title, body, details);
}

// ==================== Model ====================
class NotificationModel {
  final int id;
  final String title, message, type;
  final int lectureId;
  final DateTime createdAt;

  NotificationModel({required this.id, required this.title, required this.message, required this.type, required this.lectureId, required this.createdAt});

  factory NotificationModel.fromJson(Map<String, dynamic> json) => NotificationModel(
    id: json['id'] ?? 0, title: json['title'] ?? '', message: json['message'] ?? '',
    type: json['type'] ?? '', lectureId: json['lectureId'] ?? 0,
    createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
  );
}

// ==================== Helper ====================
class NotificationHelper {
  static Future<int> getUnreadCount() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final readIds = prefs.getStringList('read_notification_ids') ?? [];
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/Notifications'),
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> list = data['data'] ?? [];
        int unread = 0;
        for (var n in list) {
          if (!readIds.contains(n['id'].toString())) unread++;
        }
        return unread;
      }
    } catch (_) {}
    return 0;
  }

  /// هذه الدالة تتحقق من الإشعارات الجديدة وتعرضها كإشعار على الموبايل
  static Future<void> checkAndShowNewNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final shownIds = prefs.getStringList('shown_notification_ids') ?? [];

      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/Notifications'),
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> list = data['data'] ?? [];

        for (var n in list) {
          String nId = n['id'].toString();
          if (!shownIds.contains(nId)) {
            // إشعار جديد لم يتم عرضه من قبل - نعرضه على الموبايل
            await showLocalNotification(
              n['title'] ?? 'إشعار جديد',
              n['message'] ?? '',
              n['id'] ?? 0,
            );
            shownIds.add(nId);
          }
        }
        await prefs.setStringList('shown_notification_ids', shownIds);
      }
    } catch (_) {}
  }
}

// ==================== الشاشة ====================
class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});
  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  List<NotificationModel> notifications = [];
  Set<String> previouslyReadIds = {};
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() { super.initState(); _fetchNotifications(); }

  Future<void> _fetchNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      previouslyReadIds = (prefs.getStringList('read_notification_ids') ?? []).toSet();

      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/Notifications'),
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> list = data['data'] ?? [];
        setState(() { notifications = list.map((e) => NotificationModel.fromJson(e)).toList(); isLoading = false; });
        final allIds = notifications.map((n) => n.id.toString()).toList();
        final merged = {...previouslyReadIds, ...allIds}.toList();
        await prefs.setStringList('read_notification_ids', merged);
      } else {
        setState(() { errorMessage = 'فشل تحميل الإشعارات: ${response.statusCode}'; isLoading = false; });
      }
    } catch (e) { setState(() { errorMessage = 'حدث خطأ: $e'; isLoading = false; }); }
  }

  IconData _getTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'video': return Icons.play_circle_filled;
      case 'audio': return Icons.headphones_rounded;
      case 'mindmap': return Icons.account_tree_rounded;
      case 'questions': return Icons.quiz_rounded;
      default: return Icons.notifications_rounded;
    }
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'video': return const Color(0xFFFF6D00);
      case 'audio': return const Color(0xFF7C4DFF);
      case 'mindmap': return const Color(0xFF00BFA5);
      case 'questions': return const Color(0xFF2962FF);
      default: return Colors.grey;
    }
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    if (diff.inDays < 7) return 'منذ ${diff.inDays} يوم';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F3),
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, centerTitle: true,
        title: const Text("Notifications", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 20)),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20), onPressed: () => Navigator.pop(context)),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF2962FF)))
          : errorMessage.isNotEmpty
          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.error_outline, size: 60, color: Colors.red), const SizedBox(height: 16),
        Text(errorMessage, style: const TextStyle(color: Colors.red, fontSize: 16)), const SizedBox(height: 16),
        ElevatedButton(onPressed: () { setState(() { isLoading = true; errorMessage = ''; }); _fetchNotifications(); }, child: const Text("إعادة المحاولة")),
      ]))
          : notifications.isEmpty
          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.notifications_off_outlined, size: 80, color: Colors.grey.shade300), const SizedBox(height: 16),
        const Text("No notifications yet", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey)),
      ]))
          : RefreshIndicator(onRefresh: _fetchNotifications, color: const Color(0xFF2962FF),
          child: ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), itemCount: notifications.length,
            itemBuilder: (context, index) {
              final n = notifications[index];
              final bool isUnread = !previouslyReadIds.contains(n.id.toString());
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: isUnread ? const Color(0xFFE8F0FE) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isUnread ? const Color(0xFF2962FF).withOpacity(0.3) : Colors.grey.shade200),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  leading: Container(width: 48, height: 48,
                      decoration: BoxDecoration(color: _getTypeColor(n.type).withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                      child: Icon(_getTypeIcon(n.type), color: _getTypeColor(n.type), size: 26)),
                  title: Row(children: [
                    Expanded(child: Text(n.title, style: TextStyle(fontWeight: isUnread ? FontWeight.bold : FontWeight.w600, fontSize: 15))),
                    if (isUnread) Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF2962FF), shape: BoxShape.circle)),
                  ]),
                  subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const SizedBox(height: 4),
                    Text(n.message, style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.3)),
                    const SizedBox(height: 6),
                    Text(_timeAgo(n.createdAt), style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
                  ]),
                ),
              );
            },
          )),
    );
  }
}
