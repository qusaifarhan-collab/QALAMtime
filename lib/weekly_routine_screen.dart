import 'package:flutter/material.dart';
import '../theme/qalam_colors.dart';

class WeeklyRoutineScreen extends StatefulWidget {
  final bool embedded;

  const WeeklyRoutineScreen({super.key, this.embedded = false});

  @override
  State<WeeklyRoutineScreen> createState() => _WeeklyRoutineScreenState();
}

class _WeeklyRoutineScreenState extends State<WeeklyRoutineScreen> {
  String selectedDay = 'السبت';
  final List<String> days = ['السبت', 'الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'];

  // 💡 تم تحويل النوع إلى dynamic لكي يقبل حالة الاكتمال (isCompleted) كـ true/false
  Map<String, List<Map<String, dynamic>>> routineData = {
    'فترة الصباح': [{'time': '5 ص', 'task': '', 'isCompleted': false}, {'time': '6 ص', 'task': '', 'isCompleted': false}, {'time': '7 ص', 'task': '', 'isCompleted': false}],
    'فترة الظهر': [{'time': '12 م', 'task': '', 'isCompleted': false}, {'time': '1 م', 'task': '', 'isCompleted': false}, {'time': '2 م', 'task': '', 'isCompleted': false}],
    'فترة العصر': [{'time': '3 م', 'task': '', 'isCompleted': false}, {'time': '4 م', 'task': '', 'isCompleted': false}, {'time': '5 م', 'task': '', 'isCompleted': false}],
    'فترة المغرب': [{'time': '6 م', 'task': '', 'isCompleted': false}, {'time': '7 م', 'task': '', 'isCompleted': false}, {'time': '8 م', 'task': '', 'isCompleted': false}],
    'فترة الليل': [{'time': '9 م', 'task': '', 'isCompleted': false}, {'time': '10 م', 'task': '', 'isCompleted': false}, {'time': '11 م', 'task': '', 'isCompleted': false}],
  };

