import 'package:flutter/material.dart';
import '../theme/qalam_colors.dart';

class RoutineDashboardScreen extends StatefulWidget {
  const RoutineDashboardScreen({super.key});

  @override
  State<RoutineDashboardScreen> createState() => _RoutineDashboardScreenState();
}

class _RoutineDashboardScreenState extends State<RoutineDashboardScreen> {
  final List<String> weekDays = ['السبت', 'الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'];
  late String selectedDay;

  final List<Map<String, dynamic>> periods = [
    {'name': 'فترة الليل', 'start': 0, 'end': 5, 'icon': Icons.bedtime_outlined},
    {'name': 'فترة الصباح', 'start': 5, 'end': 12, 'icon': Icons.wb_sunny_outlined},
    {'name': 'فترة الظهر', 'start': 12, 'end': 15, 'icon': Icons.wb_sunny},
    {'name': 'فترة العصر', 'start': 15, 'end': 18, 'icon': Icons.cloud_outlined},
    {'name': 'فترة المغرب', 'start': 18, 'end': 20, 'icon': Icons.nights_stay_outlined},
    {'name': 'فترة العشاء', 'start': 20, 'end': 24, 'icon': Icons.nights_stay},
  ];

  List<Map<String, dynamic>> allTasks = [
    {'id': 1, 'day': 'السبت', 'title': 'مراجعة مادة التشريح', 'startHour': 6, 'duration': 2, 'isCompleted': false},
    {'id': 2, 'day': 'السبت', 'title': 'محاضرة علم وظائف الأعضاء', 'startHour': 10, 'duration': 2, 'isCompleted': false},
    {'id': 3, 'day': 'الأحد', 'title': 'عملي هستولوجي', 'startHour': 8, 'duration': 3, 'isCompleted': false},
    {'id': 4, 'day': 'السبت', 'title': 'مذاكرة هادئة / أو نوم', 'startHour': 1, 'duration': 3, 'isCompleted': false},
  ];

  @override
  void initState() {
    super.initState();
    _setTodayAsSelectedDay();
  }

  void _setTodayAsSelectedDay() {
    int weekday = DateTime.now().weekday;
    switch (weekday) {
      case 1: selectedDay = 'الإثنين'; break;
      case 2: selectedDay = 'الثلاثاء'; break;
      case 3: selectedDay = 'الأربعاء'; break;
      case 4: selectedDay = 'الخميس'; break;
      case 5: selectedDay = 'الجمعة'; break;
      case 6: selectedDay = 'السبت'; break;
      case 7: selectedDay = 'الأحد'; break;
      default: selectedDay = 'السبت';
    }
  }

  List<Map<String, dynamic>> get dailyTasks => allTasks.where((t) => t['day'] == selectedDay).toList();

  double get completionPercentage {
    if (dailyTasks.isEmpty) return 0.0;
    int completed = dailyTasks.where((task) => task['isCompleted']).length;
    return completed / dailyTasks.length;
  }

  String formatHour(int hour) {
    if (hour == 0 || hour == 24) return '12 ص';
    if (hour > 12) return '${hour - 12} م';
    if (hour == 12) return '12 م';
    return '$hour ص';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: QalamColors.cream, // خلفية كريمية فاتحة
      child: Column(
        children: [
          // شريط التقدم العلوي
          Container(
            padding: const EdgeInsets.only(top: 40, right: 20, left: 20, bottom: 15),
            decoration: BoxDecoration(color: QalamColors.teal, borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(20), bottomRight: Radius.circular(20))),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('الروتين الأسبوعي', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: QalamColors.white)),
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome, color: QalamColors.sand, size: 20),
                        const SizedBox(width: 5),
                        const Text('تقرير AI', style: TextStyle(color: QalamColors.sand, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: completionPercentage,
                    minHeight: 8,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(QalamColors.sand),
                  ),
                ),
              ],
            ),
          ),

          // شريط الأيام
          Container(
            height: 70,
            padding: const EdgeInsets.symmetric(vertical: 15),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: weekDays.length,
              itemBuilder: (context, index) {
                String day = weekDays[index];
                bool isSelected = day == selectedDay;
                return GestureDetector(
                  onTap: () => setState(() => selectedDay = day),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      color: isSelected ? QalamColors.teal : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isSelected ? QalamColors.teal : QalamColors.teal.withOpacity(0.3)),
                    ),
                    child: Center(
                      child: Text(day, style: TextStyle(color: isSelected ? QalamColors.white : QalamColors.teal, fontWeight: FontWeight.bold)),
                    ),
                  ),
                );
              },
            ),
          ),

          // فترات اليوم والمهام
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: periods.length,
              itemBuilder: (context, index) {
                var period = periods[index];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Icon(period['icon'], color: QalamColors.teal, size: 20),
                          const SizedBox(width: 8),
                          Text(period['name'], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: QalamColors.teal)),
                          const Spacer(),
                          Text('${formatHour(period['start'])} - ${formatHour(period['end'])}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _buildTimeSlotsForPeriod(period['start'], period['end']),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildTimeSlotsForPeriod(int start, int end) {
    List<Widget> slots = [];
    int h = start;
    while (h < end) {
      var taskIndex = dailyTasks.indexWhere((t) => t['startHour'] == h);
      if (taskIndex != -1) {
        var task = dailyTasks[taskIndex];
        int duration = task['duration'];
        if (h + duration > end) duration = end - h;
        slots.add(_buildTaskBlock(task, duration));
        h += duration;
      } else {
        slots.add(_buildEmptyBlock(h));
        h++;
      }
    }
    return slots;
  }

  Widget _buildTaskBlock(Map<String, dynamic> task, int displayDuration) {
    double blockWidth = 120.0 * displayDuration;
    return Container(
      width: blockWidth,
      height: 90,
      margin: const EdgeInsets.only(left: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: task['isCompleted'] ? QalamColors.sand.withOpacity(0.5) : QalamColors.sand,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Checkbox(
            value: task['isCompleted'],
            activeColor: QalamColors.teal,
            onChanged: (val) {
              setState(() {
                var actualTask = allTasks.firstWhere((t) => t['id'] == task['id']);
                actualTask['isCompleted'] = val;
              });
            },
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  task['title'],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    decoration: task['isCompleted'] ? TextDecoration.lineThrough : null,
                    color: QalamColors.teal,
                  ),
                ),
                const SizedBox(height: 5),
                Text('${formatHour(task['startHour'])} (${task['duration']} ساعات)', style: TextStyle(fontSize: 11, color: QalamColors.teal.withOpacity(0.7))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyBlock(int hour) {
    return Container(
      width: 120,
      height: 90,
      margin: const EdgeInsets.only(left: 10),
      decoration: BoxDecoration(
        color: QalamColors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: QalamColors.teal.withOpacity(0.2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_circle_outline, color: QalamColors.teal.withOpacity(0.5)),
          const SizedBox(height: 5),
          Text(formatHour(hour), style: TextStyle(color: QalamColors.teal.withOpacity(0.5), fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}