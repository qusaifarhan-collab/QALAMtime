import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/institution_model.dart';
import '../models/college_model.dart';
// سنستدعي شاشة الدفعات لاحقاً
import 'admin_batches_screen.dart';

class AdminCollegesScreen extends StatefulWidget {
  // هذه الشاشة تستقبل المؤسسة التي تم الضغط عليها من الشاشة السابقة
  final Institution institution;

  const AdminCollegesScreen({Key? key, required this.institution}) : super(key: key);

  @override
  State<AdminCollegesScreen> createState() => _AdminCollegesScreenState();
}

class _AdminCollegesScreenState extends State<AdminCollegesScreen> {
  final DatabaseService _dbService = DatabaseService();
  final TextEditingController _nameController = TextEditingController();

  List<College> _colleges = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadColleges();
  }

  // نجلب الكليات التابعة لهذه المؤسسة فقط عبر الـ ID الخاص بها
  Future<void> _loadColleges() async {
    setState(() => _isLoading = true);
    try {
      final data = await _dbService.getColleges(widget.institution.id!);
      setState(() => _colleges = data);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showAddDialog() {
    _nameController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('إضافة كلية في ${widget.institution.name}'),
        content: TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'اسم الكلية / القسم (مثل: كلية الطب)',
            border: OutlineInputBorder(),
          ),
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

                final newCollege = College(
                  institutionId: widget.institution.id!, // ربط الكلية بالجامعة
                  name: _nameController.text.trim(),
                );

                await _dbService.addCollege(newCollege);
                _loadColleges();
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
        title: Text('كليات: ${widget.institution.name}'), // عنوان ديناميكي
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        label: const Text('إضافة كلية'),
        icon: const Icon(Icons.add_business),
        backgroundColor: Colors.blue,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _colleges.isEmpty
          ? const Center(child: Text('لا توجد كليات حتى الآن.', style: TextStyle(fontSize: 18, color: Colors.grey)))
          : ListView.builder(
        itemCount: _colleges.length,
        padding: const EdgeInsets.all(8),
        itemBuilder: (context, index) {
          final college = _colleges[index];
          return Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              leading: const Icon(Icons.business, color: Colors.blue, size: 30),
              title: Text(college.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.blue),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AdminBatchesScreen(college: college),
                    ),
                  );
                },
                // الخطوة القادمة: الانتقال لشاشة الدفعات
            ),
          );
        },
      ),
    );
  }
}