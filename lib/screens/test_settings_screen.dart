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
  // true = وضع التدريب (بدون وقت + ذكاء اصطناعي)
  // false = وضع المحاكاة (وقت محسوب + بدون مساعدة)
  bool _isTutorMode = true;
  int _questionCount = 10;
  String? _selectedYear;

  final List<String> _availableYears = ['الكل (الافتراضي)', '2023', '2024', '2025'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF145A5C),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'إعدادات جلسة التدريب',
          style: TextStyle(color: Color(0xFFE9E5D9), fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFFE9E5D9)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'اختر نظام الاختبار:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFE9E5D9)),
            ),
            const SizedBox(height: 15),

            // خيار وضع التدريب (Tutor Mode)
            GestureDetector(
              onTap: () => setState(() => _isTutorMode = true),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _isTutorMode ? const Color(0xFFDCCDB7) : Colors.transparent,
                  border: Border.all(color: const Color(0xFFDCCDB7), width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.school, color: _isTutorMode ? const Color(0xFF145A5C) : const Color(0xFFDCCDB7)),
                        const SizedBox(width: 10),
                        Text(
                          'وضع التدريب (Tutor Mode)',
                          style: TextStyle(
                            fontSize: 16,
                            color: _isTutorMode ? const Color(0xFF145A5C) : const Color(0xFFDCCDB7),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'بدون وقت محدد. تظهر الإجابة الصحيحة فورا بعد اختيارك مع إمكانية طلب شرح مفصل من المساعد الذكي (قلم AI).',
                      style: TextStyle(
                        fontSize: 12,
                        color: _isTutorMode ? const Color(0xFF145A5C) : const Color(0xFFE9E5D9).withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),

            // خيار وضع المحاكاة (Exam Mode)
            GestureDetector(
              onTap: () => setState(() => _isTutorMode = false),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: !_isTutorMode ? const Color(0xFFDCCDB7) : Colors.transparent,
                  border: Border.all(color: const Color(0xFFDCCDB7), width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.timer, color: !_isTutorMode ? const Color(0xFF145A5C) : const Color(0xFFDCCDB7)),
                        const SizedBox(width: 10),
                        Text(
                          'وضع المحاكاة (Exam Mode)',
                          style: TextStyle(
                            fontSize: 16,
                            color: !_isTutorMode ? const Color(0xFF145A5C) : const Color(0xFFDCCDB7),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'وقت محسوب لكل سؤال. لا تظهر الإجابات الصحيحة ولا يتوفر المساعد الذكي إلا بعد إنهاء الاختبار بالكامل.',
                      style: TextStyle(
                        fontSize: 12,
                        color: !_isTutorMode ? const Color(0xFF145A5C) : const Color(0xFFE9E5D9).withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),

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
                    divisions: 19,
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

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDCCDB7),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: () {
                  // التمرير الذكي: 0 يعني وضع التدريب (لا يوجد وقت)، 1 يعني وضع المحاكاة (يوجد وقت)
                  String isTimedStr = _isTutorMode ? "0" : "1";
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => QuizScreen(
                        roomId: 'bank_${widget.subjectId}_${_questionCount}_${isTimedStr}_${_selectedYear ?? "ALL"}',
                        studentName: widget.studentName,
                      ),
                    ),
                  );
                },
                child: const Text(
                  'انطلق للاختبار',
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