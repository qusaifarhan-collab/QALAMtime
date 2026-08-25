import 'package:flutter/material.dart';
import 'quiz_screen.dart';

class TestSettingsScreen extends StatefulWidget {
  final String subjectId;
  final String studentName;

  const TestSettingsScreen({
    super.key,
    required this.subjectId,
    required this.studentName,
  });

  @override
  State<TestSettingsScreen> createState() => _TestSettingsScreenState();
}

class _TestSettingsScreenState extends State<TestSettingsScreen> {
  // متغيرات الإعدادات التي يختارها الطالب
  bool _isTimed = true; // الافتراضي: بوقت
  int _questionCount = 10; // الافتراضي: 10 أسئلة
  String? _selectedYear; // السنة اختياري

  // قائمة وهمية للسنوات المتاحة (سيتم جلبها لاحقاً من قاعدة البيانات إذا أردت)
  final List<String> _availableYears = ['الكل (الافتراضي)', '2023', '2024', '2025'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF145A5C), // البترولي
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'إعدادات جلسة التدريب',
          style: TextStyle(color: Color(0xFFE9E5D9), fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. تحديد نوع الاختبار (بوقت أم بدون وقت)
            const Text(
              'نوع الاختبار:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFE9E5D9)),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _isTimed = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                        color: _isTimed ? const Color(0xFFDCCDB7) : Colors.transparent,
                        border: Border.all(color: const Color(0xFFDCCDB7)),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.timer, color: _isTimed ? const Color(0xFF145A5C) : const Color(0xFFDCCDB7)),
                          const SizedBox(width: 8),
                          Text(
                            'وقت محسوب',
                            style: TextStyle(
                              color: _isTimed ? const Color(0xFF145A5C) : const Color(0xFFDCCDB7),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _isTimed = false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                        color: !_isTimed ? const Color(0xFFDCCDB7) : Colors.transparent,
                        border: Border.all(color: const Color(0xFFDCCDB7)),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.timer_off, color: !_isTimed ? const Color(0xFF145A5C) : const Color(0xFFDCCDB7)),
                          const SizedBox(width: 8),
                          Text(
                            'بدون وقت',
                            style: TextStyle(
                              color: !_isTimed ? const Color(0xFF145A5C) : const Color(0xFFDCCDB7),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // 2. تحديد عدد الأسئلة
            const Text(
              'عدد الأسئلة:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFE9E5D9)),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFFE9E5D9),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  Text(
                    '$_questionCount أسئلة',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF145A5C)),
                  ),
                  Slider(
                    activeColor: const Color(0xFF145A5C),
                    inactiveColor: const Color(0xFF145A5C).withOpacity(0.3),
                    value: _questionCount.toDouble(),
                    min: 5,
                    max: 100,
                    divisions: 19, // قفزات (5, 10, 15... 100)
                    onChanged: (value) {
                      setState(() {
                        _questionCount = value.toInt();
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // 3. تحديد العام (اختياري)
            const Text(
              'تصفية حسب العام (اختياري):',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFE9E5D9)),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE9E5D9),
                borderRadius: BorderRadius.circular(15),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedYear,
                  hint: const Text('جميع السنوات', style: TextStyle(color: Color(0xFF145A5C), fontWeight: FontWeight.bold)),
                  isExpanded: true,
                  icon: const Icon(Icons.calendar_month, color: Color(0xFF145A5C)),
                  items: _availableYears.map((year) {
                    return DropdownMenuItem<String>(
                      value: year == 'الكل (الافتراضي)' ? null : year,
                      child: Text(year, style: const TextStyle(color: Color(0xFF145A5C), fontWeight: FontWeight.bold)),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedYear = val;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 50),

            // زر الانطلاق إلى الاختبار!
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDCCDB7), // الرملي
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: () {
                  // هنا يتم تمرير الإعدادات إلى شاشة الأسئلة
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => QuizScreen(
                        // التعديل الذكي: دمج الإعدادات في المتغير roomId مؤقتاً لتفهمها شاشة الأسئلة
                        // صيغة التمرير: bank_ID_LIMIT_ISTIMED_YEAR
                        roomId: 'bank_${widget.subjectId}_${_questionCount}_${_isTimed ? 1 : 0}_${_selectedYear ?? "ALL"}',
                        studentName: widget.studentName,
                      ),
                    ),
                  );
                },
                child: const Text(
                  'انطلق للاختبار 🚀',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF145A5C),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}