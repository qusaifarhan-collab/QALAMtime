import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/batch_model.dart';
import '../models/course_model.dart';
import 'admin_lectures_screen.dart';

class AdminCoursesScreen extends StatefulWidget {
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

  Future<void> _loadCourses() async {
    setState(() => _isLoading = true);
    try {
      final data = await _dbService.getCourses(widget.batch.id!);
      setState(() => _courses = data);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showAddDialog() {
    _nameController.clear();
    _descController.clear();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFE9E5D9), // كريمي
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(
          'إضافة مادة لـ ${widget.batch.name}',
          style: const TextStyle(color: Color(0xFF145A5C), fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              style: const TextStyle(color: Color(0xFF145A5C)),
              decoration: InputDecoration(
                labelText: 'اسم المادة (مثل: Anatomy)',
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
              controller: _descController,
              style: const TextStyle(color: Color(0xFF145A5C)),
              decoration: InputDecoration(
                labelText: 'وصف بسيط للمادة (اختياري)',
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
              if (_nameController.text.isNotEmpty) {
                Navigator.pop(context);
                setState(() => _isLoading = true);

                final newCourse = Course(
                  batchId: widget.batch.id!,
                  name: _nameController.text.trim(),
                  description: _descController.text.trim(),
                );

                await _dbService.addCourse(newCourse);
                _loadCourses();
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
        title: Text('مواد: ${widget.batch.name}', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFFE9E5D9),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        label: const Text('إضافة مادة', style: TextStyle(fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.book),
        backgroundColor: const Color(0xFFDCCDB7),
        foregroundColor: const Color(0xFF145A5C),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFDCCDB7)))
          : _courses.isEmpty
          ? const Center(
        child: Text('لا توجد مواد لهذه الدفعة حتى الآن.', style: TextStyle(fontSize: 18, color: Color(0xFFE9E5D9))),
      )
          : ListView.builder(
        itemCount: _courses.length,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final course = _courses[index];
          return Card(
            color: const Color(0xFFE9E5D9),
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF145A5C).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.menu_book_outlined, color: Color(0xFF145A5C), size: 28),
              ),
              title: Text(course.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF145A5C))),
              subtitle: Text(course.description ?? 'بدون وصف', style: TextStyle(color: const Color(0xFF145A5C).withOpacity(0.7))),
              trailing: const Icon(Icons.arrow_forward_ios, color: Color(0xFF145A5C), size: 18),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AdminLecturesScreen(course: course),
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