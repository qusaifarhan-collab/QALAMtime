import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'chat_widget.dart';
import 'auth_screen.dart';
import 'create_room_screen.dart';
// 💡 استدعاء الشاشة الجديدة وملف الألوان
import 'screens/admin_bulk_import_screen.dart';
import '../theme/qalam_colors.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _tasksStream = Supabase.instance.client
      .from('study_tasks')
      .stream(primaryKey: ['id'])
      .order('task_date', ascending: true)
      .order('start_time', ascending: true);

  final List<String> _medicalSubjects = [
    'USMLE UWorld Block',
    'Cardiovascular System (CVS)',
    'Ophthalmology Lecture',
    'Pathoma Video Review',
    'Anki Flashcards',
    'Internal Medicine',
    'Pediatrics',
    'Surgery Revision',
  ];

  String _qusayName = '👨‍⚕️ د. قصي';
  String _lamiaName = '👩‍⚕️ د. لمياء';

  // دالة تكرار المهام للأسبوع القادم
  Future<void> _duplicateScheduleForNextWeek(List<Map<String, dynamic>> currentTasks) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: Color(0xFF1F497D))),
    );

    try {
      for (var task in currentTasks) {
        DateTime oldDate = DateTime.parse(task['task_date']);
        DateTime nextWeekDate = oldDate.add(const Duration(days: 7));
        String newDateStr = "${nextWeekDate.year}-${nextWeekDate.month.toString().padLeft(2, '0')}-${nextWeekDate.day.toString().padLeft(2, '0')}";

        await Supabase.instance.client.from('study_tasks').insert({
          'task_name': task['task_name'],
          'task_date': newDateStr,
          'start_time': task['start_time'],
          'end_time': task['end_time'],
          'group_name': task['group_name'],
          'is_completed': false,
        });
      }

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تكرار جدول هذا الأسبوع للأسبوع القادم بنجاح'), backgroundColor: Colors.green),
      );
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء التكرار: $e'), backgroundColor: Colors.red),
      );
    }
  }

  // نافذة تعديل المهمة
  void _showEditTaskDialog(Map<String, dynamic> task) {
    final _taskNameController = TextEditingController(text: task['task_name']);
    String _selectedGroup = task['group_name'] ?? 'B';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                title: const Text('✏️ تعديل المهمة', style: TextStyle(color: Color(0xFF1F497D), fontWeight: FontWeight.bold)),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: _taskNameController,
                        decoration: const InputDecoration(labelText: 'اسم المحاضرة أو المهمة', prefixIcon: Icon(Icons.edit)),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: _selectedGroup,
                        decoration: const InputDecoration(labelText: 'إسناد المهمة إلى:'),
                        items: [
                          DropdownMenuItem(value: 'B', child: Text(_qusayName)),
                          DropdownMenuItem(value: 'A', child: Text(_lamiaName)),
                        ],
                        onChanged: (value) => _selectedGroup = value!,
                      ),
                      const SizedBox(height: 10),
                      const Text('ملاحظة: لتغيير الوقت أو التاريخ، يرجى حذف المهمة وإضافتها من جديد لضمان دقة المؤقت.', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1F497D)),
                    onPressed: () async {
                      if (_taskNameController.text.isNotEmpty) {
                        try {
                          await Supabase.instance.client.from('study_tasks').update({
                            'task_name': _taskNameController.text,
                            'group_name': _selectedGroup,
                          }).eq('id', task['id']);
                          Navigator.pop(context);
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text('خطأ أثناء التعديل: $e')));
                        }
                      }
                    },
                    child: const Text('حفظ التعديلات', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // نافذة إضافة مهمة جديدة
  void _showAddTaskDialog() {
    final _taskNameController = TextEditingController();
    DateTime? _selectedDate;
    TimeOfDay? _startTime;
    TimeOfDay? _endTime;
    String _selectedGroup = 'B';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                title: const Text('➕ إضافة مهمة جديدة للجدول', style: TextStyle(color: Color(0xFF1F497D), fontWeight: FontWeight.bold)),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Autocomplete<String>(
                        optionsBuilder: (TextEditingValue textEditingValue) {
                          if (textEditingValue.text.isEmpty) return const Iterable<String>.empty();
                          return _medicalSubjects.where((String option) => option.toLowerCase().contains(textEditingValue.text.toLowerCase()));
                        },
                        onSelected: (String selection) => _taskNameController.text = selection,
                        fieldViewBuilder: (context, textController, focusNode, onFieldSubmitted) {
                          if (_taskNameController.text.isNotEmpty && textController.text.isEmpty) {
                            textController.text = _taskNameController.text;
                          }
                          textController.addListener(() => _taskNameController.text = textController.text);
                          return TextField(
                            controller: textController,
                            focusNode: focusNode,
                            decoration: const InputDecoration(labelText: 'اسم المحاضرة أو المهمة', prefixIcon: Icon(Icons.menu_book)),
                          );
                        },
                      ),
                      const SizedBox(height: 15),
                      ListTile(
                        leading: const Icon(Icons.calendar_today, color: Color(0xFF1F497D)),
                        title: Text(_selectedDate == null ? 'اختر التاريخ' : '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}'),
                        trailing: const Icon(Icons.arrow_drop_down),
                        onTap: () async {
                          final picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2026), lastDate: DateTime(2030));
                          if (picked != null) setDialogState(() => _selectedDate = picked);
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.access_time, color: Colors.green),
                        title: Text(_startTime == null ? 'وقت البدء' : _startTime!.format(context)),
                        trailing: const Icon(Icons.arrow_drop_down),
                        onTap: () async {
                          final picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                          if (picked != null) setDialogState(() => _startTime = picked);
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.access_time, color: Colors.red),
                        title: Text(_endTime == null ? 'وقت الانتهاء' : _endTime!.format(context)),
                        trailing: const Icon(Icons.arrow_drop_down),
                        onTap: () async {
                          final picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                          if (picked != null) setDialogState(() => _endTime = picked);
                        },
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: _selectedGroup,
                        decoration: const InputDecoration(labelText: 'إسناد المهمة إلى:'),
                        items: [
                          DropdownMenuItem(value: 'B', child: Text(_qusayName)),
                          DropdownMenuItem(value: 'A', child: Text(_lamiaName)),
                        ],
                        onChanged: (value) => _selectedGroup = value!,
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1F497D)),
                    onPressed: () async {
                      if (_taskNameController.text.isNotEmpty && _selectedDate != null && _startTime != null && _endTime != null) {
                        try {
                          final dateStr = "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}";
                          final startStr = "${_startTime!.hour.toString().padLeft(2, '0')}:${_startTime!.minute.toString().padLeft(2, '0')}:00";
                          final endStr = "${_endTime!.hour.toString().padLeft(2, '0')}:${_endTime!.minute.toString().padLeft(2, '0')}:00";

                          await Supabase.instance.client.from('study_tasks').insert({
                            'task_name': _taskNameController.text,
                            'task_date': dateStr,
                            'start_time': startStr,
                            'end_time': endStr,
                            'group_name': _selectedGroup,
                            'is_completed': false,
                          });
                          Navigator.pop(context);
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(backgroundColor: Colors.red, content: Text('خطأ أثناء حفظ الجدول: $e')),
                          );
                        }
                      }
                    },
                    child: const Text('حفظ في الجدول', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showSettingsDialog() {
    final _nameController = TextEditingController(text: Supabase.instance.client.auth.currentUser?.email == 'lamia@example.com' ? _lamiaName : _qusayName);
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Row(
            children: [Icon(Icons.settings, color: Color(0xFF1F497D)), SizedBox(width: 8), Text('إعدادات الملف الشخصي')],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(radius: 40, backgroundColor: Color(0xFF1F497D), child: Icon(Icons.person, size: 40, color: Colors.white)),
              const SizedBox(height: 16),
              TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'الاسم المستعار في المنصة')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1F497D)),
              onPressed: () {
                setState(() {
                  if (Supabase.instance.client.auth.currentUser?.email == 'lamia@example.com') {
                    _lamiaName = _nameController.text;
                  } else {
                    _qusayName = _nameController.text;
                  }
                });
                Navigator.pop(context);
              },
              child: const Text('حفظ التغييرات', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = Supabase.instance.client.auth.currentUser;
    final displayName = (currentUser?.email == 'lamia@example.com') ? _lamiaName : _qusayName;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('QALAM-Q', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          backgroundColor: const Color(0xFF1F497D),
          centerTitle: true,
          leading: PopupMenuButton<String>(
            icon: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(displayName.runes.first == 55357 ? '👤' : displayName.substring(0, 1), style: const TextStyle(color: Color(0xFF1F497D), fontWeight: FontWeight.bold)),
            ),
            onSelected: (value) async {
              if (value == 'settings') {
                _showSettingsDialog();
              } else if (value == 'logout') {
                await Supabase.instance.client.auth.signOut();
                if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
              }
            },
            itemBuilder: (BuildContext context) => [
              PopupMenuItem(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(displayName, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                    Text(currentUser?.email ?? '', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    const Divider(),
                  ],
                ),
              ),
              const PopupMenuItem(value: 'settings', child: Row(children: [Icon(Icons.settings, color: Colors.grey), SizedBox(width: 8), Text('إعدادات الحساب')])),
              const PopupMenuItem(value: 'logout', child: Row(children: [Icon(Icons.logout, color: Colors.red), SizedBox(width: 8), Text('تسجيل الخروج', style: TextStyle(color: Colors.red))])),
            ],
          ),
        ),

        floatingActionButton: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            FloatingActionButton.extended(
              heroTag: 'focus_btn',
              backgroundColor: const Color(0xFF1F497D),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CreateRoomScreen()),
                );
              },
              icon: const Icon(Icons.flash_on, color: Colors.white),
              label: const Text('إنشاء جلسة مشتركة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 16),
            FloatingActionButton.extended(
              heroTag: 'task_btn',
              backgroundColor: const Color(0xFF1F497D),
              onPressed: _showAddTaskDialog,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('إضافة للجدول', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,

        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 7,
                child: StreamBuilder<List<Map<String, dynamic>>>(
                  stream: _tasksStream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: Color(0xFF1F497D)));
                    if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('الجدول فارغ حالياً. ابدأ بجدولة أولى المحاضرات!', style: TextStyle(fontSize: 18)));

                    final allTasks = snapshot.data!;
                    final lamiaTasks = allTasks.where((t) => t['group_name'] == 'A').toList();
                    final qusayTasks = allTasks.where((t) => t['group_name'] == 'B').toList();

                    double calculateProgress(List<Map<String, dynamic>> tasks) {
                      if (tasks.isEmpty) return 0.0;
                      final completed = tasks.where((t) => t['is_completed'] == true).length;
                      return completed / tasks.length;
                    }

                    return SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 💡 الزر الجديد: الإدخال الجماعي للأسئلة
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: QalamColors.sand,
                                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              icon: const Icon(Icons.playlist_add, color: QalamColors.teal),
                              label: const Text('الإدخال الجماعي للأسئلة', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, fontSize: 16)),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const AdminBulkImportScreen()),
                                );
                              },
                            ),
                          ),
                          // زر التكرار الحالي
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF1F497D),
                                side: const BorderSide(color: Color(0xFF1F497D), width: 1.5),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              onPressed: () => _duplicateScheduleForNextWeek(allTasks),
                              icon: const Icon(Icons.copy_all),
                              label: const Text('تكرار جدول هذا الأسبوع للأسبوع القادم بنفس المواعيد', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            ),
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _buildDoctorCard(_lamiaName, lamiaTasks, calculateProgress(lamiaTasks))),
                              const SizedBox(width: 16),
                              Expanded(child: _buildDoctorCard(_qusayName, qusayTasks, calculateProgress(qusayTasks))),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(flex: 3, child: ChatWidget(currentUser: displayName)),
            ],
          ),
        ),
      ),
    );
  }

  // بطاقة الجدول مع التعديل والحذف
  Widget _buildDoctorCard(String title, List<Map<String, dynamic>> tasks, double progress) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1F497D))),
            const SizedBox(height: 8),
            Text('نسبة الإنجاز الفردي: ${(progress * 100).toStringAsFixed(0)}%', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
            const SizedBox(height: 4),
            LinearProgressIndicator(value: progress, backgroundColor: Colors.grey[300], color: Colors.green, minHeight: 10),
            const Divider(height: 24),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                final startTimeClean = task['start_time'].toString().substring(0, 5);
                final endTimeClean = task['end_time'].toString().substring(0, 5);

                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey[200]!)),
                  child: CheckboxListTile(
                    contentPadding: const EdgeInsets.only(right: 8, left: 0),
                    title: Text(task['task_name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    subtitle: Text('🗓️ ${task['task_date']}  |  ⏰ $startTimeClean - $endTimeClean', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                    value: task['is_completed'] ?? false,
                    activeColor: const Color(0xFF1F497D),
                    onChanged: (bool? value) async {
                      await Supabase.instance.client.from('study_tasks').update({'is_completed': value}).eq('id', task['id']);
                    },
                    secondary: PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, color: Colors.grey),
                      onSelected: (value) async {
                        if (value == 'delete') {
                          await Supabase.instance.client.from('study_tasks').delete().eq('id', task['id']);
                        } else if (value == 'edit') {
                          _showEditTaskDialog(task);
                        }
                      },
                      itemBuilder: (BuildContext context) => [
                        const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, color: Colors.blue, size: 20), SizedBox(width: 8), Text('تعديل')])),
                        const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, color: Colors.red, size: 20), SizedBox(width: 8), Text('حذف')])),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}