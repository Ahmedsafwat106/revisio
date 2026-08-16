import 'package:flutter/material.dart';

class AnimatedProgressRing extends StatelessWidget {
  final double targetValue;
  final double strokeWidth;
  final Color activeColor;
  final Color backgroundColor;
  final Duration duration;

  const AnimatedProgressRing({
    super.key,
    required this.targetValue,
    this.strokeWidth = 8.0,
    this.activeColor = const Color(0xFF6A60A9),
    this.backgroundColor = const Color(0xFFF3F0F8),
    this.duration = const Duration(milliseconds: 800),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: targetValue),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            CircularProgressIndicator(
              value: 1.0,
              strokeWidth: strokeWidth,
              color: backgroundColor,
            ),
            CircularProgressIndicator(
              value: value.clamp(0.0, 1.0),
              strokeWidth: strokeWidth,
              color: activeColor,
              strokeCap: StrokeCap.round,
            ),
            Text(
              '${(value * 100).toInt()}%',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        );
      },
    );
  }
}
