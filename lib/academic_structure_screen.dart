import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum AcademicLevel {
  university,
  college,
  major,
  cohort,
  lecture,
}

class AcademicStructureScreen extends StatefulWidget {
  final AcademicLevel level;
  final String? parentId;
  final String parentTitle;
  final bool embedded;

  const AcademicStructureScreen({
    super.key,
    this.level = AcademicLevel.university,
    this.parentId,
    this.parentTitle = 'الجامعات',
    this.embedded = false,
  });

  @override
  State<AcademicStructureScreen> createState() => _AcademicStructureScreenState();
}

class _AcademicStructureScreenState extends State<AcademicStructureScreen> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _items = [];
  bool _isLoading = true;

  String get _tableName {
    switch (widget.level) {
      case AcademicLevel.university:
        return 'universities';
      case AcademicLevel.college:
        return 'colleges';
      case AcademicLevel.major:
        return 'majors';
      case AcademicLevel.cohort:
        return 'cohorts';
      case AcademicLevel.lecture:
        return 'lectures';
    }
  }

  String get _parentForeignKey {
    switch (widget.level) {
      case AcademicLevel.university:
        return '';
      case AcademicLevel.college:
        return 'university_id';
      case AcademicLevel.major:
        return 'college_id';
      case AcademicLevel.cohort:
        return 'major_id';
      case AcademicLevel.lecture:
        return 'cohort_id';
    }
  }

  String get _levelLabel {
    switch (widget.level) {
      case AcademicLevel.university:
        return 'جامعة';
      case AcademicLevel.college:
        return 'كلية';
      case AcademicLevel.major:
        return 'تخصص';
      case AcademicLevel.cohort:
        return 'دفعة';
      case AcademicLevel.lecture:
        return 'محاضرة';
    }
  }

  AcademicLevel? get _nextLevel {
    switch (widget.level) {
      case AcademicLevel.university:
        return AcademicLevel.college;
      case AcademicLevel.college:
        return AcademicLevel.major;
      case AcademicLevel.major:
        return AcademicLevel.cohort;
      case AcademicLevel.cohort:
        return AcademicLevel.lecture;
      case AcademicLevel.lecture:
        return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchItems();
  }

  Future<void> _fetchItems() async {
    setState(() => _isLoading = true);
    try {
      dynamic query = _supabase.from(_tableName).select();
      if (_parentForeignKey.isNotEmpty && widget.parentId != null) {
        query = query.eq(_parentForeignKey, widget.parentId!);
      }
      final response = await query.order('created_at', ascending: false);
      if (mounted) {
        setState(() {
          _items = List<Map<String, dynamic>>.from(response);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showSnackBar('خطأ أثناء جلب البيانات: $e', isError: true);
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  void _showAddOrEditDialog({Map<String, dynamic>? item}) {
    final controller = TextEditingController(text: item?['name'] ?? '');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFE9E5D9),
        title: Text(
          item == null ? 'إضافة $_levelLabel جديدة' : 'تعديل اسم الـ $_levelLabel',
          style: const TextStyle(color: Color(0xFF145A5C), fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: 'اسم الـ $_levelLabel',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF145A5C)),
            onPressed: () async {
              final text = controller.text.trim();
              if (text.isEmpty) return;

              Navigator.pop(context);
              setState(() => _isLoading = true);

              try {
                if (item == null) {
                  final data = {'name': text};
                  if (_parentForeignKey.isNotEmpty && widget.parentId != null) {
                    data[_parentForeignKey] = widget.parentId!;
                  }
                  await _supabase.from(_tableName).insert(data);
                  _showSnackBar('تمت إضافة الـ $_levelLabel بنجاح');
                } else {
                  await _supabase.from(_tableName).update({'name': text}).eq('id', item['id']);
                  _showSnackBar('تم تعديل الـ $_levelLabel بنجاح');
                }
                _fetchItems();
              } catch (e) {
                setState(() => _isLoading = false);
                _showSnackBar('خطأ أثناء الحفظ: $e', isError: true);
              }
            },
            child: const Text('حفظ', style: TextStyle(color: Color(0xFFE9E5D9))),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteItem(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFE9E5D9),
        title: const Text('تأكيد الحذف', style: TextStyle(color: Color(0xFF145A5C), fontWeight: FontWeight.bold)),
        content: Text('هل أنت متأكد من حذف هذه الـ $_levelLabel؟ سيتم حذف جميع المحتويات التابعة لها تلقائياً.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);
    try {
      await _supabase.from(_tableName).delete().eq('id', id);
      _showSnackBar('تم الحذف بنجاح');
      _fetchItems();
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar('خطأ أثناء الحذف: $e', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDCCDB7),
                foregroundColor: const Color(0xFF145A5C),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.add),
              label: Text('إضافة $_levelLabel جديدة', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              onPressed: () => _showAddOrEditDialog(),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFFDCCDB7)))
                : _items.isEmpty
                ? Center(
              child: Text(
                'لا توجد ${_levelLabel}ات مضافة بعد',
                style: const TextStyle(color: Color(0xFFE9E5D9), fontSize: 16),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                final hasNext = _nextLevel != null;

                return Card(
                  color: const Color(0xFFE9E5D9),
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    title: Text(
                      item['name'] ?? '',
                      style: const TextStyle(color: Color(0xFF145A5C), fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showAddOrEditDialog(item: item),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteItem(item['id']),
                        ),
                        if (hasNext)
                          const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFF145A5C)),
                      ],
                    ),
                    onTap: hasNext
                        ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AcademicStructureScreen(
                            level: _nextLevel!,
                            parentId: item['id'],
                            parentTitle: item['name'] ?? '',
                          ),
                        ),
                      );
                    }
                        : null,
                  ),
                );
              },
            ),
          ),
        ],
    );

    if (widget.embedded) return body;

    return Scaffold(
      backgroundColor: const Color(0xFF145A5C),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          widget.parentTitle,
          style: const TextStyle(color: Color(0xFFE9E5D9), fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Color(0xFFE9E5D9)),
      ),
      body: body,
    );
  }
}