  void _showEditDialog(String period, int index, {bool isNew = false}) {
    TextEditingController taskController = TextEditingController(text: isNew ? '' : routineData[period]![index]['task']);
    TextEditingController timeController = TextEditingController(text: isNew ? '' : routineData[period]![index]['time']);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: QalamColors.cream,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Text(isNew ? 'إضافة نشاط جديد' : 'تعديل النشاط', style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, fontSize: 18)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: taskController,
                decoration: const InputDecoration(labelText: 'اسم النشاط / المحاضرة', labelStyle: TextStyle(color: QalamColors.teal), focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: QalamColors.sand))),
                cursorColor: QalamColors.sand,
              ),
              const SizedBox(height: 15),
              TextField(
                controller: timeController,
                decoration: const InputDecoration(labelText: 'الوقت (مثال: 4:30 م)', labelStyle: TextStyle(color: QalamColors.teal), focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: QalamColors.sand))),
                cursorColor: QalamColors.sand,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(color: Colors.grey))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: QalamColors.teal, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              onPressed: () {
                setState(() {
                  if (isNew) {
                    routineData[period]!.add({'time': timeController.text, 'task': taskController.text, 'isCompleted': false});
                  } else {
                    routineData[period]![index] = {'time': timeController.text, 'task': taskController.text, 'isCompleted': false}; // تصفير الاكتمال عند التعديل
                  }
                });
                Navigator.pop(context);
              },
              child: const Text('حفظ', style: TextStyle(color: QalamColors.cream)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // 💡 حساب الإنجاز الحقيقي ديناميكياً
    int totalTasks = 0;
    int completedTasks = 0;

    for (var period in routineData.values) {
      for (var item in period) {
        if (item['task'] != null && item['task'].toString().trim().isNotEmpty) {
          totalTasks++;
          if (item['isCompleted'] == true) {
            completedTasks++;
          }
        }
      }
    }
    double progressValue = totalTasks == 0 ? 0.0 : (completedTasks / totalTasks);

    final body = SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          Row(
            children: [
              const Text('معدل إنجاز مهام اليوم:', style: TextStyle(color: Colors.white70, fontSize: 13)),
              const Spacer(),
              const Icon(Icons.check_circle, color: QalamColors.sand, size: 16),
              const SizedBox(width: 5),
              Text('$completedTasks من $totalTasks إنجاز', style: const TextStyle(color: QalamColors.sand, fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progressValue, // 💡 المؤشر الحقيقي
              minHeight: 8,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(QalamColors.sand),
            ),
          ),
          const SizedBox(height: 20),

          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: days.map((day) {
                bool isSelected = selectedDay == day;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: ChoiceChip(
                    label: Text(day),
                    selected: isSelected,
                    showCheckmark: false,
                    selectedColor: QalamColors.cream,
                    backgroundColor: QalamColors.teal,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isSelected ? QalamColors.cream : Colors.white70, width: 1.0)),
                    labelStyle: TextStyle(color: isSelected ? QalamColors.teal : Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                    onSelected: (selected) {
                      setState(() => selectedDay = day);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),

          // 💡 الترتيب المنطقي المطلوب (من الصباح إلى الليل)
          _buildTimeSection('فترة الصباح', Icons.wb_sunny_outlined),
          _buildTimeSection('فترة الظهر', Icons.wb_sunny),
          _buildTimeSection('فترة العصر', Icons.cloud_outlined),
          _buildTimeSection('فترة المغرب', Icons.nights_stay_outlined),
          _buildTimeSection('فترة الليل', Icons.bedtime_outlined),

          const SizedBox(height: 40),
        ],
      ),
    );

    if (widget.embedded) return body;

    return Scaffold(
      backgroundColor: QalamColors.teal,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('الروتين الأسبوعي', style: TextStyle(color: QalamColors.cream, fontWeight: FontWeight.bold)),
        centerTitle: false,
        actions: [
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.auto_awesome, color: QalamColors.sand),
            label: const Text('تقرير AI', style: TextStyle(color: QalamColors.sand, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: body,
    );
  }

  Widget _buildTimeSection(String title, IconData icon) {
    List<Map<String, dynamic>> tasks = routineData[title] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            children: [
              Icon(icon, color: QalamColors.sand, size: 20),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(color: QalamColors.cream, fontSize: 16, fontWeight: FontWeight.bold)),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.add_circle, color: QalamColors.sand, size: 22),
                onPressed: () => _showEditDialog(title, 0, isNew: true),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.2,
          ),
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            bool hasTask = tasks[index]['task'] != null && tasks[index]['task'].toString().isNotEmpty;
            bool isCompleted = tasks[index]['isCompleted'] ?? false;

            return Material(
              color: isCompleted ? Colors.green.shade100 : QalamColors.cream, // يتغير اللون عند الاكتمال
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  if (hasTask) {
                    // 💡 ضغطة عادية تضع علامة صح (إكمال المهمة)
                    setState(() {
                      tasks[index]['isCompleted'] = !isCompleted;
                    });
                  } else {
                    _showEditDialog(title, index);
                  }
                },
                onLongPress: () {
                  // 💡 ضغطة مطولة لتعديل النص
                  _showEditDialog(title, index);
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (isCompleted) const Icon(Icons.check_circle, color: Colors.green, size: 14),
                        if (isCompleted) const SizedBox(width: 4),
                        Text(
                          tasks[index]['time'] ?? '',
                          style: TextStyle(
                            color: QalamColors.teal,
                            fontWeight: FontWeight.bold,
                            decoration: isCompleted ? TextDecoration.lineThrough : TextDecoration.none, // خط مشطوب
                            fontSize: hasTask ? 11 : 13,
                          ),
                        ),
                      ],
                    ),
                    if (hasTask) const SizedBox(height: 2),
                    if (hasTask)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: Text(
                          tasks[index]['task'] ?? '',
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: QalamColors.teal,
                            decoration: isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                            fontSize: 10,
                          ),
                        ),
                      )
                    else if (!hasTask && (tasks[index]['time']?.isEmpty ?? true))
                      const Icon(Icons.add, color: QalamColors.teal, size: 18),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 15),
      ],
    );
  }
}