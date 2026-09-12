import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'theme/qalam_colors.dart';
import 'screens/student_join_screen.dart';
import 'screens/student_institutions_screen.dart';
import 'academic_chat_view.dart';
import 'admin_login_screen.dart';
import 'time_management_screen.dart';
import 'research_guide_view.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  final _supabase = Supabase.instance.client;
  int _currentIndex = 2;

  // متغيرات الإعدادات الفعلية التي تؤثر على الشاشة كاملة
  bool _isEnglish = false;
  bool _isDarkMode = false;

  final List<Widget> _pages = [
    const ResearchGuideView(),
    const TimeManagementScreen(),
    const StudentJoinScreen(),
    const StudentInstitutionsScreen(),
    const AcademicChatView(),
  ];

  Color get _scaffoldBg => _isDarkMode ? const Color(0xFF0F172A) : QalamColors.teal;
  Color get _navBarBg => _isDarkMode ? const Color(0xFF1E293B) : QalamColors.sand;

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: QalamColors.cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.info_outline, color: QalamColors.teal),
            const SizedBox(width: 8),
            Text(
              _isEnglish ? 'About Qalam Platform' : 'نبذة عن المنصة',
              style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _isEnglish ? 'Qalam Academic Platform' : 'منصة قلم الأكاديمية (Qalam)',
                style: const TextStyle(fontWeight: FontWeight.bold, color: QalamColors.teal, fontSize: 15),
              ),
              const SizedBox(height: 8),
              Text(
                _isEnglish
                    ? 'An integrated academic platform for medical and health sciences students, designed to support clinical research methodology, structured study routines, collaborative study rooms, and evidence-based learning.'
                    : 'بيئة تعليمية متكاملة لطلبة العلوم الطبية والصحية، تهدف إلى تعزيز مهارات البحث العلمي الرصين، إدارة روتين المذاكرة اليومي، وتوفير أدوات محاكاة لغرف المذاكرة الجماعية ومؤقتات التركيز وفق المعايير الأكاديمية العالمية.',
                style: const TextStyle(height: 1.6, fontSize: 13, color: Colors.black87),
              ),
              const SizedBox(height: 12),
              const Text(
                'Version: 1.0.0 (Academic Build)',
                style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: QalamColors.teal,
              foregroundColor: QalamColors.cream,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: Text(_isEnglish ? 'Close' : 'إغلاق'),
          ),
        ],
      ),
    );
  }

  void _showFeedbackDialog() {
    final feedbackController = TextEditingController();
    bool isSending = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: QalamColors.cream,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.rate_review_outlined, color: QalamColors.teal),
              const SizedBox(width: 8),
              Text(
                _isEnglish ? 'Share Your Feedback' : 'شاركنا مقترحك',
                style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEnglish
                    ? 'Your suggestion directly shapes upcoming academic platform updates:'
                    : 'رأيك يساهم في تطوير التجربة الأكاديمية للمنصة ومتابعة الميزات الجديدة:',
                style: const TextStyle(fontSize: 13, color: Colors.black87),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: feedbackController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: _isEnglish ? 'Write your feedback or recommendation here...' : 'اكتب مقترحك أو ملاحظتك هنا...',
                  hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: QalamColors.sand),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: QalamColors.teal, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(_isEnglish ? 'Cancel' : 'إلغاء', style: const TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: QalamColors.teal,
                foregroundColor: QalamColors.cream,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: isSending
                  ? null
                  : () async {
                final text = feedbackController.text.trim();
                if (text.isEmpty) return;

                setDialogState(() => isSending = true);
                try {
                  await _supabase.from('app_feedback').insert({
                    'user_id': _supabase.auth.currentUser?.id ?? 'anonymous_student',
                    'feedback_text': text,
                  });

                  if (context.mounted) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(_isEnglish ? 'Thank you! Your feedback has been recorded.' : 'شكراً لك! تم تسجيل مقترحك في السيرفر بنجاح.'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  setDialogState(() => isSending = false);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('تعذر الإرسال: $e'), backgroundColor: Colors.red),
                    );
                  }
                }
              },
              child: isSending
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text(_isEnglish ? 'Submit Feedback' : 'إرسال المقترح'),
            ),
          ],
        ),
      ),
    );
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: QalamColors.cream,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.settings_outlined, color: QalamColors.teal),
              const SizedBox(width: 8),
              Text(
                _isEnglish ? 'General Settings' : 'الإعدادات العامة',
                style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.language, color: QalamColors.teal),
                title: Text(
                  _isEnglish ? 'Language' : 'لغة الواجهة',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: QalamColors.teal),
                ),
                subtitle: Text(_isEnglish ? 'English' : 'العربية', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                trailing: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    dropdownColor: QalamColors.cream,
                    icon: const Icon(Icons.arrow_drop_down, color: QalamColors.teal),
                    value: _isEnglish ? 'English' : 'العربية',
                    items: const [
                      DropdownMenuItem(value: 'العربية', child: Text('العربية', style: TextStyle(fontSize: 13, color: QalamColors.teal, fontWeight: FontWeight.bold))),
                      DropdownMenuItem(value: 'English', child: Text('English', style: TextStyle(fontSize: 13, color: QalamColors.teal, fontWeight: FontWeight.bold))),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        final willBeEnglish = (val == 'English');
                        setDialogState(() => _isEnglish = willBeEnglish);
                        setState(() => _isEnglish = willBeEnglish);
                      }
                    },
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.palette_outlined, color: QalamColors.teal),
                title: Text(
                  _isEnglish ? 'Appearance Mode' : 'المظهر الأكاديمي',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: QalamColors.teal),
                ),
                subtitle: Text(_isDarkMode ? (_isEnglish ? 'Dark Mode' : 'الوضع الليلي') : (_isEnglish ? 'Classic Teal' : 'النمط الكلاسيكي'), style: const TextStyle(fontSize: 12, color: Colors.grey)),
                trailing: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    dropdownColor: QalamColors.cream,
                    icon: const Icon(Icons.arrow_drop_down, color: QalamColors.teal),
                    value: _isDarkMode ? 'dark' : 'classic',
                    items: [
                      DropdownMenuItem(value: 'classic', child: Text(_isEnglish ? 'Classic' : 'كلاسيكي', style: const TextStyle(fontSize: 13, color: QalamColors.teal, fontWeight: FontWeight.bold))),
                      DropdownMenuItem(value: 'dark', child: Text(_isEnglish ? 'Dark' : 'داكن', style: const TextStyle(fontSize: 13, color: QalamColors.teal, fontWeight: FontWeight.bold))),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        final willBeDark = (val == 'dark');
                        setDialogState(() => _isDarkMode = willBeDark);
                        setState(() => _isDarkMode = willBeDark);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: QalamColors.teal,
                foregroundColor: QalamColors.cream,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => Navigator.pop(ctx),
              child: Text(_isEnglish ? 'Done' : 'تم'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _isEnglish ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        backgroundColor: _scaffoldBg,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: QalamColors.cream),
          title: const Text(''),
          centerTitle: true,
        ),
        drawer: Drawer(
          backgroundColor: QalamColors.cream,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: _scaffoldBg),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.school, size: 60, color: QalamColors.sand),
                    const SizedBox(height: 10),
                    Text(
                      _isEnglish ? 'Qalam Academic Portal' : 'بوابة قلم الأكاديمية',
                      style: const TextStyle(color: QalamColors.cream, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.home_outlined, color: QalamColors.teal),
                title: Text(_isEnglish ? 'Home Dashboard' : 'الرئيسية', style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold)),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: const Icon(Icons.info_outline, color: QalamColors.teal),
                title: Text(_isEnglish ? 'About App' : 'نبذة عن التطبيق', style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold)),
                onTap: () {
                  Navigator.pop(context);
                  _showAboutDialog();
                },
              ),
              ListTile(
                leading: const Icon(Icons.rate_review_outlined, color: QalamColors.teal),
                title: Text(_isEnglish ? 'Share Your Feedback' : 'شاركنا مقترحك لتطوير التطبيق', style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold)),
                onTap: () {
                  Navigator.pop(context);
                  _showFeedbackDialog();
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings_outlined, color: QalamColors.teal),
                title: Text(_isEnglish ? 'Settings' : 'الإعدادات', style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold)),
                onTap: () {
                  Navigator.pop(context);
                  _showSettingsDialog();
                },
              ),
              const Divider(color: QalamColors.sand),
              ListTile(
                leading: const Icon(Icons.admin_panel_settings, color: Colors.redAccent),
                title: Text(
                  _isEnglish ? 'Admin Portal Login' : 'تسجيل دخول المشرفين',
                  style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Text(_isEnglish ? 'Content and Question Banks' : 'لإدارة الأسئلة والمحتوى', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminLoginScreen()));
                },
              ),
            ],
          ),
        ),
        body: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            margin: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
            decoration: BoxDecoration(
              color: _navBarBg,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 5)),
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
                  _buildNavItem(Icons.map_outlined, _isEnglish ? 'Research' : 'دليل البحث', 0),
                  _buildNavItem(Icons.calendar_month, _isEnglish ? 'Routine' : 'تنظيم الوقت', 1),
                  _buildNavItem(Icons.emoji_events, _isEnglish ? 'Arena' : 'المسابقة', 2),
                  _buildNavItem(Icons.library_books, _isEnglish ? 'Q-Bank' : 'الأسئلة', 3),
                  _buildNavItem(Icons.smart_toy_outlined, _isEnglish ? 'Qalam AI' : 'قلم AI', 4),
                ],
              ),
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