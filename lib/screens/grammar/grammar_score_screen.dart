import 'package:flutter/material.dart';

/// Port of the `ScoreScreen` component inside `src/pages/GrammarPage.jsx`.
class GrammarScoreScreen extends StatelessWidget {
  final int score;
  final int total;
  final VoidCallback onRestart;

  const GrammarScoreScreen({
    super.key,
    required this.score,
    required this.total,
    required this.onRestart,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0 : ((score / total) * 100).round();
    final message = pct == 100
        ? 'Hoàn hảo! 🎉'
        : pct >= 70
            ? 'Tốt lắm! Tiếp tục nhé 👏'
            : 'Cố lên, ôn thêm và thử lại!';

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 110,
              height: 110,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: Colors.indigo.shade100, shape: BoxShape.circle),
              child: Icon(Icons.emoji_events, size: 52, color: Colors.indigo.shade500),
            ),
            const SizedBox(height: 24),
            Text('$score/$total',
                style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(message, style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
            const SizedBox(height: 28),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ElevatedButton.icon(
                  onPressed: onRestart,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Làm lại'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    shape:
                        RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.of(context).popUntil((route) => route.isFirst),
                  icon: const Icon(Icons.arrow_back, size: 16),
                  label: const Text('Về trang chủ'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey.shade700,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    shape:
                        RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
