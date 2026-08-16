import 'package:flutter/material.dart';

class StudentStatsScreen extends StatelessWidget {
  const StudentStatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Performance', style: TextStyle(color: Color(0xFF2D2A4A), fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('Your progress across all courses', style: TextStyle(color: Colors.grey, fontSize: 14)),
              const SizedBox(height: 24),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('COURSE ACCURACY', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildAccuracyCircle(value: 0.78, label: 'Org. Chem I', color: const Color(0xFF6A60A9)),
                        _buildAccuracyCircle(value: 0.64, label: 'Neurophysio', color: const Color(0xFFB3A6D4)),
                        _buildAccuracyCircle(value: 0.89, label: 'Macro', color: Colors.teal.shade300),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('ORG. CHEM — BY TOPIC', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8E5F6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text('Accuracy %', style: TextStyle(color: Color(0xFF6A60A9), fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 150,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _buildBar(height: 120, label: 'Alkanes', color: const Color(0xFF6A60A9)),
                          _buildBar(height: 80, label: '', color: const Color(0xFFB3A6D4)),
                          _buildBar(height: 100, label: 'Mechanisms', color: const Color(0xFF6A60A9)),
                          _buildBar(height: 130, label: '', color: Colors.teal.shade300),
                          _buildBar(height: 70, label: 'Spectroscopy', color: Colors.orange.shade300),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // NEEDS REVIEW
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('NEEDS REVIEW', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                        Icon(Icons.trending_down, color: Colors.redAccent, size: 16),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildNeedsReviewItem(title: 'R/S Configuration', subtitle: 'L02 — Stereochemistry Basics', tag: 'Weak', isWeak: true),
                    const SizedBox(height: 16),
                    _buildNeedsReviewItem(title: 'IR Spectroscopy', subtitle: 'L05 — IR Spectroscopy', tag: 'Weak', isWeak: true),
                    const SizedBox(height: 16),
                    _buildNeedsReviewItem(title: 'Reaction energy diagrams', subtitle: 'L04 — Substitution Reactions', tag: 'Review', isWeak: false),
                    const SizedBox(height: 16),
                    _buildNeedsReviewItem(title: 'Conformational analysis', subtitle: 'L02 — Stereochemistry Basics', tag: 'Review', isWeak: false),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccuracyCircle({required double value, required String label, required Color color}) {
    return Column(
      children: [
        SizedBox(
          width: 60,
          height: 60,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: value,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(color),
                strokeWidth: 6,
              ),
              Center(
                child: Text(
                  '${(value * 100).toInt()}%',
                  style: const TextStyle(color: Color(0xFF2D2A4A), fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }

  Widget _buildBar({required double height, required String label, required Color color}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 20,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        if (label.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10)),
        ]
      ],
    );
  }

  Widget _buildNeedsReviewItem({required String title, required String subtitle, required String tag, required bool isWeak}) {
    return Row(
      children: [
        Icon(Icons.circle, color: isWeak ? Colors.redAccent : Colors.orangeAccent, size: 8),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Color(0xFF2D2A4A), fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isWeak ? Colors.red[50] : Colors.orange[50],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(tag, style: TextStyle(color: isWeak ? Colors.red : Colors.orange, fontSize: 10, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
