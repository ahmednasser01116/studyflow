import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;
  bool _isWriting = false;

  // 🔑 الـ API Key الخاص بـ OpenAI (تأكد من وجود رصيد في حسابك)
  final String _apiKey = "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";

  @override
  void initState() {
    super.initState();
    _messageController.addListener(() {
      setState(() {
        _isWriting = _messageController.text.trim().isNotEmpty;
      });
    });
  }

  // مسح الشات
  Future<void> _clearChat() async {
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() {
      _messages.clear();
    });
  }

  // إرسال الرسالة لـ OpenAI
  Future<void> _handleSend() async {
    if (_messageController.text.trim().isEmpty) return;

    final userText = _messageController.text.trim();
    setState(() {
      _messages.add({"role": "user", "content": userText});
      _isLoading = true;
      _messageController.clear();
      _isWriting = false;
    });

    try {
      // رابط OpenAI الرسمي للـ Chat
      final url = Uri.parse("https://api.openai.com/v1/chat/completions");

      final response = await http.post(
        url,
        headers: {
          "Authorization": "Bearer $_apiKey",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "model": "gpt-4o-mini", // الموديل الأحدث والأسرع
          "messages": [
            {
              "role": "system",
              "content": "You are a helpful university assistant. Answer students' questions clearly and professionally."
            },
            {"role": "user", "content": userText}
          ],
          "temperature": 0.7,
        }),
      );

      // طباعة التشخيص في الـ Console
      print("Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final String botResponse = data['choices'][0]['message']['content'];

        setState(() {
          _isLoading = false;
          _messages.add({
            "role": "bot",
            "content": botResponse.trim()
          });
        });
      } else {
        // فحص الأخطاء الشائعة (مثل انتهاء الرصيد 401 أو 429)
        setState(() {
          _isLoading = false;
          _messages.add({
            "role": "bot",
            "content": "Error: ${response.statusCode}. تأكد من شحن رصيد في OpenAI."
          });
        });
      }
    } catch (e) {
      print("Error: $e");
      setState(() {
        _isLoading = false;
        _messages.add({
          "role": "bot",
          "content": "مشكلة في الاتصال.. تأكد من الإنترنت."
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF8F3), // خلفية هادئة
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: const Text("AI Assistant", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // قائمة الرسائل
          Expanded(
            child: RefreshIndicator(
              onRefresh: _clearChat,
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  bool isUser = _messages[index]["role"] == "user";
                  return _buildChatBubble(isUser, _messages[index]["content"]!);
                },
              ),
            ),
          ),

          // مؤشر التحميل
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF2962FF)),
            ),

          // منطقة الإدخال
          _buildInputArea(),
        ],
      ),
    );
  }

  // فقاعة الدردشة
  Widget _buildChatBubble(bool isUser, String text) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFF4285F4) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(15),
            topRight: const Radius.circular(15),
            bottomLeft: Radius.circular(isUser ? 15 : 0),
            bottomRight: Radius.circular(isUser ? 0 : 15),
          ),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))
          ],
        ),
        child: Text(
          text,
          style: TextStyle(
              color: isUser ? Colors.white : Colors.black87,
              fontSize: 15,
              height: 1.4
          ),
        ),
      ),
    );
  }

  // منطقة كتابة الرسالة
  Widget _buildInputArea() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
              ),
              child: TextField(
                controller: _messageController,
                decoration: const InputDecoration(
                  hintText: "Ask in your courses",
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _handleSend,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: const Color(0xFF2962FF),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Color(0xFF2962FF).withOpacity(0.4), blurRadius: 6)]
              ),
              child: Icon(
                _isWriting ? Icons.send : Icons.chat_bubble_outline,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}