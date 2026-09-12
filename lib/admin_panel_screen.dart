import 'package:flutter/material.dart';
import 'academic_structure_screen.dart';
import 'general_education_structure_screen.dart';
import 'screens/host_control_screen.dart';
import 'theme/qalam_colors.dart';

class AdminPanelScreen extends StatefulWidget {
  final String scope;
  final String adminEmail;

  const AdminPanelScreen({
    super.key,
    required this.scope,
    required this.adminEmail,
  });

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  int _currentIndex = 0;

  bool get _isUniversity =>
      widget.scope == 'university' || widget.scope == 'all';

  bool get _isGeneralEducation =>
      widget.scope == 'general_education' || widget.scope == 'all';

  String get _scopeLabel {
    switch (widget.scope) {
      case 'university':
        return 'مشرف جامعي';
      case 'general_education':
        return 'مشرف تعليم عام وقبول';
      default:
        return 'مشرف';
    }
  }

  List<Widget> get _tabs {
    final tabs = <Widget>[];
    if (_isUniversity) {
      tabs.add(
        const AcademicStructureScreen(
          level: AcademicLevel.university,
          parentTitle: 'الهيكل الجامعي',
          embedded: true,
        ),
      );
    }
    if (_isGeneralEducation) {
      tabs.add(
        const GeneralEducationStructureScreen(
          level: GeneralEducationLevel.track,
          parentTitle: 'التعليم العام والقبول',
          embedded: true,
        ),
      );
    }
    tabs.add(const HostControlScreen());
    return tabs;
  }

  List<BottomNavigationBarItem> get _navItems {
    final items = <BottomNavigationBarItem>[];
    if (_isUniversity) {
      items.add(
        const BottomNavigationBarItem(
          icon: Icon(Icons.account_balance),
          label: 'الجامعات',
        ),
      );
    }
    if (_isGeneralEducation) {
      items.add(
        const BottomNavigationBarItem(
          icon: Icon(Icons.school),
          label: 'التعليم العام',
        ),
      );
    }
    items.add(
      const BottomNavigationBarItem(
        icon: Icon(Icons.live_tv),
        label: 'المسابقات الحية',
      ),
    );
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _tabs;

    return Scaffold(
      backgroundColor: QalamColors.teal,
      appBar: AppBar(
        title: Text(
          'لوحة المشرف — $_scopeLabel',
          style: const TextStyle(
            color: QalamColors.cream,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Center(
              child: Text(
                widget.adminEmail,
                style: const TextStyle(color: QalamColors.sand, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(index: _currentIndex, children: tabs),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: QalamColors.cream,
        selectedItemColor: QalamColors.teal,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: _navItems,
      ),
    );
  }
}
