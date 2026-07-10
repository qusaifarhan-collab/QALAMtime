import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_screen.dart';
import 'dashboard_screen.dart';
import 'qalam_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة الاتصال بقاعدة البيانات الخاصة بك (مفاتيحك الحقيقية)
  await Supabase.initialize(
    url: 'https://njbttlloeboxjlcwmexa.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5qYnR0bGxvZWJveGpsY3dtZXhhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODMxMDY2NjMsImV4cCI6MjA5ODY4MjY2M30.N469oDtc06Ti_YBY2ZzE-vC2tiR-whNJVn1hNL8bd0A',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // السطر السحري: فحص ما إذا كان هناك حساب مسجل في الذاكرة
    final session = Supabase.instance.client.auth.currentSession;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'QALAMtime',
      theme: ThemeData(
        primaryColor: const Color(0xFF1F497D),
        scaffoldBackgroundColor: const Color(0xFFF4F7F6),
      ),
      // الدخول الذكي: للوحة مباشرة إذا كان الحساب محفوظاً، أو شاشة الدخول إذا لم يكن
      home: session != null ? const QalamDashboard() : const LoginScreen(),
    );
  }
}