import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/course_model.dart';
import '../models/lecture_model.dart';
// سنستدعي شاشة الأسئلة لاحقاً
import 'admin_questions_screen.dart';

class AdminLecturesScreen extends StatefulWidget {
  // هذه الشاشة تستقبل المادة التي تم الضغط عليها من الشاشة السابقة
  final Course course;

  const AdminLecturesScreen({Key? key, required this.course}) : super(key: key);

  @override
  State<AdminLecturesScreen> createState() => _AdminLecturesScreenState();
}

class _AdminLecturesScreenState extends State<AdminLecturesScreen> {
  final DatabaseService _dbService = DatabaseService();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _orderController = TextEditingController();

  List<Lecture> _lectures = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLectures();
  }

  // نجلب المحاضرات التابعة لهذه المادة فقط
  Future<void> _loadLectures() async {
    setState(() => _isLoading = true);
    try {
      final data = await _dbService.getLectures(widget.course.id!);
      setState(() => _lectures = data);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showAddDialog() {
    _titleController.clear();
    // نقترح رقماً تلقائياً للمحاضرة بناءً على عدد المحاضرات الحالي
    _orderController.text = (_lectures.length + 1).toString();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('إضافة محاضرة في: ${widget.course.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'عنوان المحاضرة (مثل: Lecture 1 - Bone)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _orderController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'رقم / ترتيب المحاضرة',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            onPressed: () async {
              if (_titleController.text.isNotEmpty) {
                Navigator.pop(context);
                setState(() => _isLoading = true);

                final newLecture = Lecture(
                  courseId: widget.course.id!, // ربط المحاضرة بالمادة
                  title: _titleController.text.trim(),
                  orderNumber: int.tryParse(_orderController.text) ?? 1,
                );

                await _dbService.addLecture(newLecture);
                _loadLectures();
              }
            },
            child: const Text('حفظ', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('محاضرات: ${widget.course.name}'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        label: const Text('إضافة محاضرة'),
        icon: const Icon(Icons.video_library),
        backgroundColor: Colors.blue,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _lectures.isEmpty
          ? const Center(child: Text('لا توجد محاضرات لهذه المادة حتى الآن.', style: TextStyle(fontSize: 18, color: Colors.grey)))
          : ListView.builder(
        itemCount: _lectures.length,
        padding: const EdgeInsets.all(8),
        itemBuilder: (context, index) {
          final lecture = _lectures[index];
          return Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.blue.shade100,
                child: Text(
                  '${lecture.orderNumber}',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                ),
              ),
              title: Text(lecture.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.blue),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AdminQuestionsScreen(lectureTitle: lecture.title),
                    ),
                  );
                },
                // الخطوة القادمة: الانتقال لشاشة بنك الأسئلة الخاصة بهذه المحاضرة!
            ),
          );
        },
      ),
    );
  }
}