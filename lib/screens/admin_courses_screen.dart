import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/batch_model.dart';
import '../models/course_model.dart';
// سنستدعي شاشة المحاضرات لاحقاً
import 'admin_lectures_screen.dart';

class AdminCoursesScreen extends StatefulWidget {
  // هذه الشاشة تستقبل الدفعة التي تم الضغط عليها من الشاشة السابقة
  final Batch batch;

  const AdminCoursesScreen({Key? key, required this.batch}) : super(key: key);

  @override
  State<AdminCoursesScreen> createState() => _AdminCoursesScreenState();
}

class _AdminCoursesScreenState extends State<AdminCoursesScreen> {
  final DatabaseService _dbService = DatabaseService();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  List<Course> _courses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  // نجلب المواد التابعة لهذه الدفعة فقط
  Future<void> _loadCourses() async {
    setState(() => _isLoading = true);
    try {
      final data = await _dbService.getCourses(widget.batch.id!);
      setState(() => _courses = data);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showAddDialog() {
    _nameController.clear();
    _descController.clear();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('إضافة مادة لـ ${widget.batch.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'اسم المادة (مثل: Anatomy)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(
                labelText: 'وصف بسيط للمادة (اختياري)',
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
              if (_nameController.text.isNotEmpty) {
                Navigator.pop(context);
                setState(() => _isLoading = true);

                final newCourse = Course(
                  batchId: widget.batch.id!, // ربط المادة بالدفعة
                  name: _nameController.text.trim(),
                  description: _descController.text.trim(),
                );

                await _dbService.addCourse(newCourse);
                _loadCourses();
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
        title: Text('مواد: ${widget.batch.name}'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        label: const Text('إضافة مادة'),
        icon: const Icon(Icons.book),
        backgroundColor: Colors.blue,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _courses.isEmpty
          ? const Center(child: Text('لا توجد مواد لهذه الدفعة حتى الآن.', style: TextStyle(fontSize: 18, color: Colors.grey)))
          : ListView.builder(
        itemCount: _courses.length,
        padding: const EdgeInsets.all(8),
        itemBuilder: (context, index) {
          final course = _courses[index];
          return Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              leading: const Icon(Icons.menu_book_outlined, color: Colors.blue, size: 30),
              title: Text(course.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              subtitle: Text(course.description ?? 'بدون وصف'),
              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.blue),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AdminLecturesScreen(course: course),
                    ),
                  );
                },
                // الخطوة القادمة: الانتقال لشاشة المحاضرات
            ),
          );
        },
      ),
    );
  }
}