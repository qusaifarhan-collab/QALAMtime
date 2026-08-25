import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/institution_model.dart';
import 'admin_colleges_screen.dart';

class AdminInstitutionsScreen extends StatefulWidget {
  const AdminInstitutionsScreen({Key? key}) : super(key: key);

  @override
  State<AdminInstitutionsScreen> createState() => _AdminInstitutionsScreenState();
}

class _AdminInstitutionsScreenState extends State<AdminInstitutionsScreen> {
  final DatabaseService _dbService = DatabaseService();
  final TextEditingController _nameController = TextEditingController();

  List<Institution> _institutions = [];
  bool _isLoading = true;
  String _selectedType = 'university'; // القيمة الافتراضية

  @override
  void initState() {
    super.initState();
    _loadInstitutions();
  }

  Future<void> _loadInstitutions() async {
    setState(() => _isLoading = true);
    try {
      final data = await _dbService.getInstitutions();
      setState(() => _institutions = data);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showAddDialog() {
    // إعادة تعيين القيم عند فتح النافذة
    _nameController.clear();
    _selectedType = 'university';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('إضافة مؤسسة جديدة'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'الاسم (مثل: جامعة صنعاء)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  DropdownButtonFormField<String>(
                    value: _selectedType,
                    decoration: const InputDecoration(
                      labelText: 'نوع المؤسسة',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'university', child: Text('جامعة')),
                      DropdownMenuItem(value: 'high_school', child: Text('مدرسة ثانوية')),
                    ],
                    onChanged: (value) {
                      setStateDialog(() => _selectedType = value!);
                    },
                  ),
                ],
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
                      Navigator.pop(context); // إغلاق النافذة
                      setState(() => _isLoading = true);

                      final newInst = Institution(
                        name: _nameController.text.trim(),
                        type: _selectedType,
                      );

                      await _dbService.addInstitution(newInst);
                      _loadInstitutions(); // تحديث القائمة
                    }
                  },
                  child: const Text('حفظ', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          }
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة الجامعات والمدارس'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        label: const Text('إضافة مؤسسة'),
        icon: const Icon(Icons.account_balance),
        backgroundColor: Colors.blue,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _institutions.isEmpty
          ? const Center(child: Text('لا توجد مؤسسات حتى الآن.', style: TextStyle(fontSize: 18, color: Colors.grey)))
          : ListView.builder(
        itemCount: _institutions.length,
        padding: const EdgeInsets.all(8),
        itemBuilder: (context, index) {
          final inst = _institutions[index];
          return Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              leading: Icon(
                inst.type == 'university' ? Icons.school : Icons.menu_book,
                color: Colors.blue,
                size: 30,
              ),
              title: Text(inst.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              subtitle: Text(inst.type == 'university' ? 'تعليم جامعي' : 'تعليم ثانوي'),
              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.blue),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AdminCollegesScreen(institution: inst),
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