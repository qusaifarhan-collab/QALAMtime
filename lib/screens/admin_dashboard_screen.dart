import 'package:flutter/material.dart';
import '../theme/qalam_colors.dart';
import 'host_control_screen.dart';
import 'package:flutter/material.dart';
import '../theme/qalam_colors.dart'; // إضافة النقطتين للرجوع للخلف
//import '../live_quiz/host_control_screen.dart'; // توجيه المسار لمجلد live_quiz
// import 'admin_create_quiz_screen.dart'; // ستحتاجه لاحقاً لإضافة الأسئلة

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: QalamColors.teal,
        appBar: AppBar(
          title: const Text('لوحة تحكم المشرف', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold)),
          backgroundColor: QalamColors.cream,
          centerTitle: true,
          iconTheme: const IconThemeData(color: QalamColors.teal),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),

              // الزر الأول: تجهيز أسئلة جديدة في البنك
              _buildAdminCard(
                context,
                title: 'تجهيز مسابقة جديدة (في البنك)',
                subtitle: 'أضف حزمة أسئلة جديدة لقاعدة البيانات لتكون جاهزة للمسابقة',
                icon: Icons.add_task,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('شاشة إضافة الأسئلة قيد التجهيز')));
                },
              ),
              const SizedBox(height: 20),

              // الزر الثاني: إدارة المسابقات المباشرة (شاشة PIN)
              _buildAdminCard(
                context,
                title: 'إدارة المسابقات المباشرة (Live)',
                subtitle: 'اختر المادة، أنشئ غرفة (PIN)، وابدأ المسابقة',
                icon: Icons.rocket_launch,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const HostControlScreen()),
                  );
                },
              ),
              const SizedBox(height: 20),

              // الزر الثالث: الإحصائيات
              _buildAdminCard(
                context,
                title: 'الإحصائيات والنتائج (Leaderboard)',
                subtitle: 'عرض ترتيب الطلاب في المسابقات السابقة',
                icon: Icons.leaderboard,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('شاشة الإحصائيات قيد التجهيز')));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdminCard(BuildContext context, {required String title, required String subtitle, required IconData icon, required VoidCallback onTap}) {
    return Card(
      color: QalamColors.cream.withOpacity(0.1),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: QalamColors.sand, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Icon(icon, size: 40, color: QalamColors.sand),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: QalamColors.cream)),
                    const SizedBox(height: 8),
                    Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.white70)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: QalamColors.sand),
            ],
          ),
        ),
      ),
    );
  }
}