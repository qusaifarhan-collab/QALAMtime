import 'package:flutter/material.dart';
import '../theme/qalam_colors.dart';
// import '../services/competition_service.dart'; // قم بتفعيله لاحقاً عند ربط قاعدة البيانات
import 'package:flutter/material.dart';
import '../theme/qalam_colors.dart'; // إضافة النقطتين للرجوع للخلف

class HostControlScreen extends StatefulWidget {
  const HostControlScreen({super.key});

  @override
  State<HostControlScreen> createState() => _HostControlScreenState();
}

class _HostControlScreenState extends State<HostControlScreen> {
  String? _pinCode = "849 201"; // رقم تجريبي للشكل
  int _joinedCount = 0;
  bool _bankPrivacy = true; // زر إخفاء الأسئلة من البنك

  String? selectedBatch;
  String? selectedSubject;
  String? selectedLecture;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr, // ليتطابق مع تصميمك الإنجليزي في الصورة
      child: Scaffold(
        backgroundColor: QalamColors.teal,
        appBar: AppBar(
          backgroundColor: QalamColors.teal,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close, color: QalamColors.cream),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Column(
            children: [
              Text('QALAM-Q', style: TextStyle(color: QalamColors.cream, fontWeight: FontWeight.bold, fontSize: 18)),
              Text('Host Control', style: TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          child: Column(
            children: [
              // علامة التبويب العلوية (Configuration)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                decoration: const BoxDecoration(
                  color: QalamColors.sand,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(15), topRight: Radius.circular(15)),
                ),
                child: const Text('Configuration', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold)),
              ),

              // الكرت الرئيسي (الخلفية الكريمية)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: QalamColors.cream,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                    topLeft: Radius.circular(20),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // قسم الـ PIN والـ Live Status
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          border: Border.all(color: QalamColors.sand, width: 2),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          children: [
                            const Text('SESSION PIN', style: TextStyle(color: QalamColors.teal, letterSpacing: 2, fontWeight: FontWeight.bold, fontSize: 12)),
                            const SizedBox(height: 10),
                            Text(
                              _pinCode ?? '--- ---',
                              style: const TextStyle(fontSize: 45, fontWeight: FontWeight.bold, color: QalamColors.teal, letterSpacing: 4),
                            ),
                            const SizedBox(height: 15),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: QalamColors.sand),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.circle, color: Colors.red, size: 12),
                                  const SizedBox(width: 8),
                                  const Text('LIVE STATUS', style: TextStyle(color: QalamColors.teal, fontSize: 12, fontWeight: FontWeight.bold)),
                                  const SizedBox(width: 15),
                                  Icon(Icons.people, color: QalamColors.teal.withOpacity(0.7), size: 16),
                                  const SizedBox(width: 5),
                                  Text('$_joinedCount Joined', style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // القوائم المنسدلة
                    _buildLabel('Select Batch', Icons.school_outlined),
                    _buildDropdown('Choose a Batch...'),
                    const SizedBox(height: 20),

                    _buildLabel('Select Subject', Icons.menu_book_outlined),
                    _buildDropdown('Choose a Subject...'),
                    const SizedBox(height: 20),

                    _buildLabel('Select Lectures', Icons.play_lesson_outlined),
                    _buildDropdown('Choose Lectures...'),
                    const SizedBox(height: 30),

                    // خيار الخصوصية (إخفاء الأسئلة من البنك العام)
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: QalamColors.teal.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Bank Privacy', style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, fontSize: 16)),
                                SizedBox(height: 4),
                                Text('Keep questions hidden from main bank until finished', style: TextStyle(color: QalamColors.teal, fontSize: 12)),
                              ],
                            ),
                          ),
                          Checkbox(
                            value: _bankPrivacy,
                            activeColor: Colors.blue.shade700,
                            onChanged: (val) {
                              setState(() {
                                _bankPrivacy = val!;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),

                    // زر البدء
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // دالة بدء المسابقة
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: QalamColors.sand,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                        icon: const Icon(Icons.play_arrow_outlined, color: QalamColors.teal, size: 28),
                        label: const Text(
                          'Start Competition',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: QalamColors.teal),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: QalamColors.teal.withOpacity(0.7)),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(color: QalamColors.teal, fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildDropdown(String hint) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.black12, width: 2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(hint, style: TextStyle(color: QalamColors.teal.withOpacity(0.5), fontSize: 14)),
          const Icon(Icons.keyboard_arrow_down, color: QalamColors.teal),
        ],
      ),
    );
  }
}