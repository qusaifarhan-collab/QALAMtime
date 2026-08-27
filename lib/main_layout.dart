import 'package:flutter/material.dart';
import 'theme/qalam_colors.dart';
import 'screens/student_join_screen.dart';
import 'screens/student_institutions_screen.dart';
import 'academic_chat_view.dart';
import 'screens/admin_login_screen.dart'; // 💡 تم استدعاء شاشة تسجيل دخول المشرف

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 2; // البداية الافتراضية على المسابقة

  // قائمة الشاشات الخاصة بالطالب فقط
  final List<Widget> _pages = [
    _buildLockedScreen('دليل البحث العلمي', Icons.map_outlined),
    _buildLockedScreen('جدول تنظيم الوقت', Icons.calendar_month),
    const StudentJoinScreen(),
    const StudentInstitutionsScreen(),
    const AcademicChatView(),
  ];

  static Widget _buildLockedScreen(String title, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 60, color: QalamColors.teal.withValues(alpha: 0.5)),
          const SizedBox(height: 20),
          const Icon(Icons.lock_outline, size: 80, color: QalamColors.sand),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(color: QalamColors.cream, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: QalamColors.cream.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'مغلق - سيتم تفعيل الميزة قريباً',
              style: TextStyle(color: QalamColors.cream, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: QalamColors.teal,
      // 💡 إضافة الشريط العلوي الشفاف مع زر القائمة الجانبية ☰
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: QalamColors.cream),
        title: const Text(
          '', // تم التعديل إلى قلم حسب طلبك
          style: TextStyle(color: QalamColors.cream, fontWeight: FontWeight.bold, fontSize: 22, letterSpacing: 1),
        ),
        centerTitle: true,
      ),


      // 💡 إضافة القائمة الجانبية (Drawer)
      drawer: Drawer(
        backgroundColor: QalamColors.cream,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color: QalamColors.teal,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.school, size: 60, color: QalamColors.sand),
                  const SizedBox(height: 10),
                  const Text(
                    'بوابة قلم الأكاديمية',
                    style: TextStyle(color: QalamColors.cream, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            ListTile(
              leading: const Icon(Icons.home, color: QalamColors.teal),
              title: const Text('الرئيسية (الطالب)', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold)),
              onTap: () {
                Navigator.pop(context); // إغلاق القائمة
              },
            ),
            const Divider(color: QalamColors.sand),

            // 💡 زر بوابة المشرفين
            ListTile(
              leading: const Icon(Icons.admin_panel_settings, color: Colors.redAccent),
              title: const Text(
                'تسجيل دخول المشرفين',
                style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 16),
              ),
              subtitle: const Text('لإدارة الأسئلة والمحتوى', style: TextStyle(color: Colors.grey, fontSize: 12)),
              onTap: () {
                Navigator.pop(context); // إغلاق القائمة
                // الانتقال لشاشة تسجيل دخول المشرف
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AdminLoginScreen()), // 👈 تأكد أن هذا الملف موجود
                );
              },
            ),
          ],
        ),
      ),

      // الشاشات والشريط السفلي كما هي
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
          decoration: BoxDecoration(
            color: QalamColors.sand,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BottomNavigationBar(
              backgroundColor: Colors.transparent,
              type: BottomNavigationBarType.fixed,
              elevation: 0,
              currentIndex: _currentIndex,
              selectedItemColor: QalamColors.teal,
              unselectedItemColor: QalamColors.teal.withValues(alpha: 0.6),
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              unselectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
              onTap: (index) => setState(() => _currentIndex = index),
              items: [
                _buildNavItem(Icons.map_outlined, 'دليل البحث', 0),
                _buildNavItem(Icons.calendar_month, 'تنظيم الوقت', 1),
                _buildNavItem(Icons.emoji_events, 'المسابقة', 2),
                _buildNavItem(Icons.library_books, 'الأسئلة', 3),
                _buildNavItem(Icons.smart_toy_outlined, 'قلم AI', 4),
              ],
            ),
          ),
        ),
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem(IconData icon, String label, int index) {
    bool isSelected = _currentIndex == index;
    return BottomNavigationBarItem(
      icon: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          color: isSelected ? QalamColors.cream : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          icon,
          color: isSelected ? QalamColors.teal : QalamColors.teal.withValues(alpha: 0.6),
          size: isSelected ? 26 : 24,
        ),
      ),
      label: label,
    );
  }
}