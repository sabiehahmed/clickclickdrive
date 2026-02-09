import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../providers/quiz_provider.dart';
import '../providers/ai_provider.dart'; // Import AIProvider
import 'result_screen.dart'; // Import ResultScreen
import 'video_player_screen.dart'; // Import VideoPlayerScreen
// Removed unused import: '../models/question.dart'

class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<QuizProvider>(
      builder: (context, provider, child) {
        final question = provider.currentQuestion;

        if (question == null) {
          return const Scaffold(
            body: Center(child: Text('No questions available.')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              'Question ${provider.currentIndex + 1}/${provider.totalQuestions}',
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (question.video != null && question.video!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => VideoPlayerScreen(
                                    videoUrl: question.video!,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              height: 200,
                              decoration: BoxDecoration(
                                color: Colors.black,
                                borderRadius: BorderRadius.circular(12),
                                image:
                                    question.image != null &&
                                        question.image!.isNotEmpty
                                    ? DecorationImage(
                                        image: NetworkImage(question.image!),
                                        fit: BoxFit.cover,
                                        opacity: 0.6,
                                      )
                                    : null,
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.play_circle_fill,
                                  color: Colors.white,
                                  size: 64,
                                ),
                              ),
                            ),
                          ),
                        )
                      else if (question.image != null &&
                          question.image!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: InkWell(
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (context) => Dialog(
                                  backgroundColor: Colors.transparent,
                                  child: InteractiveViewer(
                                    child: Image.network(question.image!),
                                  ),
                                ),
                              );
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                question.image!,
                                height: 200,
                                fit: BoxFit.cover,
                                errorBuilder: (ctx, err, stack) => Container(
                                  height: 200,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[200],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.broken_image,
                                    size: 50,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      Text(
                        question.text,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Points: ${question.points}',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.secondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 32),
                      ...question.options.map((option) {
                        final isSelected = provider.isOptionSelected(
                          option.name,
                        );
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            onTap: () => provider.toggleAnswer(option.name),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Theme.of(
                                        context,
                                      ).colorScheme.primaryContainer
                                    : Theme.of(context).cardColor,
                                border: Border.all(
                                  color: isSelected
                                      ? (provider.isAnswerChecked &&
                                                !provider.isExamMode
                                            ? (option.correct
                                                  ? Colors.green
                                                  : Colors.red)
                                            : Theme.of(
                                                context,
                                              ).colorScheme.primary)
                                      : (provider.isAnswerChecked &&
                                                !provider.isExamMode &&
                                                option.correct
                                            ? Colors
                                                  .green // Show missed correct answer
                                            : Theme.of(context).dividerColor),
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Theme.of(
                                              context,
                                            ).colorScheme.primary
                                          : Colors.transparent,
                                      border: Border.all(
                                        color: isSelected
                                            ? (provider.isAnswerChecked &&
                                                      !provider.isExamMode
                                                  ? (option.correct
                                                        ? Colors.green
                                                        : Colors.red)
                                                  : Theme.of(
                                                      context,
                                                    ).colorScheme.primary)
                                            : Theme.of(context).dividerColor,
                                        width: 2,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: isSelected
                                        ? const Icon(
                                            Icons.check,
                                            size: 16,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      option.text,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.copyWith(
                                            color: isSelected
                                                ? Theme.of(context)
                                                      .colorScheme
                                                      .onPrimaryContainer
                                                : Theme.of(
                                                    context,
                                                  ).colorScheme.onSurface,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                      if (provider.isAnswerChecked &&
                          !provider.isExamMode &&
                          question.comment != null &&
                          question.comment!.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 24),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFFFFF3CD,
                            ), // Light yellow for tip/comment
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFFFEEBA)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.lightbulb_outline,
                                    color: Color(0xFF856404),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Explanation',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: const Color(0xFF856404),
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                question.comment!,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: const Color(0xFF856404)),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              _buildBottomBar(context, provider),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showAIExplanation(context, question),
            icon: const Icon(Icons.auto_awesome),
            label: const Text("Explain with AI"),
          ),
        );
      },
    );
  }

  void _showAIExplanation(BuildContext context, dynamic question) {
    final aiProvider = context.read<AIProvider>();

    // Reset previous explanation
    aiProvider.clearExplanation();

    if (!aiProvider.hasKey) {
      _showApiKeyDialog(context);
      return;
    }

    aiProvider.explainQuestion(question);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Consumer<AIProvider>(
              builder: (context, provider, child) {
                return Container(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.auto_awesome,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'AI Explanation',
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (provider.isLoading)
                        const Expanded(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircularProgressIndicator(),
                                SizedBox(height: 16),
                                Text("Consulting the driving instructor..."),
                              ],
                            ),
                          ),
                        )
                      else if (provider.lastExplanation != null)
                        Expanded(
                          child: Markdown(
                            controller: scrollController,
                            data: provider.lastExplanation!,
                            styleSheet:
                                MarkdownStyleSheet.fromTheme(
                                  Theme.of(context),
                                ).copyWith(
                                  p: Theme.of(context).textTheme.bodyLarge,
                                ),
                          ),
                        )
                      else
                        const Expanded(
                          child: Center(child: Text("Something went wrong.")),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  void _showApiKeyDialog(BuildContext context) {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Enter Gemini API Key'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'Paste your API key here',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  context.read<AIProvider>().setApiKey(controller.text.trim());
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('API Key saved! Try asking AI again.'),
                    ),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBottomBar(BuildContext context, QuizProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (provider.currentIndex > 0)
            OutlinedButton.icon(
              onPressed: provider.previousQuestion,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Previous'),
            )
          else
            const SizedBox(width: 100), // Spacer

          FilledButton.icon(
            onPressed: () {
              if (provider.isExamMode) {
                if (provider.isLastQuestion) {
                  _finishQuiz(context, provider);
                } else {
                  provider.nextQuestion();
                }
              } else {
                // Practice Mode
                if (!provider.isAnswerChecked) {
                  provider.checkAnswer();
                } else {
                  if (provider.isLastQuestion) {
                    _finishQuiz(context, provider);
                  } else {
                    provider.nextQuestion();
                  }
                }
              }
            },
            icon: Icon(
              provider.isExamMode
                  ? (provider.isLastQuestion
                        ? Icons.check_circle
                        : Icons.arrow_forward)
                  : (provider.isAnswerChecked
                        ? (provider.isLastQuestion
                              ? Icons.check_circle
                              : Icons.arrow_forward)
                        : Icons.check),
            ),
            label: Text(
              provider.isExamMode
                  ? (provider.isLastQuestion ? 'Finish' : 'Next')
                  : (provider.isAnswerChecked
                        ? (provider.isLastQuestion ? 'Finish' : 'Next')
                        : 'Check Answer'),
            ),
          ),
        ],
      ),
    );
  }

  void _finishQuiz(BuildContext context, QuizProvider provider) {
    final results = provider.calculateResults();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ResultScreen(
          correctAnswers: results['correct']!,
          totalQuestions: results['total']!,
          score: results['score']!,
          maxScore: results['maxScore']!,
          isExamMode: provider.isExamMode,
        ),
      ),
    );
  }
}
