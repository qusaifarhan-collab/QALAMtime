import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/institution_model.dart';
// تم تفعيل استيراد شاشة الكليات
import 'student_colleges_screen.dart';

class StudentInstitutionsScreen extends StatefulWidget {
  const StudentInstitutionsScreen({Key? key}) : super(key: key);

  @override
  State<StudentInstitutionsScreen> createState() => _StudentInstitutionsScreenState();
}

class _StudentInstitutionsScreenState extends State<StudentInstitutionsScreen> {
  final DatabaseService _dbService = DatabaseService();

  List<Institution> _institutions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInstitutions();
  }

  Future<void> _loadInstitutions() async {
    try {
      final data = await _dbService.getInstitutions();
      setState(() => _institutions = data);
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
        title: const Text('اختر مؤسستك التعليمية'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: Container(
        color: Colors.grey[100],
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.teal))
            : _institutions.isEmpty
            ? const Center(
          child: Text(
            'لا توجد مؤسسات متاحة حالياً.',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
        )
            : Padding(
          padding: const EdgeInsets.all(12.0),
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.9,
            ),
            itemCount: _institutions.length,
            itemBuilder: (context, index) {
              final inst = _institutions[index];
              return InkWell(
                onTap: () {
                  // تم تفعيل الانتقال إلى شاشة الكليات بنجاح!
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => StudentCollegesScreen(institution: inst),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(15),
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.teal.withOpacity(0.1),
                        child: Icon(
                          inst.type == 'university' ? Icons.account_balance : Icons.school,
                          size: 40,
                          color: Colors.teal,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(
                          inst.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}