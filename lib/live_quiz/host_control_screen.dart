import 'package:flutter/material.dart';
import '../theme/qalam_colors.dart';

class HostControlScreen extends StatefulWidget {
  const HostControlScreen({Key? key}) : super(key: key);

  @override
  State<HostControlScreen> createState() => _HostControlScreenState();
}

class _HostControlScreenState extends State<HostControlScreen> {
  bool _bankPrivacy = true; // مفعل افتراضياً كما في التصميم

  // قيم افتراضية للقوائم المنسدلة (محاكاة)
  String? _selectedBatch;
  String? _selectedSubject;
  String? _selectedLecture;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: QalamColors.teal,
      body: SafeArea(
        child: Column(
          children: [
            // 1. الشريط العلوي (Header)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  // الشعار الدائري الصغير
                  Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(
                      color: QalamColors.cream,
                      shape: BoxShape.circle,
                    ),
                    // قمنا بإزالة Icon هنا أيضاً
                  ),
                  const SizedBox(width: 12),
                  // النصوص
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'QALAM-Q',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      Text(
                        'Host Control',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // زر الإغلاق
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () {
                      // العودة أو إغلاق الشاشة
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 2. البطاقة الرئيسية مع التداخل الهندسي
            Expanded(
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  // نصف الدائرة العلوية مع أيقونة المنصة/المايك
                  Positioned(
                    top: 0,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        color: QalamColors.cream,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.topCenter,
                      padding: const EdgeInsets.only(top: 10),
                      child: const SizedBox(),
                    ),
                  ),

                  // البطاقة الكريمية الكبيرة
                  Container(
                    margin: const EdgeInsets.only(top: 40),
                    padding: const EdgeInsets.fromLTRB(24, 40, 24, 24), // مسافة علوية لاستيعاب التداخل
                    decoration: const BoxDecoration(
                      color: QalamColors.cream,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          // 3. بطاقة הـ PIN والـ Live Status (الرملية)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: QalamColors.sand,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              children: [
                                const Text(
                                  'SESSION PIN',
                                  style: TextStyle(
                                    color: QalamColors.teal,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.5,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.white54, width: 2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    '849  201',
                                    style: TextStyle(
                                      fontSize: 38,
                                      fontWeight: FontWeight.bold,
                                      color: QalamColors.teal,
                                      letterSpacing: 4,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                // حالة البث (Live Status)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.white54, width: 1.5),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: const [
                                          Icon(Icons.circle, color: Colors.red, size: 12),
                                          SizedBox(width: 8),
                                          Text('LIVE STATUS', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, fontSize: 12)),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: const [
                                          Icon(Icons.people_outline, color: QalamColors.teal, size: 18),
                                          SizedBox(width: 8),
                                          Text('0', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, fontSize: 16)),
                                          SizedBox(width: 4),
                                          Text('Joined', style: TextStyle(color: QalamColors.teal, fontSize: 14)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 30),

                          // 4. القوائم المنسدلة (Dropdowns)
                          _buildDropdown('Select Batch', 'Choose a Batch...', Icons.school_outlined, _selectedBatch),
                          _buildDropdown('Select Subject', 'Choose a Subject...', Icons.menu_book_outlined, _selectedSubject),
                          _buildDropdown('Select Lectures', 'Choose Lectures...', Icons.play_lesson_outlined, _selectedLecture),
                          const SizedBox(height: 20),

                          // 5. بطاقة الخصوصية (Bank Privacy)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.4),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: const [
                                      Text('Bank Privacy', style: TextStyle(fontWeight: FontWeight.bold, color: QalamColors.teal, fontSize: 16)),
                                      SizedBox(height: 4),
                                      Text(
                                        'Keep questions hidden from main bank until finished',
                                        style: TextStyle(color: QalamColors.teal, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                                // Checkbox بشكل دائري (كما في التصميم)
                                Transform.scale(
                                  scale: 1.2,
                                  child: Checkbox(
                                    value: _bankPrivacy,
                                    activeColor: Colors.green.shade600, // صار أخضر
                                    shape: const CircleBorder(),
                                    onChanged: (val) {
                                      setState(() {
                                        _bankPrivacy = val ?? true;
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // 6. زر بدء المسابقة
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: QalamColors.sand,
                                foregroundColor: QalamColors.teal,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.play_arrow_outlined, size: 28),
                              label: const Text(
                                'Start Competition',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              onPressed: () {
                                // دالة بدء المسابقة
                              },
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),

                  // علامة "Configuration" المتداخلة
                  Positioned(
                    top: 25,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color: QalamColors.sand,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Configuration',
                        style: TextStyle(
                          color: QalamColors.teal,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // دالة مساعدة لرسم القوائم المنسدلة بشكل موحد وجميل
  Widget _buildDropdown(String label, String hint, IconData icon, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: QalamColors.teal),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.bold, color: QalamColors.teal, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 0),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: QalamColors.teal, width: 1)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                hint: Text(hint, style: const TextStyle(color: QalamColors.teal, fontSize: 15)),
                value: value,
                icon: const Icon(Icons.keyboard_arrow_down, color: QalamColors.teal),
                items: const [], // سيتم تعبئتها لاحقاً من قاعدة البيانات
                onChanged: (val) {},
              ),
            ),
          ),
        ],
      ),
    );
  }
}