import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/college_model.dart';
import '../models/batch_model.dart';
// سنستدعي شاشة المواد لاحقاً
import 'admin_courses_screen.dart';

class AdminBatchesScreen extends StatefulWidget {
  // هذه الشاشة تستقبل الكلية التي تم الضغط عليها من الشاشة السابقة
  final College college;

  const AdminBatchesScreen({Key? key, required this.college}) : super(key: key);

  @override
  State<AdminBatchesScreen> createState() => _AdminBatchesScreenState();
}

class _AdminBatchesScreenState extends State<AdminBatchesScreen> {
  final DatabaseService _dbService = DatabaseService();
  final TextEditingController _nameController = TextEditingController();

  List<Batch> _batches = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBatches();
  }

  // نجلب الدفعات التابعة لهذه الكلية فقط
  Future<void> _loadBatches() async {
    setState(() => _isLoading = true);
    try {
      final data = await _dbService.getBatches(widget.college.id!);
      setState(() => _batches = data);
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
        title: Text('إضافة دفعة في ${widget.college.name}'),
        content: TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'اسم الدفعة (مثل: الدفعة 40 أو المستوى الأول)',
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

                final newBatch = Batch(
                  collegeId: widget.college.id!, // ربط الدفعة بالكلية
                  name: _nameController.text.trim(),
                );

                await _dbService.addBatch(newBatch);
                _loadBatches();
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
        title: Text('دفعات: ${widget.college.name}'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        label: const Text('إضافة دفعة'),
        icon: const Icon(Icons.group_add),
        backgroundColor: Colors.blue,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _batches.isEmpty
          ? const Center(child: Text('لا توجد دفعات أو مستويات حتى الآن.', style: TextStyle(fontSize: 18, color: Colors.grey)))
          : ListView.builder(
        itemCount: _batches.length,
        padding: const EdgeInsets.all(8),
        itemBuilder: (context, index) {
          final batch = _batches[index];
          return Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              leading: const Icon(Icons.people_alt, color: Colors.blue, size: 30),
              title: Text(batch.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.blue),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AdminCoursesScreen(batch: batch),
                    ),
                  );
                },
                // الخطوة القادمة: الانتقال لشاشة المواد
            ),
          );
        },
      ),
    );
  }
}