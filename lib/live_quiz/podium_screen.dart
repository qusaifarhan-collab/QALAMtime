import 'package:flutter/material.dart';
import '../theme/qalam_colors.dart';

class PodiumScreen extends StatelessWidget {
  const PodiumScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: QalamColors.teal,
      body: SafeArea(
        child: Column(
          children: [
            // 1. الدائرة العلوية (فارغة للشعار) مع نص "Competition Finished"
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: 200,
                  decoration: const BoxDecoration(
                    color: QalamColors.cream,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(150),
                      bottomRight: Radius.circular(150),
                    ),
                  ),
                ),
                Column(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: QalamColors.teal,
                        shape: BoxShape.circle,
                        border: Border.all(color: QalamColors.sand, width: 3),
                      ),
                      // جاهز لوضع الشعار هنا
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Competition\nFinished!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: QalamColors.teal.withOpacity(0.1), // لون باهت كما في التصميم
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const Spacer(),

            // 2. منصة التتويج الثلاثية (Podium)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // المركز الثاني (يسار)
                  _buildPodiumCard(
                    rank: '2',
                    name: 'Sarah J.',
                    points: '8,450 pts',
                    height: 180,
                    isWinner: false,
                  ),
                  const SizedBox(width: 12),
                  // المركز الأول (وسط)
                  _buildPodiumCard(
                    rank: '1',
                    name: 'Dr. Chen',
                    points: '10,200 pts',
                    height: 240,
                    isWinner: true,
                    extraInfo: '0.8s avg',
                  ),
                  const SizedBox(width: 12),
                  // المركز الثالث (يمين)
                  _buildPodiumCard(
                    rank: '3',
                    name: 'Alex M.',
                    points: '7,900 pts',
                    height: 150,
                    isWinner: false,
                  ),
                ],
              ),
            ),

            const Spacer(),

            // 3. النص السفلي والزر
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                children: [
                  const Text(
                    'Questions have been published to the\nQuestion Bank.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: QalamColors.sand,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        // العودة للصفحة الرئيسية
                      },
                      child: const Text(
                        'Exit to Home',
                        style: TextStyle(
                          color: QalamColors.teal,
                          fontSize: 18,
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

  // دالة بناء بطاقة كل مركز
  Widget _buildPodiumCard({
    required String rank,
    required String name,
    required String points,
    required double height,
    required bool isWinner,
    String? extraInfo,
  }) {
    return Container(
      width: 100,
      height: height,
      decoration: BoxDecoration(
        color: QalamColors.cream,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          // رقم المركز (الدائرة العلوية)
          Positioned(
            top: -20,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: QalamColors.cream,
                shape: BoxShape.circle,
                border: Border.all(color: QalamColors.teal, width: 2),
              ),
              alignment: Alignment.center,
              child: Text(
                rank,
                style: const TextStyle(
                  color: QalamColors.teal,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ),

          // المحتوى الداخلي
          Padding(
            padding: const EdgeInsets.only(top: 30, bottom: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // صورة وهمية (أيقونة)
                CircleAvatar(
                  radius: isWinner ? 30 : 25,
                  backgroundColor: QalamColors.teal,
                  child: const Icon(Icons.person, color: QalamColors.cream),
                ),
                const Spacer(),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: QalamColors.teal,
                    fontWeight: FontWeight.bold,
                    fontSize: isWinner ? 18 : 14,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  points,
                  style: TextStyle(
                    color: QalamColors.teal.withOpacity(0.8),
                    fontSize: isWinner ? 14 : 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (extraInfo != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: QalamColors.sand,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      extraInfo,
                      style: const TextStyle(
                        color: QalamColors.teal,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }
}