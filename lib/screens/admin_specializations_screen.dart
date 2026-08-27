import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/college_model.dart';
// يجب أن تنشئ ملف SpecializationModel بنفس طريقة بقية النماذج
import '../models/specialization_model.dart';
import 'admin_batches_screen.dart';

class AdminSpecializationsScreen extends StatefulWidget {
  final College college;

  const AdminSpecializationsScreen({Key? key, required this.college}) : super(key: key);

  @override
  State<AdminSpecializationsScreen> createState() => _AdminSpecializationsScreenState();
}

class _AdminSpecializationsScreenState extends State<AdminSpecializationsScreen> {
  final DatabaseService _dbService = DatabaseService();
  final TextEditingController _nameController = TextEditingController();

  List<Specialization> _specializations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSpecializations();
  }

  Future<void> _loadSpecializations() async {
    setState(() => _isLoading = true);
    try {
      final data = await _dbService.getSpecializations(widget.college.id!);
      setState(() => _specializations = data);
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
          'إضافة تخصص في ${widget.college.name}',
          style: const TextStyle(color: Color(0xFF145A5C), fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: _nameController,
          style: const TextStyle(color: Color(0xFF145A5C)),
          decoration: InputDecoration(
            labelText: 'اسم التخصص (مثل: طب بشري)',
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

                final newSpec = Specialization(
                  collegeId: widget.college.id!,
                  name: _nameController.text.trim(),
                );

                await _dbService.addSpecialization(newSpec);
                _loadSpecializations();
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
        title: Text('تخصصات: ${widget.college.name}', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFFE9E5D9),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        label: const Text('إضافة تخصص', style: TextStyle(fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.medication), // أيقونة طبية كمثال
        backgroundColor: const Color(0xFFDCCDB7),
        foregroundColor: const Color(0xFF145A5C),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFDCCDB7)))
          : _specializations.isEmpty
          ? const Center(
        child: Text('لا توجد تخصصات لهذه الكلية حتى الآن.', style: TextStyle(fontSize: 18, color: Color(0xFFE9E5D9))),
      )
          : ListView.builder(
        itemCount: _specializations.length,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final spec = _specializations[index];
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
                child: const Icon(Icons.local_hospital, color: Color(0xFF145A5C), size: 28),
              ),
              title: Text(spec.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF145A5C))),
              trailing: const Icon(Icons.arrow_forward_ios, color: Color(0xFF145A5C), size: 18),
              onTap: () {
                // ملاحظة هامة: يجب تعديل شاشة الدفعات لتستقبل (Specialization) بدلاً من (College)
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AdminBatchesScreen(college: widget.college), // تم إبقاءها مؤقتاً لتجنب الأخطاء، لكن يجب تغييرها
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