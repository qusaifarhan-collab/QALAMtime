import 'package:flutter/material.dart';
import 'theme/qalam_colors.dart';
import 'screens/student_join_screen.dart';
import 'screens/admin_questions_screen.dart'; // 💡 تم إضافة استدعاء شاشة إدخال الأسئلة

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 2;

  // 💡 تم تفعيل شاشة إدخال الأسئلة في الاندكس رقم 3
  final List<Widget> _pages = [
    _buildLockedScreen('دليل البحث العلمي', Icons.map_outlined),
    _buildLockedScreen('جدول تنظيم الوقت ', Icons.calendar_month),
    const StudentJoinScreen(),
    const AdminQuestionsScreen(lectureTitle: 'بنك الأسئلة العام'), // ✅ تم التفعيل هنا!
    _buildLockedScreen('قلم AI', Icons.smart_toy_outlined),
  ];

  static Widget _buildLockedScreen(String title, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 60, color: QalamColors.teal.withOpacity(0.5)),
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
              color: QalamColors.cream.withOpacity(0.2),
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
                color: Colors.black.withOpacity(0.2),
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
              unselectedItemColor: QalamColors.teal.withOpacity(0.6),
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              unselectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
              onTap: (index) => setState(() => _currentIndex = index),
              items: [
                _buildNavItem(Icons.map_outlined, 'دليل البحث', 0),
                _buildNavItem(Icons.calendar_month, 'تنظيم الوقت', 1),
                _buildNavItem(Icons.emoji_events, 'المسابقة', 2),
                _buildNavItem(Icons.library_books, 'الأسئلة', 3), // هذا الزر الآن سيفتح شاشة الأسئلة!
                _buildNavItem(Icons.smart_toy_outlined, 'قلمAI', 4),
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
            color: isSelected ? QalamColors.teal : QalamColors.teal.withOpacity(0.6),
            size: isSelected ? 26 : 24
        ),
      ),
      label: label,
    );
  }
}