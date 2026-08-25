import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'waiting_room_screen.dart';
import 'bank_category_screen.dart';
// تم إضافة الاستدعاء الخاص بشاشة المشرف هنا
import 'admin_login_screen.dart';

class StudentJoinScreen extends StatefulWidget {
  const StudentJoinScreen({super.key});

  @override
  State<StudentJoinScreen> createState() => _StudentJoinScreenState();
}

class _StudentJoinScreenState extends State<StudentJoinScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();
  bool _isLoading = false;

  Future<void> _joinRoom() async {
    final name = _nameController.text.trim();
    final pin = _pinController.text.trim();

    if (name.isEmpty || pin.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إدخال الاسم ورمز الغرفة')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final supabase = Supabase.instance.client;

      final roomResponse = await supabase
          .from('competition_rooms')
          .select('id, status')
          .eq('pin_code', pin)
          .maybeSingle();

      if (roomResponse == null) {
        throw Exception('رمز الغرفة غير صحيح أو الغرفة غير موجودة');
      }

      if (roomResponse['status'] != 'waiting') {
        throw Exception('عذراً، المسابقة قد بدأت بالفعل أو انتهت');
      }

      final roomId = roomResponse['id'];

      await supabase.from('room_participants').insert({
        'room_id': roomId,
        'student_name': name,
      });

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => WaitingRoomScreen(
              pinCode: '123456', // أو ضع المتغير الذي يحفظ الرقم السري مثل: pinController.text
              studentName: name,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _openQuestionBank() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء كتابة اسمك أولاً قبل الدخول للبنك')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BankCategoryScreen(studentName: name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF145A5C),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'QALAM-Q',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE9E5D9),
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 40),

              TextField(
                controller: _nameController,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  hintText: 'أدخل اسمك',
                  filled: true,
                  fillColor: const Color(0xFFE9E5D9),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 15),

              TextField(
                controller: _pinController,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'رقم الغرفة (PIN) للمسابقات المباشرة',
                  filled: true,
                  fillColor: const Color(0xFFE9E5D9),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // زر الدخول للمسابقة المباشرة
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDCCDB7),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: _isLoading ? null : _joinRoom,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Color(0xFF145A5C))
                      : const Text(
                    'دخول المسابقة المباشرة',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF145A5C),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // فاصل
              Row(
                children: const [
                  Expanded(child: Divider(color: Color(0xFFDCCDB7))),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Text('أو', style: TextStyle(color: Color(0xFFE9E5D9))),
                  ),
                  Expanded(child: Divider(color: Color(0xFFDCCDB7))),
                ],
              ),
              const SizedBox(height: 15),

              // زر الانتقال لبنك الأسئلة المصنف
              SizedBox(
                width: double.infinity,
                height: 55,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFDCCDB7), width: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: _openQuestionBank,
                  child: const Text(
                    'تصفح بنك الأسئلة (تدريب ذاتي)',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFE9E5D9),
                    ),
                  ),
                ),
              ),

              // ---> تم نقل زر دخول المشرف هنا إلى داخل الـ Column <---
              const SizedBox(height: 40),
              TextButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const AdminLoginScreen()),
                  );
                },
                icon: const Icon(Icons.admin_panel_settings,
                    color: Color(0xFFDCCDB7)),
                label: const Text(
                  'دخول المشرف (إدارة المسابقات)',
                  style: TextStyle(
                    color: Color(0xFFDCCDB7),
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}