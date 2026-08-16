import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

class InstructorReviewScreen extends StatelessWidget {
  const InstructorReviewScreen({super.key});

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
        title: Text('Question Review', style: AppTextStyles.heading2),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () {},
            child: Text('View Bank ->', style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF6B65A3))),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildQuestionCard(
            type: 'Essay',
            difficulty: 'Hard',
            topic: 'L03',
            points: '10 pts',
            question: 'Describe the SN1 mechanism and explain why tertiary substrates react faster than primary ones.',
            options: null,
            difficultyColor: const Color(0xFFE57373),
          ),
          const SizedBox(height: 16),
          _buildQuestionCard(
            type: 'True/False',
            difficulty: 'Easy',
            topic: 'L02',
            points: '2 pts',
            question: 'True or False: Enantiomers always have different melting points.',
            options: [
              {'text': 'A  True', 'isCorrect': false},
              {'text': 'B  False', 'isCorrect': true},
            ],
            difficultyColor: AppColors.success,
          ),
          const SizedBox(height: 16),
          _buildQuestionCard(
            type: 'MCQ',
            difficulty: 'Medium',
            topic: 'L03',
            points: '4 pts',
            question: 'Which reagent converts an alkyl halide to an alkene via E2 elimination?',
            options: [
              {'text': 'A  NaOH / H2O', 'isCorrect': false},
              {'text': 'B  NaOEt / EtOH', 'isCorrect': true},
            ],
            difficultyColor: const Color(0xFFD4B483),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildQuestionCard({
    required String type,
    required String difficulty,
    required String topic,
    required String points,
    required String question,
    List<Map<String, dynamic>>? options,
    required Color difficultyColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildBadge(type, Colors.grey.shade200, AppColors.textSecondary),
              const SizedBox(width: 8),
              _buildBadge(difficulty, difficultyColor.withOpacity(0.1), difficultyColor),
              const SizedBox(width: 8),
              Text('$topic - $points', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 16),
          Text(question, style: AppTextStyles.bodyLarge),
          const SizedBox(height: 16),
          if (options != null) ...[
            ...options.map((opt) => _buildOption(opt['text'], opt['isCorrect'])),
            const SizedBox(height: 16),
          ],
          Row(
            children: [
              Expanded(child: _buildActionBtn('Approve', AppColors.success.withOpacity(0.1), AppColors.success, Icons.check_circle_outline)),
              const SizedBox(width: 8),
              Expanded(child: _buildActionBtn('Reject', Colors.red.withOpacity(0.1), Colors.red, Icons.cancel_outlined)),
              const SizedBox(width: 8),
              Expanded(child: _buildActionBtn('Edit', const Color(0xFFF3F0F8), const Color(0xFF6B65A3), Icons.edit_outlined)),
            ],
          )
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

  Widget _buildOption(String text, bool isCorrect) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isCorrect ? AppColors.success.withOpacity(0.1) : const Color(0xFFF3F0F8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(text, style: AppTextStyles.bodyMedium.copyWith(color: isCorrect ? AppColors.success : AppColors.textPrimary)),
          if (isCorrect) const Icon(Icons.check, color: AppColors.success, size: 16),
        ],
      ),
    );
  }

  Widget _buildActionBtn(String label, Color bgColor, Color textColor, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: textColor, size: 16),
          const SizedBox(width: 4),
          Text(label, style: AppTextStyles.bodySmall.copyWith(color: textColor, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
