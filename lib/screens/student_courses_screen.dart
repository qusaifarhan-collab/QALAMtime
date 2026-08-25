import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/batch_model.dart';
import '../models/course_model.dart';
// استدعاء شاشة المحاضرات التي أنشأناها قبل قليل
import 'student_lectures_screen.dart';

class StudentCoursesScreen extends StatefulWidget {
  final Batch batch;

  const StudentCoursesScreen({Key? key, required this.batch}) : super(key: key);

  @override
  State<StudentCoursesScreen> createState() => _StudentCoursesScreenState();
}

class _StudentCoursesScreenState extends State<StudentCoursesScreen> {
  final DatabaseService _dbService = DatabaseService();

  List<Course> _courses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  // جلب المواد الخاصة بالدفعة المحددة فقط
  Future<void> _loadCourses() async {
    try {
      final data = await _dbService.getCourses(widget.batch.id!);
      setState(() => _courses = data);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('مواد: ${widget.batch.name}'),
        backgroundColor: Colors.teal, // اللون المخصص لواجهة الطالب
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: Container(
        color: Colors.grey[100],
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.teal))
            : _courses.isEmpty
            ? const Center(
          child: Text(
            'لا توجد مواد مسجلة لهذه الدفعة حالياً.',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
        )
            : ListView.builder(
          itemCount: _courses.length,
          padding: const EdgeInsets.all(12),
          itemBuilder: (context, index) {
            final course = _courses[index];
            return Card(
              elevation: 3,
              margin: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.teal.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.menu_book, color: Colors.teal, size: 28),
                ),
                title: Text(
                  course.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                ),
                subtitle: Text(course.description ?? 'لا يوجد وصف'),
                trailing: const Icon(Icons.arrow_forward_ios, color: Colors.teal, size: 20),
                onTap: () {
                  // الانتقال إلى شاشة المحاضرات
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => StudentLecturesScreen(course: course),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}