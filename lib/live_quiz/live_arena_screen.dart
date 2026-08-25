import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/qalam_colors.dart';

class LiveArenaScreen extends StatefulWidget {
  const LiveArenaScreen({Key? key}) : super(key: key);

  @override
  State<LiveArenaScreen> createState() => _LiveArenaScreenState();
}

class _LiveArenaScreenState extends State<LiveArenaScreen> {
  int? _selectedOption;

  // متغيرات المؤقت
  int _timeLeft = 15; // 15 ثانية للإجابة
  Timer? _timer;
  bool _isTimeUp = false;

  // بيانات السؤال (لاحقاً ستأتي من قاعدة البيانات)
  final String _questionText = 'A 55-year-old male presents with crushing substernal chest pain radiating to the left arm. An ECG shows ST elevation in leads V1-V4. Which coronary artery is most likely occluded?';

  final List<String> _options = [
    'Right Coronary Artery (RCA)',
    'Left Anterior Descending (LAD)',
    'Left Circumflex Artery (LCX)',
    'Posterior Descending Artery (PDA)',
  ];

  final int _correctIndex = 1; // الإجابة الصحيحة هي LAD

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() {
          _timeLeft--;
        });
      } else {
        _timer?.cancel();
        setState(() {
          _isTimeUp = true; // انتهى الوقت
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: QalamColors.teal,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // 1. الشريط العلوي (Header)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Icon(Icons.menu, color: Colors.white, size: 28),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: QalamColors.cream,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: QalamColors.sand,
                    child: Icon(Icons.person, color: QalamColors.teal),
                  ),
                ],
              ),
            ),

            // 2. شريط الصدارة اللحظي (Leaderboard Bar)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              color: QalamColors.sand,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildLeaderboardItem('1st', 'Dr. Ahmed', '4500 pt'),
                  const SizedBox(width: 16),
                  _buildLeaderboardItem('2nd', 'Dr. Sarah', '4200 pt'),
                ],
              ),
            ),

            // 3. المنطقة المتداخلة (المؤقت + بطاقة السؤال)
            Expanded(
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 45),
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: QalamColors.cream,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            decoration: BoxDecoration(
                              color: QalamColors.sand,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'CARDIOLOGY',
                              style: TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1),
                            ),
                          ),
                          const SizedBox(height: 20),

                          Text(
                            _questionText,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: QalamColors.teal, height: 1.4),
                          ),
                          const SizedBox(height: 30),

                          // الخيارات الأربعة
                          ...List.generate(_options.length, (index) {
                            final letters = ['A', 'B', 'C', 'D'];
                            final isSelected = _selectedOption == index;
                            final isCorrect = index == _correctIndex;

                            // منطق الألوان بعد انتهاء الوقت
                            Color bgColor = Colors.transparent;
                            Color borderColor = QalamColors.teal;

                            if (_isTimeUp) {
                              if (isCorrect) {
                                bgColor = Colors.green.shade100;
                                borderColor = Colors.green;
                              } else if (isSelected && !isCorrect) {
                                bgColor = Colors.red.shade100;
                                borderColor = Colors.red;
                              }
                            } else if (isSelected) {
                              bgColor = QalamColors.sand;
                              borderColor = QalamColors.teal;
                            }

                            return GestureDetector(
                              onTap: () {
                                if (!_isTimeUp) {
                                  setState(() {
                                    _selectedOption = index;
                                  });
                                }
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: bgColor,
                                  border: Border.all(color: borderColor, width: isSelected || (_isTimeUp && isCorrect) ? 2 : 1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      letters[index],
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: _isTimeUp && isCorrect ? Colors.green : (_isTimeUp && isSelected && !isCorrect ? Colors.red : QalamColors.teal.withOpacity(isSelected ? 1.0 : 0.6)),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Text(
                                        _options[index],
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: _isTimeUp && isCorrect ? Colors.green.shade700 : (_isTimeUp && isSelected && !isCorrect ? Colors.red.shade700 : QalamColors.teal),
                                        ),
                                      ),
                                    ),
                                    if (_isTimeUp && isCorrect) const Icon(Icons.check_circle, color: Colors.green),
                                    if (_isTimeUp && isSelected && !isCorrect) const Icon(Icons.cancel, color: Colors.red),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),

                  // المؤقت الدائري
                  Positioned(
                    top: 5,
                    child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        color: _timeLeft <= 5 ? Colors.red.shade100 : QalamColors.cream,
                        shape: BoxShape.circle,
                        border: Border.all(color: _timeLeft <= 5 ? Colors.red : QalamColors.teal, width: 4),
                      ),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$_timeLeft',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: _timeLeft <= 5 ? Colors.red : QalamColors.teal,
                              height: 1.0,
                            ),
                          ),
                          Text(
                            'SEC',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: _timeLeft <= 5 ? Colors.red : QalamColors.teal,
                            ),
                          ),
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
      // الشريط السفلي (Bottom Navigation) بالهوية الجديدة
      bottomNavigationBar: Container(
        color: QalamColors.cream, // تم تغيير الخلفية إلى الكريمي
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavIcon(Icons.home_outlined, 'Home', false),
              _buildNavIcon(Icons.history, 'History', false),

              // الزر المفعل (Leaderboard)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                decoration: BoxDecoration(
                  color: QalamColors.sand.withOpacity(0.4), // خلفية رملية خفيفة للزر المفعل
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.leaderboard_outlined, color: QalamColors.teal), // أيقونة باللون الزيتي
                    SizedBox(height: 4),
                    Text('Leaderboard', style: TextStyle(color: QalamColors.teal, fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),

              _buildNavIcon(Icons.person_outline, 'Profile', false),
            ],
          ),
        ),
      ),
    );
  }

  // دالة شريط الصدارة (موجودة لديك مسبقا)
  Widget _buildLeaderboardItem(String rank, String name, String points) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: QalamColors.teal, width: 1)),
          child: Text(rank, style: const TextStyle(fontSize: 10, color: QalamColors.teal, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 6),
        Text(name, style: const TextStyle(color: QalamColors.teal, fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(width: 4),
        Text(points, style: const TextStyle(color: QalamColors.teal, fontSize: 13)),
      ],
    );
  }

  // دالة الأيقونات المحدثة لتتناسب مع الخلفية الكريمية
  Widget _buildNavIcon(IconData icon, String label, bool isActive) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: QalamColors.teal.withOpacity(0.6)), // الأيقونات غير المفعلة بزيتي باهت
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: QalamColors.teal.withOpacity(0.6), fontSize: 10, fontWeight: FontWeight.w500)),
      ],
    );
  }
}