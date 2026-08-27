import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../theme/qalam_colors.dart';

class QalamAiService {
  static void askAI(BuildContext context, {required String title, required String data, String promptType = 'general'}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _InteractiveAIBottomSheet(
        title: title,
        data: data,
        promptType: promptType,
      ),
    );
  }
}

class _InteractiveAIBottomSheet extends StatefulWidget {
  final String title;
  final String data;
  final String promptType;

  const _InteractiveAIBottomSheet({
    Key? key,
    required this.title,
    required this.data,
    required this.promptType,
  }) : super(key: key);

  @override
  State<_InteractiveAIBottomSheet> createState() => _InteractiveAIBottomSheetState();
}

class _InteractiveAIBottomSheetState extends State<_InteractiveAIBottomSheet> {
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, String>> _messages = [];
  bool _isLoading = true;

  // 💡 رابط سيرفر Supabase الخاص بك (الذي رفعنا إليه Llama للتو)
  final Uri _apiUrl = Uri.parse('https://njbttlloeboxjlcwmexa.supabase.co/functions/v1/ask-gemini');
  final String _supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5qYnR0bGxvZWJveGpsY3dtZXhhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODMxMDY2NjMsImV4cCI6MjA5ODY4MjY2M30.N469oDtc06Ti_YBY2ZzE-vC2tiR-whNJVn1hNL8bd0A';

  @override
  void initState() {
    super.initState();
    _sendInitialPrompt();
  }

  Future<void> _sendInitialPrompt() async {
    String promptText = '';

    if (widget.promptType == 'research_explain') {
      promptText = 'أنت أستاذ أكاديمي خبير. اشرح هذه النقطة لطالب طب مبسطاً باللغة العربية: ${widget.data}';
    } else if (widget.promptType == 'question_explain') {
      promptText = '''
أنت بروفيسور طبي خبير (قلم AI). اشرح هذا السؤال.
إذا كان السؤال إنجليزي اشرح بالإنجليزي، وإذا كان عربي اشرح بالعربي.
السؤال والخيارات:
${widget.data}
''';
    } else {
      promptText = widget.data;
    }

    await _callSupabaseAPI(promptText);
  }

  Future<void> _sendFollowUpMessage() async {
    if (_chatController.text.trim().isEmpty) return;

    final userText = _chatController.text.trim();
    _chatController.clear();

    setState(() {
      _messages.add({'sender': 'user', 'text': userText});
      _isLoading = true;
    });
    _scrollToBottom();

    String contextualPrompt = '''
بالاعتماد على هذا السؤال الطبي:
${widget.data}

الطالب يسألك الآن هذا الاستفسار الإضافي:
$userText
''';

    await _callSupabaseAPI(contextualPrompt);
  }

  // 💡 دالة الاتصال بسيرفر Supabase
  Future<void> _callSupabaseAPI(String promptText) async {
    try {
      final response = await http.post(
        _apiUrl,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_supabaseAnonKey',
        },
        body: jsonEncode({'prompt': promptText}),
      );

      if (response.statusCode == 200) {
        final decodedData = jsonDecode(utf8.decode(response.bodyBytes));
        if (mounted) {
          setState(() {
            _messages.add({'sender': 'ai', 'text': decodedData['reply'] ?? 'لا يوجد رد من النموذج.'});
            _isLoading = false;
          });
          _scrollToBottom();
        }
      } else {
        if (mounted) {
          setState(() {
            _messages.add({'sender': 'ai', 'text': 'عذراً، حدث خطأ من السيرفر. (الكود: ${response.statusCode})'});
            _isLoading = false;
          });
          _scrollToBottom();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _messages.add({'sender': 'ai', 'text': 'تعذر الاتصال بالسيرفر. يرجى التحقق من الإنترنت.'});
          _isLoading = false;
        });
        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * 0.85;

    return Container(
      height: height,
      decoration: const BoxDecoration(
        color: QalamColors.teal,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 15),
            decoration: const BoxDecoration(color: QalamColors.sand, borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.smart_toy, color: QalamColors.teal),
                const SizedBox(width: 10),
                Text(widget.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: QalamColors.teal)),
              ],
            ),
          ),
          Expanded(
            child: _messages.isEmpty && _isLoading
                ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [CircularProgressIndicator(color: QalamColors.sand), SizedBox(height: 15), Text('قلم AI يجهز الشرح...', style: TextStyle(color: QalamColors.cream))]))
                : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg['sender'] == 'user';

                return Align(
                  alignment: isUser ? Alignment.centerLeft : Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isUser ? QalamColors.sand : QalamColors.cream,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(15), topRight: const Radius.circular(15),
                        bottomLeft: isUser ? Radius.zero : const Radius.circular(15),
                        bottomRight: isUser ? const Radius.circular(15) : Radius.zero,
                      ),
                    ),
                    child: Text(msg['text']!, textDirection: isUser ? TextDirection.rtl : null, style: const TextStyle(fontSize: 16, color: QalamColors.teal, height: 1.5)),
                  ),
                );
              },
            ),
          ),
          if (_isLoading && _messages.isNotEmpty)
            const Padding(padding: EdgeInsets.symmetric(vertical: 8.0), child: Text('قلم AI يكتب الرد...', style: TextStyle(color: QalamColors.sand, fontSize: 12))),
          Container(
            padding: EdgeInsets.only(left: 16, right: 16, top: 12, bottom: MediaQuery.of(context).viewInsets.bottom + 16),
            decoration: BoxDecoration(color: QalamColors.teal.withValues(alpha: 0.9), border: const Border(top: BorderSide(color: QalamColors.sand, width: 1))),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _chatController,
                    style: const TextStyle(color: QalamColors.teal),
                    decoration: InputDecoration(hintText: 'مثال: اشرح لي الخيار C...', hintStyle: TextStyle(color: QalamColors.teal.withValues(alpha: 0.5)), filled: true, fillColor: QalamColors.cream, contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14), border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none)),
                    onSubmitted: (_) => _sendFollowUpMessage(),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: _sendFollowUpMessage,
                  child: Container(padding: const EdgeInsets.all(14), decoration: const BoxDecoration(color: QalamColors.sand, shape: BoxShape.circle), child: const Icon(Icons.send, color: QalamColors.teal)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}