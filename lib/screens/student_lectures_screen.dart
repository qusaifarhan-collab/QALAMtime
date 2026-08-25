import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/course_model.dart';
import '../models/lecture_model.dart';
// الشاشة القادمة هي شاشة الاختبار! سنقوم بتفعيلها لاحقاً
// import 'quiz_screen.dart';

class StudentLecturesScreen extends StatefulWidget {
  final Course course;

  const StudentLecturesScreen({Key? key, required this.course}) : super(key: key);

  @override
  State<StudentLecturesScreen> createState() => _StudentLecturesScreenState();
}

class _StudentLecturesScreenState extends State<StudentLecturesScreen> {
  final DatabaseService _dbService = DatabaseService();

  List<Lecture> _lectures = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLectures();
  }

  // هذه الدالة تجلب المحاضرات الخاصة بالمادة التي اختارها الطالب
  Future<void> _loadLectures() async {
    try {
      final data = await _dbService.getLectures(widget.course.id!);
      setState(() => _lectures = data);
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
        title: Text('محاضرات: ${widget.course.name}'),
        backgroundColor: Colors.teal, // اللون الموحد للطالب
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: Container(
        color: Colors.grey[100],
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.teal))
            : _lectures.isEmpty
            ? const Center(
          child: Text(
            'لم يتم إضافة محاضرات لهذه المادة بعد.',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
        )
            : ListView.builder(
          itemCount: _lectures.length,
          padding: const EdgeInsets.all(12),
          itemBuilder: (context, index) {
            final lecture = _lectures[index];
            return Card(
              elevation: 3,
              margin: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                leading: CircleAvatar(
                  radius: 25,
                  backgroundColor: Colors.teal.withOpacity(0.15),
                  child: Text(
                    '${lecture.orderNumber}', // رقم المحاضرة
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                      fontSize: 18,
                    ),
                  ),
                ),
                title: Text(
                  lecture.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                trailing: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.teal,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.play_arrow, color: Colors.white, size: 20),
                ),
                onTap: () {
                  // الخطوة القادمة والأخيرة: الانتقال لشاشة الاختبار (الأسئلة)
                  /*
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => QuizScreen(lecture: lecture),
                              ),
                            );
                            */
                },
              ),
            );
          },
        ),
      ),
    );
  }
}