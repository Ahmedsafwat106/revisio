import 'package:flutter/material.dart';
import '../utils/course_color.dart';

class InitialsAvatar extends StatelessWidget {
  final String name;
  final double radius;

  const InitialsAvatar({
    super.key,
    required this.name,
    this.radius = 24.0,
  });

  String _getInitials(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.isEmpty || words.first.isEmpty) return '?';
    
    if (words.length == 1) {
      return words.first.substring(0, 1).toUpperCase();
    }
    return '${words.first.substring(0, 1).toUpperCase()}${words.last.substring(0, 1).toUpperCase()}';
  }

  Color _getBackgroundColor(String seed) {
    // Reuse the same logic but seed is the name
    return CourseColorPalette.forCourseId(seed);
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: _getBackgroundColor(name),
      child: Text(
        _getInitials(name),
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.8,
        ),
      ),
    );
  }
}
