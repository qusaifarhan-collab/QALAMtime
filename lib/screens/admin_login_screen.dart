import 'package:flutter/material.dart';
import 'admin_dashboard_screen.dart'; // تم تفعيل الاستدعاء

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final TextEditingController _passcodeController = TextEditingController();
  final String _masterPasscode = "1234";
  String _errorMessage = "";

  void _verifyPasscode() {
    if (_passcodeController.text == _masterPasscode) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const AdminDashboardScreen(), // التوجيه الصحيح
        ),
      );
    } else {
      setState(() {
        _errorMessage = "الرمز السري غير صحيح";
        _passcodeController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E5654),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFFDCCDB7)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_person, size: 80, color: Color(0xFFDCCDB7)),
            const SizedBox(height: 20),
            const Text(
              "بوابة المشرف",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFFDCCDB7)),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _passcodeController,
              obscureText: false, // تم تغييرها إلى false لإظهار الأرقام كنص عادي غير منقط
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 3, // تباعد خفيف وواضح للأرقام
                color: Color(0xFF1E5654),
              ),
              decoration: InputDecoration(
                hintText: "أدخل الرمز السري",
                hintStyle: const TextStyle(letterSpacing: 0, fontSize: 16),
                filled: true,
                fillColor: Colors.white,
                errorText: _errorMessage.isEmpty ? null : _errorMessage,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDCCDB7),
                  foregroundColor: const Color(0xFF1E5654),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _verifyPasscode,
                child: const Text("دخول", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}