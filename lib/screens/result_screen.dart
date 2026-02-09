import 'package:flutter/material.dart';

class ResultScreen extends StatelessWidget {
  final int correctAnswers;
  final int totalQuestions;
  final int score;
  final int maxScore;
  final bool isExamMode;

  const ResultScreen({
    super.key,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.score,
    required this.maxScore,
    required this.isExamMode,
  });

  bool get passed {
    // Basic German driving exam logic:
    // Max 10 error points allowed.
    // However, 2 questions with 5 points wrong = fail (10 points).
    // For simplicity, let's say: Error Points <= 10 is PASS.
    // Score here is "Points obtained" vs "Max Points".
    // Let's calculate Error Points instead.
    int errorPoints = maxScore - score;
    return errorPoints <= 10;
  }

  @override
  Widget build(BuildContext context) {
    // If it's just practice, we don't strictly "Fail".
    final isSuccess = !isExamMode || passed;
    final color = isSuccess ? Colors.green : Colors.red;
    final icon = isSuccess ? Icons.emoji_events : Icons.sentiment_dissatisfied;
    final title = isSuccess ? 'Congratulations!' : 'Exam Failed';
    final message = isSuccess
        ? 'You have passed the ${isExamMode ? "exam" : "practice"}!'
        : 'You accumulated too many error points.';

    return Scaffold(
      appBar: AppBar(title: const Text('Result')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 80, color: color),
              const SizedBox(height: 24),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 48),
              _buildStatCard(
                context,
                'Questions',
                '$totalQuestions',
              ), // Removed total answered
              const SizedBox(height: 16),
              _buildStatCard(context, 'Correct Answers', '$correctAnswers'),
              const SizedBox(height: 16),
              _buildStatCard(
                context,
                'Error Points',
                '${maxScore - score}',
              ), // Showing Error Points
              const SizedBox(height: 48),
              FilledButton.icon(
                onPressed: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                icon: const Icon(Icons.home),
                label: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
