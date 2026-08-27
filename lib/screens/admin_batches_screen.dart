import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/college_model.dart';
import '../models/batch_model.dart';
import 'admin_courses_screen.dart';

class AdminBatchesScreen extends StatefulWidget {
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

  Future<void> _loadBatches() async {
    setState(() => _isLoading = true);
    try {
      final data = await _dbService.getBatches(widget.college.id!);
      setState(() => _batches = data);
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
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFE9E5D9), // كريمي
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(
          'إضافة دفعة في ${widget.college.name}',
          style: const TextStyle(color: Color(0xFF145A5C), fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: _nameController,
          style: const TextStyle(color: Color(0xFF145A5C)),
          decoration: InputDecoration(
            labelText: 'اسم الدفعة (مثل: المستوى الأول)',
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

                final newBatch = Batch(
                  collegeId: widget.college.id!,
                  name: _nameController.text.trim(),
                );

                await _dbService.addBatch(newBatch);
                _loadBatches();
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
      backgroundColor: const Color(0xFF145A5C), // الخلفية زيتي
      appBar: AppBar(
        title: Text('دفعات: ${widget.college.name}', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFFE9E5D9),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        label: const Text('إضافة دفعة', style: TextStyle(fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.group_add),
        backgroundColor: const Color(0xFFDCCDB7), // رملي
        foregroundColor: const Color(0xFF145A5C), // زيتي
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFDCCDB7)))
          : _batches.isEmpty
          ? const Center(
        child: Text(
          'لا توجد دفعات أو مستويات حتى الآن.',
          style: TextStyle(fontSize: 18, color: Color(0xFFE9E5D9)),
        ),
      )
          : ListView.builder(
        itemCount: _batches.length,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final batch = _batches[index];
          return Card(
            color: const Color(0xFFE9E5D9), // كريمي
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
                child: const Icon(Icons.people_alt, color: Color(0xFF145A5C), size: 28),
              ),
              title: Text(
                batch.name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF145A5C)),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, color: Color(0xFF145A5C), size: 18),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AdminCoursesScreen(batch: batch),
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