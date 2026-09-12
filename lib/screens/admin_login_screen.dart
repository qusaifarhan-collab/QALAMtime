import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // 💡 تم إضافة استدعاء قاعدة البيانات
import '../theme/qalam_colors.dart';
import 'admin_dashboard_screen.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _supabase = Supabase.instance.client; // 💡 تعريف عميل Supabase

  String _errorMessage = "";
  bool _isLoading = false; // 💡 متغير لإظهار مؤشر التحميل أثناء التحقق

  // 💡 دالة التحقق الحقيقية المرتبطة بجدول المشرفين (authorized_roles)
  Future<void> _verifyLogin() async {
    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() => _errorMessage = "الرجاء إدخال البريد الإلكتروني وكلمة المرور");
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = "";
    });

    try {
      // البحث في جدول المشرفين عن تطابق للإيميل وكلمة المرور
      final response = await _supabase
          .from('authorized_roles')
          .select()
          .eq('email', email)
          .eq('password', password)
          .maybeSingle();

      if (response != null) {
        // نجاح الدخول: ننتقل للوحة التحكم ونمرر الإيميل الذي أدخله المشرف!
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => AdminDashboardScreen(
                currentAdminEmail: email, // 💡 تم تمرير الإيميل هنا لحل الخطأ الأحمر
              ),
            ),
          );
        }
      } else {
        setState(() => _errorMessage = "البريد الإلكتروني أو كلمة المرور غير صحيحة");
      }
    } catch (e) {
      setState(() => _errorMessage = "حدث خطأ في الاتصال بقاعدة البيانات. تأكد من الإنترنت.");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl, // 💡 توحيد الاتجاه للغة العربية
      child: Scaffold(
        backgroundColor: QalamColors.teal,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: QalamColors.cream),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: QalamColors.sand.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.admin_panel_settings, size: 80, color: QalamColors.sand),
                ),
                const SizedBox(height: 20),

                const Text(
                  "بوابة المشرفين",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: QalamColors.cream),
                ),
                const SizedBox(height: 10),
                Text(
                  "الرجاء تسجيل الدخول للوصول إلى لوحة التحكم",
                  style: TextStyle(fontSize: 14, color: Colors.white70),
                ),
                const SizedBox(height: 40),

                // حقل البريد الإلكتروني
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(fontSize: 16, color: QalamColors.teal, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.email, color: QalamColors.teal),
                    hintText: "البريد الإلكتروني",
                    hintStyle: TextStyle(color: QalamColors.teal.withOpacity(0.5), fontSize: 14),
                    filled: true,
                    fillColor: QalamColors.cream,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 15),

                // حقل كلمة المرور
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  style: const TextStyle(fontSize: 16, color: QalamColors.teal, fontWeight: FontWeight.bold, letterSpacing: 2),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.lock, color: QalamColors.teal),
                    hintText: "كلمة المرور",
                    hintStyle: TextStyle(color: QalamColors.teal.withOpacity(0.5), fontSize: 14, letterSpacing: 0),
                    filled: true,
                    fillColor: QalamColors.cream,
                    errorText: _errorMessage.isEmpty ? null : _errorMessage,
                    errorStyle: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 13),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                // زر الدخول
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: QalamColors.sand,
                      foregroundColor: QalamColors.teal,
                      elevation: 5,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    onPressed: _isLoading ? null : _verifyLogin, // إيقاف الزر أثناء التحميل
                    child: _isLoading
                        ? const CircularProgressIndicator(color: QalamColors.teal)
                        : const Text("دخول آمن", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}