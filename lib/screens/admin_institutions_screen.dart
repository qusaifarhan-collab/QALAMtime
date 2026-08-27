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
  String _selectedType = 'university';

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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showAddDialog() {
    _nameController.clear();
    _selectedType = 'university';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: const Color(0xFFE9E5D9), // لون كريمي للنافذة
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              title: const Text(
                'إضافة مؤسسة تعليمية',
                style: TextStyle(color: Color(0xFF145A5C), fontWeight: FontWeight.bold), // نص زيتي
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _nameController,
                    style: const TextStyle(color: Color(0xFF145A5C)),
                    decoration: InputDecoration(
                      labelText: 'الاسم (مثل: جامعة صنعاء)',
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
                  const SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    value: _selectedType,
                    dropdownColor: const Color(0xFFE9E5D9),
                    style: const TextStyle(color: Color(0xFF145A5C), fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      labelText: 'نوع المؤسسة',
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
                  child: const Text('إلغاء', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF145A5C), // زر زيتي
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () async {
                    if (_nameController.text.isNotEmpty) {
                      Navigator.pop(context);
                      setState(() => _isLoading = true);

                      final newInst = Institution(
                        name: _nameController.text.trim(),
                        type: _selectedType,
                      );

                      await _dbService.addInstitution(newInst);
                      _loadInstitutions();
                    }
                  },
                  child: const Text('حفظ', style: TextStyle(color: Color(0xFFE9E5D9), fontWeight: FontWeight.bold)),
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
      backgroundColor: const Color(0xFF145A5C), // الخلفية زيتي
      appBar: AppBar(
        title: const Text(
          'إدارة الجامعات والمدارس',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent, // شفاف ليأخذ لون الخلفية
        elevation: 0,
        foregroundColor: const Color(0xFFE9E5D9), // نص كريمي
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        label: const Text('إضافة مؤسسة', style: TextStyle(fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.add_business),
        backgroundColor: const Color(0xFFDCCDB7), // اللون الرملي
        foregroundColor: const Color(0xFF145A5C), // أيقونة زيتي
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFDCCDB7)))
          : _institutions.isEmpty
          ? const Center(
        child: Text(
          'لا توجد مؤسسات حتى الآن.\nابدأ بإضافة جامعة صنعاء!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, color: Color(0xFFE9E5D9)),
        ),
      )
          : ListView.builder(
        itemCount: _institutions.length,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final inst = _institutions[index];
          return Card(
            color: const Color(0xFFE9E5D9), // كرت كريمي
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
                child: Icon(
                  inst.type == 'university' ? Icons.account_balance : Icons.school,
                  color: const Color(0xFF145A5C),
                  size: 28,
                ),
              ),
              title: Text(
                inst.name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF145A5C)),
              ),
              subtitle: Text(
                inst.type == 'university' ? 'تعليم جامعي' : 'تعليم ثانوي',
                style: TextStyle(color: const Color(0xFF145A5C).withOpacity(0.7)),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, color: Color(0xFF145A5C), size: 18),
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