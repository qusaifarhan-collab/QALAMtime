import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../theme/qalam_colors.dart';

class AcademicChatView extends StatefulWidget {
  const AcademicChatView({super.key});

  @override
  State<AcademicChatView> createState() => _AcademicChatViewState();
}

class _AcademicChatViewState extends State<AcademicChatView> {
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;

  // 💡 رابط السيرفر الذي اختبرناه في Supabase واشتغل بنجاح
  final Uri _apiUrl = Uri.parse('https://njbttlloeboxjlcwmexa.supabase.co/functions/v1/ask-gemini');
  final String _supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5qYnR0bGxvZWJveGpsY3dtZXhhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODMxMDY2NjMsImV4cCI6MjA5ODY4MjY2M30.N469oDtc06Ti_YBY2ZzE-vC2tiR-whNJVn1hNL8bd0A';

  @override
  void initState() {
    super.initState();
    _messages.add({'sender': 'ai', 'text': 'أهلاً بك يا عزيزي الطالب أنا المساعد الأكاديمي "قلم AI". تفضل بطرح أي سؤال.'});
  }

  Future<void> _sendMessage() async {
    if (_chatController.text.trim().isEmpty) return;

    final userText = _chatController.text.trim();
    _chatController.clear();

    setState(() {
      _messages.add({'sender': 'user', 'text': userText});
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final response = await http.post(
        _apiUrl,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_supabaseAnonKey',
        },
        body: jsonEncode({'prompt': userText}),
      );

      if (response.statusCode == 200) {
        final decodedData = jsonDecode(utf8.decode(response.bodyBytes));
        setState(() {
          _messages.add({'sender': 'ai', 'text': decodedData['reply'] ?? 'لا يوجد رد.'});
        });
      } else {
        setState(() {
          _messages.add({'sender': 'ai', 'text': 'عذراً، حدث خطأ من السيرفر (الكود: ${response.statusCode})'});
        });
      }
    } catch (e) {
      setState(() {
        _messages.add({'sender': 'ai', 'text': 'تعذر الاتصال، يرجى التأكد من الإنترنت.'});
      });
    }
    setState(() => _isLoading = false);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: QalamColors.teal,
      appBar: AppBar(
        backgroundColor: QalamColors.sand,
        elevation: 0,
        title: const Text('قلم AI', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final isUser = _messages[index]['sender'] == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerLeft : Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
                    decoration: BoxDecoration(
                      color: isUser ? QalamColors.sand : QalamColors.cream,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      _messages[index]['text']!,
                      style: const TextStyle(fontSize: 16, color: QalamColors.teal, height: 1.5),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isLoading) const Padding(padding: EdgeInsets.all(8.0), child: Text('قلم AI يكتب الرد...', style: TextStyle(color: QalamColors.sand))),
          Container(
            padding: const EdgeInsets.all(16),
            color: QalamColors.teal,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _chatController,
                    style: const TextStyle(color: QalamColors.teal),
                    decoration: InputDecoration(
                      hintText: 'اسأل عن أي مصطلح طبي...',
                      filled: true,
                      fillColor: QalamColors.cream,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: _sendMessage,
                  child: const CircleAvatar(backgroundColor: QalamColors.sand, child: Icon(Icons.send, color: QalamColors.teal)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}