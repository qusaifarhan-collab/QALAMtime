import 'package:flutter/material.dart';
import '../theme/qalam_colors.dart'; // 💡 استدعاء ملف الألوان لتوحيد الهوية
import 'admin_dashboard_screen.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  // 💡 إضافة متحكم للإيميل ومتحكم لكلمة المرور
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String _errorMessage = "";

  void _verifyLogin() {
    // 💡 بيانات دخول المشرف (يمكنك تعديلها أو ربطها لاحقاً بـ Supabase Auth)
    final String adminEmail = "admin@qalam.com";
    final String adminPassword = "123456";

    if (_emailController.text.trim().toLowerCase() == adminEmail &&
        _passwordController.text == adminPassword) {

      // التوجيه الصحيح للوحة التحكم عند نجاح تسجيل الدخول
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const AdminDashboardScreen(),
        ),
      );
    } else {
      setState(() {
        _errorMessage = "البريد الإلكتروني أو كلمة المرور غير صحيحة";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: QalamColors.teal, // الخلفية باللون الزيتي الفخم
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
              // أيقونة المشرف
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: QalamColors.sand.withValues(alpha: 0.1),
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
                style: TextStyle(fontSize: 14, color: QalamColors.cream.withValues(alpha: 0.7)),
              ),
              const SizedBox(height: 40),

              // 💡 حقل البريد الإلكتروني
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(fontSize: 18, color: QalamColors.teal, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.email, color: QalamColors.teal),
                  hintText: "البريد الإلكتروني",
                  hintStyle: TextStyle(color: QalamColors.teal.withValues(alpha: 0.5), fontSize: 16),
                  filled: true,
                  fillColor: QalamColors.cream,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // 💡 حقل كلمة المرور
              TextField(
                controller: _passwordController,
                obscureText: true, // إخفاء كلمة المرور (نجوم/نقاط)
                style: const TextStyle(fontSize: 18, color: QalamColors.teal, fontWeight: FontWeight.bold, letterSpacing: 2),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock, color: QalamColors.teal),
                  hintText: "كلمة المرور",
                  hintStyle: TextStyle(color: QalamColors.teal.withValues(alpha: 0.5), fontSize: 16, letterSpacing: 0),
                  filled: true,
                  fillColor: QalamColors.cream,
                  errorText: _errorMessage.isEmpty ? null : _errorMessage,
                  errorStyle: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // 💡 زر الدخول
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
                  onPressed: _verifyLogin,
                  child: const Text("دخول آمن", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}