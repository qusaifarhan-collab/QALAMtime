import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/course_model.dart';
import '../models/lecture_model.dart';
import 'admin_questions_screen.dart';

class AdminLecturesScreen extends StatefulWidget {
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

  Future<void> _loadLectures() async {
    setState(() => _isLoading = true);
    try {
      final data = await _dbService.getLectures(widget.course.id!);
      setState(() => _lectures = data);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showAddDialog() {
    _titleController.clear();
    _orderController.text = (_lectures.length + 1).toString();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFE9E5D9),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(
          'إضافة محاضرة في: ${widget.course.name}',
          style: const TextStyle(color: Color(0xFF145A5C), fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              style: const TextStyle(color: Color(0xFF145A5C)),
              decoration: InputDecoration(
                labelText: 'عنوان المحاضرة (مثل: Lecture 1 - Bone)',
                labelStyle: TextStyle(color: const Color(0xFF145A5C).withOpacity(0.7)),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0xFF145A5C)),
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0xFF145A5C), width: 2),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _orderController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Color(0xFF145A5C)),
              decoration: InputDecoration(
                labelText: 'رقم / ترتيب المحاضرة',
                labelStyle: TextStyle(color: const Color(0xFF145A5C).withOpacity(0.7)),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0xFF145A5C)),
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0xFF145A5C), width: 2),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF145A5C),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              if (_titleController.text.isNotEmpty) {
                Navigator.pop(context);
                setState(() => _isLoading = true);

                final newLecture = Lecture(
                  courseId: widget.course.id!,
                  title: _titleController.text.trim(),
                  orderNumber: int.tryParse(_orderController.text) ?? 1,
                );

                await _dbService.addLecture(newLecture);
                _loadLectures();
              }
            },
            child: const Text('حفظ', style: TextStyle(color: Color(0xFFE9E5D9), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF145A5C),
      appBar: AppBar(
        title: Text('محاضرات: ${widget.course.name}', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFFE9E5D9),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        label: const Text('إضافة محاضرة', style: TextStyle(fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.video_library),
        backgroundColor: const Color(0xFFDCCDB7),
        foregroundColor: const Color(0xFF145A5C),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFDCCDB7)))
          : _lectures.isEmpty
          ? const Center(
        child: Text('لا توجد محاضرات لهذه المادة حتى الآن.', style: TextStyle(fontSize: 18, color: Color(0xFFE9E5D9))),
      )
          : ListView.builder(
        itemCount: _lectures.length,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final lecture = _lectures[index];
          return Card(
            color: const Color(0xFFE9E5D9),
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              leading: CircleAvatar(
                backgroundColor: const Color(0xFF145A5C),
                child: Text(
                  '${lecture.orderNumber}',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE9E5D9)),
                ),
              ),
              title: Text(lecture.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF145A5C))),
              trailing: const Icon(Icons.arrow_forward_ios, color: Color(0xFF145A5C), size: 18),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    // التعديل هنا: نرسل المحاضرة كاملة وليس اسمها فقط
                    builder: (context) => AdminQuestionsScreen(lecture: lecture),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}