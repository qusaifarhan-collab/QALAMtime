import 'package:flutter/material.dart';
import 'screens/focus_timer_screen.dart';
import 'weekly_routine_screen.dart';
import 'theme/qalam_colors.dart';

class TimeManagementScreen extends StatefulWidget {
  const TimeManagementScreen({super.key});

  @override
  State<TimeManagementScreen> createState() => _TimeManagementScreenState();
}

class _TimeManagementScreenState extends State<TimeManagementScreen> {
  // false = مؤقت التركيز هو المفتوح، true = الجدول اليومي هو المفتوح
  bool _showRoutineTab = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // الأزرار العلوية المنفصلة الجديدة
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _showRoutineTab = false; // فتح مؤقت التركيز
                    });
                  },
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      // إذا لم يكن الجدول مفتوحاً (أي المؤقت هو النشط)، اجعله كريمي، وإلا رملي
                      color: !_showRoutineTab ? QalamColors.cream : QalamColors.sand,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: !_showRoutineTab
                          ? [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 6, offset: const Offset(0, 2))]
                          : [],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'مؤقت التركيز',
                      style: TextStyle(
                        color: QalamColors.teal,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _showRoutineTab = true; // فتح الجدول اليومي
                    });
                  },
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      // إذا كان الجدول هو النشط، اجعله كريمي، وإلا رملي
                      color: _showRoutineTab ? QalamColors.cream : QalamColors.sand,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: _showRoutineTab
                          ? [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 6, offset: const Offset(0, 2))]
                          : [],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'الجدول اليومي',
                      style: TextStyle(
                        color: QalamColors.teal,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // عرض الشاشة المحددة بناءً على الزر المضغوط
        Expanded(
          child: _showRoutineTab
              ? const WeeklyRoutineScreen(embedded: true)
              : const FocusTimerScreen(embedded: true),
        ),
      ],
    );
  }
}