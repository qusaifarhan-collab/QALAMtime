import 'package:flutter/material.dart';
import '../theme/qalam_colors.dart';

class StudentJoinScreen extends StatefulWidget {
  const StudentJoinScreen({Key? key}) : super(key: key);

  @override
  State<StudentJoinScreen> createState() => _StudentJoinScreenState();
}

class _StudentJoinScreenState extends State<StudentJoinScreen> {
  bool _saveProfile = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: QalamColors.teal, // لون الخلفية الأساسي
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 1. الشعار الدائري في الأعلى
              // استبدل الكود القديم بهذا الكود ليصبح فارغاً تماماً
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: QalamColors.cream, // لون الهوية الكريمي
                  shape: BoxShape.circle,
                  border: Border.all(color: QalamColors.teal, width: 3), // حدود الهوية
                ),
                // هنا كان يوجد Icon، قمنا بإزالته ليكون المكان جاهزاً للشعار
              ),
              const SizedBox(height: 20),

              // 2. البطاقة الرئيسية (الكريمية)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: QalamColors.cream,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // العناوين
                    const Center(
                      child: Text(
                        'Student Profile',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: QalamColors.teal,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Center(
                      child: Text(
                        'Configure your diagnostic details',
                        style: TextStyle(
                          fontSize: 14,
                          color: QalamColors.teal,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // حقول الإدخال
                    _buildInputField('FULL NAME', 'e.g. Dr. John Doe'),
                    _buildInputField('UNIVERSITY', 'e.g. Central Medical University'),
                    _buildInputField('FACULTY', 'Medicine'),
                    _buildInputField('BATCH / LEVEL', '2024 / Year 4'),

                    // زر حفظ الملف الشخصي (Checkbox)
                    Row(
                      children: [
                        Checkbox(
                          value: _saveProfile,
                          activeColor: QalamColors.teal,
                          onChanged: (val) {
                            setState(() {
                              _saveProfile = val ?? false;
                            });
                          },
                        ),
                        const Text(
                          'Save profile for future quizzes',
                          style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // 3. بطاقة الـ PIN (الرملية)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: QalamColors.sand,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Enter Competition PIN',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: QalamColors.teal,
                            ),
                          ),
                          const SizedBox(height: 16),
                          // حقل إدخال الـ PIN
                          TextField(
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 8,
                              color: QalamColors.teal,
                            ),
                            decoration: const InputDecoration(
                              hintText: '000 000',
                              hintStyle: TextStyle(color: Colors.black26),
                              border: InputBorder.none,
                            ),
                          ),
                          const Divider(color: QalamColors.teal, thickness: 1),
                          const SizedBox(height: 16),
                          // زر الانضمام
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: QalamColors.teal, width: 2),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              onPressed: () {
                                // وظيفة زر الانضمام (سنربطها لاحقاً)
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Text(
                                    'Join Room ',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: QalamColors.teal,
                                    ),
                                  ),
                                  Icon(Icons.arrow_forward, color: QalamColors.teal),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // دالة مساعدة لرسم حقول الإدخال بشكل متكرر ونظيف
  Widget _buildInputField(String label, String hint) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: QalamColors.teal,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            style: const TextStyle(color: QalamColors.teal),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.teal.withOpacity(0.5)),
              filled: true,
              fillColor: QalamColors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}