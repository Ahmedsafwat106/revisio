import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

class InstructorExamsScreen extends StatelessWidget {
  const InstructorExamsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundLight,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text('Create Exam', style: AppTextStyles.heading2),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('EXAM TITLE', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F0F8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextFormField(
                  initialValue: 'Midterm Exam — Chapters 1-4',
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                  style: AppTextStyles.bodyMedium,
                ),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('SELECT QUESTIONS', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                  Text('0 selected - 0 pts', style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF6B65A3), fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 16),
              _buildQuestionItem(
                question: 'Assign R/S configuration to each stereocenter in (2R,3S)-2-bromo-3-chlorobutane.',
                type: 'Essay',
                difficulty: 'Hard',
                points: '8 pts',
                difficultyColor: const Color(0xFFE57373),
              ),
              _buildQuestionItem(
                question: 'What is the degree of unsaturation for C6H10O?',
                type: 'MCQ',
                difficulty: 'Medium',
                points: '3 pts',
                difficultyColor: const Color(0xFFD4B483),
              ),
              _buildQuestionItem(
                question: 'SN2 reactions proceed with inversion of configuration at the carbon center.',
                type: 'True/False',
                difficulty: 'Easy',
                points: '2 pts',
                difficultyColor: AppColors.success,
              ),
              const SizedBox(height: 120), // Padding for sticky button + nav bar
            ],
          ),
          Positioned(
            bottom: 24, // above the custom nav bar which is 24+ padding
            left: 20,
            right: 20,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFEFEDF5), // Disabled looking button
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                'Select questions to continue',
                textAlign: TextAlign.center,
                style: AppTextStyles.button.copyWith(
                  color: const Color(0xFFB0ACCB),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionItem({
    required String question,
    required String type,
    required String difficulty,
    required String points,
    required Color difficultyColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 2, right: 12),
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F0F8),
              borderRadius: BorderRadius.circular(4),
            ),
          ), // Checkbox mock
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(question, style: AppTextStyles.bodyMedium),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildBadge(type, Colors.grey.shade200, AppColors.textSecondary),
                    const SizedBox(width: 8),
                    _buildBadge(difficulty, difficultyColor.withOpacity(0.1), difficultyColor),
                    const SizedBox(width: 8),
                    Text(points, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text, style: AppTextStyles.bodySmall.copyWith(color: textColor, fontWeight: FontWeight.bold)),
    );
  }
}
