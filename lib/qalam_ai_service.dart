import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../theme/qalam_colors.dart'; // تمت إضافة ملف الألوان لتوحيد التصميم

class QalamAiService extends StatefulWidget {
  final String promptType;
  final String data;
  final String? title;

  const QalamAiService({
    Key? key,
    required this.promptType,
    required this.data,
    this.title,
  }) : super(key: key);

  static void askAI(BuildContext context, {required String title, required String data, String promptType = 'general'}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QalamAiService(
          promptType: promptType,
          data: data,
          title: title,
        ),
      ),
    );
  }

  @override
  State<QalamAiService> createState() => _QalamAiServiceState();
}

class _QalamAiServiceState extends State<QalamAiService> {
  String aiResponse = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _generateAIResponse();
  }

  Future<void> _generateAIResponse() async {
    final Uri apiUrl = Uri.parse('https://njbttlloeboxjlcwmexa.supabase.co/functions/v1/ask-gemini');
    const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5qYnR0bGxvZWJveGpsY3dtZXhhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODMxMDY2NjMsImV4cCI6MjA5ODY4MjY2M30.N469oDtc06Ti_YBY2ZzE-vC2tiR-whNJVn1hNL8bd0A';

    String promptText = '';

    // تم تعديل التوجيه (Prompt) هنا ليتعرف على اللغة ويرد بناء عليها
    if (widget.promptType == 'research_explain') {
      promptText = 'أنت أستاذ أكاديمي خبير في البحث العلمي. اشرح هذه النقطة لطالب طب بشكل مبسط باللغة العربية: ${widget.data}';
    } else if (widget.promptType == 'question_explain') {
      promptText = '''
أنت بروفيسور طبي خبير. قم بشرح هذا السؤال الطبي ووضح سبب اختيار الإجابة الصحيحة.
قاعدة هامة جدا: يجب أن تجيب بنفس لغة السؤال تماما.
- إذا كان السؤال باللغة الإنجليزية، يجب أن يكون شرحك بالكامل باللغة الإنجليزية.
- إذا كان السؤال باللغة العربية، يجب أن يكون شرحك باللغة العربية مع الحفاظ على المصطلحات الطبية باللغة الإنجليزية.
السؤال: ${widget.data}
''';
    } else {
      promptText = widget.data;
    }

    try {
      final response = await http.post(
        apiUrl,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $supabaseAnonKey',
        },
        body: jsonEncode({'prompt': promptText}),
      );

      if (response.statusCode == 200) {
        final decodedData = jsonDecode(utf8.decode(response.bodyBytes));
        if (mounted) {
          setState(() {
            aiResponse = decodedData['reply'] ?? 'لا يوجد رد من النموذج';
            isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            aiResponse = 'خطأ من السيرفر (${response.statusCode}):\n${response.body}';
            isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          aiResponse = 'تعذر الاتصال بسيرفر Supabase:\n$e';
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: QalamColors.cream,
      appBar: AppBar(
        backgroundColor: QalamColors.teal,
        title: Text(
          widget.title ?? 'المساعد الذكي',
          style: const TextStyle(color: QalamColors.cream, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: QalamColors.cream),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(color: QalamColors.teal),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: QalamColors.sand, width: 2),
          ),
          child: Text(
            aiResponse,
            // تم إزالة الإجبار على اليمين لكي يظهر النص الإنجليزي بشكل صحيح من اليسار لليمين
            style: const TextStyle(
              fontSize: 16,
              height: 1.6,
              color: QalamColors.teal,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}