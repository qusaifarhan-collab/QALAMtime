import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart'; // 💡 استدعاء مكتبة الخدمات
import 'package:flutter/foundation.dart'; // 💡 استدعاء مكتبة بيئة التشغيل

import 'theme/qalam_colors.dart';
import 'main_layout.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 💡 السطر الجديد: تعطيل قائمة المتصفح الافتراضية (كليك يمين) ليتمكن التطبيق من عرض قائمته
  if (kIsWeb) {
    BrowserContextMenu.disableContextMenu();
  }

  await Supabase.initialize(
    url: 'https://njbttlloeboxjlcwmexa.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5qYnR0bGxvZWJveGpsY3dtZXhhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODMxMDY2NjMsImV4cCI6MjA5ODY4MjY2M30.N469oDtc06Ti_YBY2ZzE-vC2tiR-whNJVn1hNL8bd0A',
  );
  runApp(const QalamApp());
}

class QalamApp extends StatelessWidget {
  const QalamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'QALAM-Q',
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar', 'AE'), // التطبيق بالعربية
      ],
      theme: ThemeData(
        primaryColor: QalamColors.teal,
        scaffoldBackgroundColor: QalamColors.teal,
        fontFamily: 'Cairo',
      ),
      home: const MainLayout(),
    );
  }
}