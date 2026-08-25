import 'package:flutter/material.dart';
import 'theme/qalam_colors.dart'; // استدعاء ملف الألوان الجديد

class WeeklyRoutineScreen extends StatefulWidget {
  const WeeklyRoutineScreen({Key? key}) : super(key: key);

  @override
  State<WeeklyRoutineScreen> createState() => _WeeklyRoutineScreenState();
}

class _WeeklyRoutineScreenState extends State<WeeklyRoutineScreen> {
  String selectedDay = 'السبت';
  final List<String> days = ['السبت', 'الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 1. تغيير الخلفية لتكون الزيتي الأنيق الخاص بالهوية الجديدة
      backgroundColor: QalamColors.teal,

      // 2. تحديث شريط الـ AppBar
      appBar: AppBar(
        backgroundColor: Colors.transparent, // شفاف ليندمج مع الخلفية الزيتية
        elevation: 0,
        title: const Text(
          'الروتين الأسبوعي',
          style: TextStyle(color: QalamColors.cream, fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        actions: [
          TextButton.icon(
            onPressed: () {
              // زر تقرير الذكاء الاصطناعي
            },
            icon: const Icon(Icons.auto_awesome, color: QalamColors.sand),
            label: const Text(
              'تقرير AI',
              style: TextStyle(color: QalamColors.sand, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),

      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // شريط التقدم (Progress Bar)
            const SizedBox(height: 10),
            Row(
              children: [
                const Text('خط التقدم', style: TextStyle(color: Colors.white70, fontSize: 12)),
                const Spacer(),
                const Icon(Icons.check_circle_outline, color: QalamColors.sand, size: 16),
                const SizedBox(width: 5),
                const Text('اعتماد الجدول للأسبوع القادم', style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: const LinearProgressIndicator(
                value: 0.3, // نسبة تجريبية 30%
                minHeight: 6,
                backgroundColor: Colors.white24,
                valueColor: AlwaysStoppedAnimation<Color>(QalamColors.sand),
              ),
            ),
            const SizedBox(height: 25),

            // 3. تحديث شريط اختيار الأيام أفقياً (تصميم الأزرار المفرغة)
            SizedBox(
              height: 45,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: days.map((day) {
                  bool isSelected = selectedDay == day;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: ChoiceChip(
                      label: Text(day),
                      selected: isSelected,
                      showCheckmark: false, // إخفاء علامة الصح الافتراضية
                      selectedColor: QalamColors.cream, // لون الزر المختار (كريمي)
                      backgroundColor: QalamColors.teal, // لون الزر غير المختار (زيتي مفرغ)
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isSelected ? QalamColors.cream : Colors.white70,
                          width: 1.5,
                        ),
                      ),
                      labelStyle: TextStyle(
                        color: isSelected ? QalamColors.teal : Colors.white, // النص يتغير لونه عكس الزر
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (selected) {
                        setState(() {
                          selectedDay = day;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 30),

            // 4. الفترات اليومية (تحديث الألوان والأيقونات)
            _buildTimeSection('فترة الليل', [12, 1, 2], Icons.bedtime_outlined),
            _buildTimeSection('فترة الصباح', [5, 6, 7], Icons.wb_sunny_outlined),
            _buildTimeSection('فترة الظهر', [12, 1, 2], Icons.wb_sunny),
            _buildTimeSection('فترة العصر', [3, 4, 5], Icons.cloud_outlined),
            _buildTimeSection('فترة المغرب', [6, 7, 8], Icons.nights_stay_outlined),
          ],
        ),
      ),
    );
  }

  // تحديث شكل الفترات لتطابق التصميم الجديد
  Widget _buildTimeSection(String title, List<int> hours, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Row(
            children: [
              Icon(icon, color: QalamColors.sand, size: 22),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: QalamColors.cream,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.2, // لتصبح البطاقات مستطيلة قليلاً وليست مربعة تماماً
          ),
          itemCount: hours.length,
          itemBuilder: (context, index) {
            // 5. المربعات أو المهام
            return Material(
              color: QalamColors.cream, // خلفية المربع كريمية
              borderRadius: BorderRadius.circular(15), // حواف ناعمة جداً
              child: InkWell(
                borderRadius: BorderRadius.circular(15),
                onTap: () {
                  // حدث الضغط على المربع لإضافة مهمة أو فتح التفاصيل
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_circle_outline, color: QalamColors.teal, size: 28),
                    const SizedBox(height: 8),
                    Text(
                      '${hours[index]} ${title.contains('الصباح') ? 'ص' : 'م'}',
                      style: const TextStyle(
                        color: QalamColors.teal, // النص بالزيتي
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}