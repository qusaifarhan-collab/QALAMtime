import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/institution_model.dart';
import '../models/college_model.dart';
import 'admin_specializations_screen.dart';
import 'admin_batches_screen.dart';

class AdminCollegesScreen extends StatefulWidget {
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

  Future<void> _loadColleges() async {
    setState(() => _isLoading = true);
    try {
      final data = await _dbService.getColleges(widget.institution.id!);
      setState(() => _colleges = data);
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
          'إضافة كلية في ${widget.institution.name}',
          style: const TextStyle(color: Color(0xFF145A5C), fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: _nameController,
          style: const TextStyle(color: Color(0xFF145A5C)),
          decoration: InputDecoration(
            labelText: 'اسم الكلية / القسم (مثل: الطب البشري)',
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

                final newCollege = College(
                  institutionId: widget.institution.id!,
                  name: _nameController.text.trim(),
                );

                await _dbService.addCollege(newCollege);
                _loadColleges();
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
        title: Text('كليات: ${widget.institution.name}', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFFE9E5D9),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        label: const Text('إضافة كلية', style: TextStyle(fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.add_business),
        backgroundColor: const Color(0xFFDCCDB7), // رملي
        foregroundColor: const Color(0xFF145A5C), // زيتي
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFDCCDB7)))
          : _colleges.isEmpty
          ? Center(
        child: Text(
          'لا توجد كليات في ${widget.institution.name} حتى الآن.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, color: Color(0xFFE9E5D9)),
        ),
      )
          : ListView.builder(
        itemCount: _colleges.length,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final college = _colleges[index];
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
                child: const Icon(Icons.business, color: Color(0xFF145A5C), size: 28),
              ),
              title: Text(
                college.name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF145A5C)),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, color: Color(0xFF145A5C), size: 18),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AdminSpecializationsScreen(college: college),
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