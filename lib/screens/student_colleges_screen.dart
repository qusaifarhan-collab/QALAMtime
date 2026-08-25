import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/institution_model.dart';
import '../models/college_model.dart';
// سنفعل رابط شاشة الدفعات لاحقاً لتجنب الأخطاء
import 'student_batches_screen.dart';

class StudentCollegesScreen extends StatefulWidget {
  final Institution institution;

  const StudentCollegesScreen({Key? key, required this.institution}) : super(key: key);

  @override
  State<StudentCollegesScreen> createState() => _StudentCollegesScreenState();
}

class _StudentCollegesScreenState extends State<StudentCollegesScreen> {
  final DatabaseService _dbService = DatabaseService();

  List<College> _colleges = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadColleges();
  }

  Future<void> _loadColleges() async {
    try {
      // جلب الكليات التابعة للجامعة التي اختارها الطالب
      final data = await _dbService.getColleges(widget.institution.id!);
      setState(() => _colleges = data);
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
        title: Text('كليات: ${widget.institution.name}'),
        backgroundColor: Colors.teal, // اللون الخاص بالطالب
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: Container(
        color: Colors.grey[100],
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.teal))
            : _colleges.isEmpty
            ? const Center(
          child: Text(
            'لا توجد كليات مسجلة حالياً.',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
        )
            : ListView.builder(
          itemCount: _colleges.length,
          padding: const EdgeInsets.all(12),
          itemBuilder: (context, index) {
            final college = _colleges[index];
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
                  child: const Icon(Icons.domain, color: Colors.teal, size: 28),
                ),
                title: Text(
                  college.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, color: Colors.teal, size: 20),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => StudentBatchesScreen(college: college),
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