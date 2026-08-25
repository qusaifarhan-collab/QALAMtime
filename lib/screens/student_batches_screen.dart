import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/college_model.dart';
import '../models/batch_model.dart';
// سنستدعي شاشة المواد للطالب لاحقاً
import 'student_courses_screen.dart';

class StudentBatchesScreen extends StatefulWidget {
  final College college;

  const StudentBatchesScreen({Key? key, required this.college}) : super(key: key);

  @override
  State<StudentBatchesScreen> createState() => _StudentBatchesScreenState();
}

class _StudentBatchesScreenState extends State<StudentBatchesScreen> {
  final DatabaseService _dbService = DatabaseService();

  List<Batch> _batches = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBatches();
  }

  Future<void> _loadBatches() async {
    try {
      final data = await _dbService.getBatches(widget.college.id!);
      setState(() => _batches = data);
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
        title: Text('دفعات: ${widget.college.name}'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: Container(
        color: Colors.grey[100],
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.teal))
            : _batches.isEmpty
            ? const Center(
          child: Text(
            'لا توجد دفعات مسجلة لهذه الكلية حالياً.',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
        )
            : ListView.builder(
          itemCount: _batches.length,
          padding: const EdgeInsets.all(12),
          itemBuilder: (context, index) {
            final batch = _batches[index];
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
                  child: const Icon(Icons.people_alt, color: Colors.teal, size: 28),
                ),
                title: Text(
                  batch.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, color: Colors.teal, size: 20),
                onTap: () {
                  // الخطوة القادمة: الانتقال لشاشة المواد الخاصة بهذه الدفعة
                  /*
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => StudentCoursesScreen(batch: batch),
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