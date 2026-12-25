import 'package:flutter/material.dart';
import '../core/rewards.dart';
import 'brand.dart';
import 'prize_image.dart';

/// بطاقة السحب والنقاط أعلى المتجر
class RewardsBanner extends StatelessWidget {
  const RewardsBanner({super.key, required this.rewards});
  final Future<({int points, int tickets})> rewards;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(8, 8, 14, 8),
        decoration: BoxDecoration(
          gradient: cardGradient,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: gold),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'اشترِ عطرك وادخل السحب على',
                    style: TextStyle(color: Colors.white),
                  ),
                  const Text(
                    Rewards.prize,
                    style: TextStyle(color: lightGold, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  FutureBuilder<({int points, int tickets})>(
                    future: rewards,
                    builder: (_, snap) => Text(
                      'نقاطك: ${snap.data?.points ?? 0} • تذاكرك: ${snap.data?.tickets ?? 0}',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            const PrizeImage(width: 84, height: 112, alignment: Alignment(0, -0.1)),
          ],
        ),
      );
}
