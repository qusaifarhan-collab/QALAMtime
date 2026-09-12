import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/database_service.dart';
import '../models/course_model.dart';
import '../models/lecture_model.dart';
import 'admin_questions_screen.dart';

class AdminLecturesScreen extends StatefulWidget {
  final Course course;

  const AdminLecturesScreen({Key? key, required this.course}) : super(key: key);

  @override
  State<AdminLecturesScreen> createState() => _AdminLecturesScreenState();
}

class _AdminLecturesScreenState extends State<AdminLecturesScreen> {
  final DatabaseService _dbService = DatabaseService();
  final _supabase = Supabase.instance.client; // 💡 تمت الإضافة للتعديل والحذف
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _orderController = TextEditingController();

  List<Lecture> _lectures = [];
  bool _isLoading = true;
  bool _isSuperAdmin = false; // 💡 متغير الصلاحية

  @override
  void initState() {
    super.initState();
    _checkRole();
    _loadLectures();
  }

  // 💡 دالة التحقق من الصلاحية (هل هو مشرف عام أم عادي؟)
  Future<void> _checkRole() async {
    final email = _supabase.auth.currentUser?.email;
    // إذا كنت تمرر الإيميل يدوياً من صفحة لأخرى، يمكنك استبدال السطر أعلاه بالإيميل الممرر.
    if (email != null) {
      try {
        final res = await _supabase.from('authorized_roles').select('role').eq('email', email).maybeSingle();
        if (res != null && res['role'] == 'super_admin') {
          if (mounted) setState(() => _isSuperAdmin = true);
        }
      } catch (e) {
        // تجاهل الخطأ
      }
    } else {
      // للتبسيط والتجربة، نجعلها true مؤقتاً إذا لم يكن هناك تسجيل دخول رسمي بـ Auth
      // يرجى تغييرها إلى false عند الاعتماد النهائي
      if (mounted) setState(() => _isSuperAdmin = true);
    }
  }

  Future<void> _loadLectures() async {
    setState(() => _isLoading = true);
    try {
      final data = await _dbService.getLectures(widget.course.id!);
      setState(() => _lectures = data);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showAddDialog() {
    _titleController.clear();
    _orderController.text = (_lectures.length + 1).toString();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFE9E5D9),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text('إضافة محاضرة في: ${widget.course.name}', style: const TextStyle(color: Color(0xFF145A5C), fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController, style: const TextStyle(color: Color(0xFF145A5C)),
              decoration: InputDecoration(labelText: 'عنوان المحاضرة', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _orderController, keyboardType: TextInputType.number, style: const TextStyle(color: Color(0xFF145A5C)),
              decoration: InputDecoration(labelText: 'رقم / ترتيب المحاضرة', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF145A5C)),
            onPressed: () async {
              if (_titleController.text.isNotEmpty) {
                Navigator.pop(context);
                setState(() => _isLoading = true);
                final newLecture = Lecture(courseId: widget.course.id!, title: _titleController.text.trim(), orderNumber: int.tryParse(_orderController.text) ?? 1);
                await _dbService.addLecture(newLecture);
                _loadLectures();
              }
            },
            child: const Text('حفظ', style: TextStyle(color: Color(0xFFE9E5D9), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // 💡 إضافة دالة لتعديل اسم المحاضرة (متاحة للجميع)
  void _showEditDialog(Lecture lecture) {
    _titleController.text = lecture.title;
    _orderController.text = lecture.orderNumber.toString();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFE9E5D9),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('تعديل المحاضرة', style: TextStyle(color: Color(0xFF145A5C), fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController, style: const TextStyle(color: Color(0xFF145A5C)),
              decoration: InputDecoration(labelText: 'عنوان المحاضرة', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _orderController, keyboardType: TextInputType.number, style: const TextStyle(color: Color(0xFF145A5C)),
              decoration: InputDecoration(labelText: 'رقم / ترتيب المحاضرة', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF145A5C)),
            onPressed: () async {
              if (_titleController.text.isNotEmpty) {
                Navigator.pop(context);
                setState(() => _isLoading = true);
                try {
                  await _supabase.from('lectures').update({
                    'title': _titleController.text.trim(),
                    'order_number': int.tryParse(_orderController.text) ?? 1,
                  }).eq('id', lecture.id!);
                  _loadLectures();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم التعديل بنجاح'), backgroundColor: Colors.green));
                } catch (e) {
                  setState(() => _isLoading = false);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red));
                }
              }
            },
            child: const Text('تحديث', style: TextStyle(color: Color(0xFFE9E5D9), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // 💡 إضافة دالة للحذف (للمشرف العام فقط)
  void _deleteLecture(Lecture lecture) async {
    setState(() => _isLoading = true);
    try {
      await _supabase.from('lectures').delete().eq('id', lecture.id!);
      _loadLectures();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم الحذف بنجاح'), backgroundColor: Colors.red));
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ في الحذف: $e'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF145A5C),
        appBar: AppBar(
          title: Text('محاضرات: ${widget.course.name}', style: const TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: const Color(0xFFE9E5D9),
          centerTitle: true,
        ),
        // 💡 إخفاء زر الإضافة إذا لم يكن المشرف العام
        floatingActionButton: _isSuperAdmin
            ? FloatingActionButton.extended(
          onPressed: _showAddDialog,
          label: const Text('إضافة محاضرة', style: TextStyle(fontWeight: FontWeight.bold)),
          icon: const Icon(Icons.video_library),
          backgroundColor: const Color(0xFFDCCDB7),
          foregroundColor: const Color(0xFF145A5C),
        )
            : null,
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFFDCCDB7)))
            : _lectures.isEmpty
            ? const Center(
          child: Text('لا توجد محاضرات لهذه المادة حتى الآن.', style: TextStyle(fontSize: 18, color: Color(0xFFE9E5D9))),
        )
            : ListView.builder(
          itemCount: _lectures.length,
          padding: const EdgeInsets.all(16),
          itemBuilder: (context, index) {
            final lecture = _lectures[index];
            return Card(
              color: const Color(0xFFE9E5D9),
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFF145A5C),
                  child: Text('${lecture.orderNumber}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE9E5D9))),
                ),
                title: Text(lecture.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF145A5C))),

                // 💡 أزرار التعديل والحذف
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showEditDialog(lecture)), // التعديل للكل
                    if (_isSuperAdmin) // الحذف للمشرف العام فقط
                      IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteLecture(lecture)),
                    const Icon(Icons.arrow_forward_ios, color: Color(0xFF145A5C), size: 18),
                  ],
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => AdminQuestionsScreen(lecture: lecture)),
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