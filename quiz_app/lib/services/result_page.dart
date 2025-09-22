import 'package:flutter/material.dart';
import 'catagorypicker.dart';
import 'main_ui.dart';

class ResultPage extends StatelessWidget {
  final String category;
  final int total;
  final int score;

  const ResultPage({
    super.key,
    required this.category,
    required this.total,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (score / total * 100).toStringAsFixed(0);

    return OrangeScaffold(
      showBack: false,
      title: 'Result',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 16),
          Center(
            child: Text(
              category,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [BoxShadow(blurRadius: 16, offset: Offset(0, 6), color: Color(0x1A000000))],
            ),
            child: Column(
              children: [
                const Text('Your Score', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text('$score / $total', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text('$percent%', style: const TextStyle(fontSize: 16, color: Colors.black54)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: const Color(0xFFE46424),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () => Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const CatagoryPicker()),
                    (route) => false,
                  ),
                  child: const Text('Back to Categories'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
