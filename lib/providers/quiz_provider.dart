import 'package:flutter/foundation.dart';
import '../models/question.dart';
import '../services/question_repository.dart';

class QuizProvider with ChangeNotifier {
  final QuestionRepository _repository;

  List<Question> _questions = [];
  List<Question> _currentExamQuestions = [];
  int _currentIndex = 0;
  Map<String, List<String>> _userAnswers =
      {}; // Map<QuestionId, List<OptionName>>
  bool _isLoading = true;
  bool _isExamMode = false;
  bool _isAnswerChecked = false;

  QuizProvider(this._repository) {
    _loadData();
  }

  bool get isLoading => _isLoading;
  bool get isExamMode => _isExamMode;
  bool get isAnswerChecked => _isAnswerChecked;
  Question? get currentQuestion =>
      _currentExamQuestions.isNotEmpty &&
          _currentIndex < _currentExamQuestions.length
      ? _currentExamQuestions[_currentIndex]
      : null;
  int get currentIndex => _currentIndex;
  int get totalQuestions => _currentExamQuestions.isNotEmpty
      ? _currentExamQuestions.length
      : _questions.length;
  bool get isLastQuestion => _currentIndex >= _currentExamQuestions.length - 1;

  Future<void> _loadData() async {
    await _repository.loadQuestions();
    _questions = _repository.questions;
    _isLoading = false;
    notifyListeners();
  }

  void startPracticeMode() {
    _startQuiz(count: 30, isExam: false);
  }

  void startExamMode() {
    _startQuiz(count: 30, isExam: true);
  }

  void startPracticeAllMode() {
    _startQuiz(count: _questions.length, isExam: false);
  }

  void _startQuiz({required int count, required bool isExam}) {
    if (_questions.isEmpty) return; // Guard against empty data

    _currentExamQuestions = List.from(_questions)..shuffle();
    if (_currentExamQuestions.length > count) {
      _currentExamQuestions = _currentExamQuestions.take(count).toList();
    }
    _currentIndex = 0;
    _userAnswers = {};
    _isExamMode = isExam;
    _isAnswerChecked = false;
    notifyListeners();
  }

  void checkAnswer() {
    _isAnswerChecked = true;
    notifyListeners();
  }

  void toggleAnswer(String optionName) {
    if (_isAnswerChecked) return; // Disable toggling if checked
    final currentQ = currentQuestion;
    if (currentQ == null) return;

    final currentAnswers = _userAnswers[currentQ.id] ?? [];
    if (currentAnswers.contains(optionName)) {
      currentAnswers.remove(optionName);
    } else {
      currentAnswers.add(optionName);
    }
    _userAnswers[currentQ.id] =
        currentAnswers; // Re-assign to ensure map update
    notifyListeners();
  }

  bool isOptionSelected(String optionName) {
    final currentQ = currentQuestion;
    if (currentQ == null) return false;
    return _userAnswers[currentQ.id]?.contains(optionName) ?? false;
  }

  void nextQuestion() {
    if (!isLastQuestion) {
      _currentIndex++;
      _isAnswerChecked = false;
      notifyListeners();
    }
  }

  void previousQuestion() {
    if (_currentIndex > 0) {
      _currentIndex--;
      notifyListeners();
    }
  }

  // Helper to check if the user answered correctly
  bool isCorrect(Question question) {
    final userSelected = _userAnswers[question.id] ?? [];
    final correctOptions = question.options
        .where((o) => o.correct)
        .map((o) => o.name)
        .toList();

    // Check if lengths match and every selected option is correct
    if (userSelected.length != correctOptions.length) return false;
    return userSelected.every((element) => correctOptions.contains(element));
  }

  Map<String, int> calculateResults() {
    int correctCount = 0;
    int obtainedScore = 0;
    int totalMaxScore = 0;

    for (var question in _currentExamQuestions) {
      totalMaxScore += question.points;
      if (isCorrect(question)) {
        correctCount++;
        obtainedScore += question.points;
      }
    }

    return {
      'correct': correctCount,
      'score': obtainedScore,
      'maxScore': totalMaxScore,
      'total': _currentExamQuestions.length,
    };
  }
}
