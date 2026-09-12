import 'package:flutter/material.dart';
import '../theme/qalam_colors.dart';
import 'host_control_screen.dart';
import 'admin_institutions_screen.dart';
import '../live_quiz/statistics_screen.dart'; // 💡 استدعاء ملف الإحصائيات

class AdminDashboardScreen extends StatelessWidget {
  // 💡 إضافة المتغير الذي سيستقبل الإيميل من شاشة تسجيل الدخول
  final String currentAdminEmail;

  const AdminDashboardScreen({
    super.key,
    required this.currentAdminEmail, // 💡 أصبح إجبارياً عند فتح الشاشة
  });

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

              // الزر الأول: ينقلك لتسلسل (الجامعة > الكلية > ... > الأسئلة)
              _buildAdminCard(
                context,
                title: 'إدارة بنك الأسئلة والمحتوى',
                subtitle: 'إضافة وتعديل الجامعات، الكليات، المواد، والأسئلة',
                icon: Icons.add_task,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AdminInstitutionsScreen()),
                  );
                },
              ),
              const SizedBox(height: 20),

              // الزر الثاني: إدارة المسابقات المباشرة
              _buildAdminCard(
                context,
                title: 'إدارة المسابقات المباشرة (Live)',
                subtitle: 'أنشئ غرفة (PIN)، وابدأ المسابقة التفاعلية',
                icon: Icons.rocket_launch,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const HostControlScreen()),
                  );
                },
              ),
              const SizedBox(height: 20),

              // 💡 الزر الثالث: الإحصائيات (تم ربطه بالمتغير الديناميكي بنجاح)
              _buildAdminCard(
                context,
                title: 'الإحصائيات والنتائج (Leaderboard)',
                subtitle: 'عرض ترتيب الطلاب، دمج المسابقات السابقة، وتحليل النتائج',
                icon: Icons.leaderboard,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SupervisorStatisticsScreen(
                        supervisorEmail: currentAdminEmail, // 💡 تمرير الإيميل إلى شاشة الإحصائيات
                      ),
                    ),
                  );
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
      color: QalamColors.cream.withValues(alpha: 0.1),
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