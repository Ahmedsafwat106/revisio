import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class CourseColorPalette {
  static const List<Color> _palette = [
    AppColors.primary,
    AppColors.secondary,
    AppColors.warning,
    AppColors.success,
    Color(0xFF8B5CF6), // extra violet
    Color(0xFF0EA5E9), // extra sky blue
  ];

  static Color forCourseId(String courseId) {
    final index = courseId.hashCode.abs() % _palette.length;
    return _palette[index];
  }
}
