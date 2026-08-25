import 'package:flutter/material.dart';
import '../services/competition_service.dart';
import 'quiz_screen.dart';

class BankCategoryScreen extends StatefulWidget {
  final String studentName;

  const BankCategoryScreen({super.key, required this.studentName});

  @override
  State<BankCategoryScreen> createState() => _BankCategoryScreenState();
}

class _BankCategoryScreenState extends State<BankCategoryScreen> {
  final CompetitionService _competitionService = CompetitionService();

  List<Map<String, dynamic>> _sectors = [];
  List<Map<String, dynamic>> _colleges = [];
  List<Map<String, dynamic>> _levels = [];
  List<Map<String, dynamic>> _subjects = [];

  String? _selectedSectorId;
  String? _selectedCollegeId;
  String? _selectedLevelId;
  String? _selectedSubjectId;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSectors();
  }

  Future<void> _loadSectors() async {
    final sectors = await _competitionService.getSectors();
    setState(() {
      _sectors = sectors;
      _isLoading = false;
    });
  }

  Future<void> _loadColleges(String sectorId) async {
    final colleges = await _competitionService.getColleges(sectorId);
    setState(() {
      _colleges = colleges;
      _selectedCollegeId = null;
      _levels.clear();
      _selectedLevelId = null;
      _subjects.clear();
      _selectedSubjectId = null;
    });
  }

  Future<void> _loadLevels(String collegeId) async {
    final levels = await _competitionService.getLevels(collegeId);
    setState(() {
      _levels = levels;
      _selectedLevelId = null;
      _subjects.clear();
      _selectedSubjectId = null;
    });
  }

  Future<void> _loadSubjects(String levelId) async {
    final subjects = await _competitionService.getSubjects(levelId);
    setState(() {
      _subjects = subjects;
      _selectedSubjectId = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF145A5C),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'بنك الأسئلة المصنف',
          style: TextStyle(color: Color(0xFFE9E5D9), fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFDCCDB7)))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildDropdown(
              label: 'القطاع التعليمي',
              value: _selectedSectorId,
              items: _sectors,
              onChanged: (val) {
                setState(() {
                  _selectedSectorId = val;
                });
                if (val != null) _loadColleges(val);
              },
            ),
            const SizedBox(height: 15),

            if (_colleges.isNotEmpty)
              _buildDropdown(
                label: 'الكلية / الفرع',
                value: _selectedCollegeId,
                items: _colleges,
                onChanged: (val) {
                  setState(() {
                    _selectedCollegeId = val;
                  });
                  if (val != null) _loadLevels(val);
                },
              ),
            const SizedBox(height: 15),

            if (_levels.isNotEmpty)
              _buildDropdown(
                label: 'المستوى الدراسي',
                value: _selectedLevelId,
                items: _levels,
                onChanged: (val) {
                  setState(() {
                    _selectedLevelId = val;
                  });
                  if (val != null) _loadSubjects(val);
                },
              ),
            const SizedBox(height: 15),

            if (_subjects.isNotEmpty)
              _buildDropdown(
                label: 'المادة / المساق',
                value: _selectedSubjectId,
                items: _subjects,
                onChanged: (val) {
                  setState(() {
                    _selectedSubjectId = val;
                  });
                },
              ),
            const SizedBox(height: 40),

            if (_selectedSubjectId != null)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDCCDB7),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: () {
                  // لاحقاً هنا سنمرر الـ subjectId لجلب الاختبارات الخاصة بهذه المادة تحديداً
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => QuizScreen(
                        roomId: 'bank_mode', // معرف مؤقت لنمط البنك
                        studentName: widget.studentName,
                      ),
                    ),
                  );
                },
                child: const Text(
                  'عرض المحاضرات وبدء الاختبار',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF145A5C),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<Map<String, dynamic>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE9E5D9),
        borderRadius: BorderRadius.circular(15),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(label, style: const TextStyle(color: Color(0xFF145A5C), fontWeight: FontWeight.bold)),
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF145A5C)),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item['id'].toString(),
              child: Text(item['name'].toString(), style: const TextStyle(color: Color(0xFF145A5C), fontWeight: FontWeight.bold)),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}