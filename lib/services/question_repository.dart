import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/question.dart';

class QuestionRepository {
  List<Question> _questions = [];

  Future<void> loadQuestions() async {
    try {
      print("Start loading questions...");
      final String response = await rootBundle.loadString(
        'assets/questions.json',
      );
      print("Loaded string length: ${response.length}");

      final dynamic data = json.decode(response);
      print("Decoded data type: ${data.runtimeType}");

      if (data == null) {
        print("Data is null!");
        return;
      }

      if (data is! List) {
        print("Data is not a List! It is ${data.runtimeType}");
        return;
      }

      _questions = (data as List)
          .map((json) => Question.fromJson(json))
          .toList();
      print("Loaded ${_questions.length} questions successfully.");
    } catch (e, stackTrace) {
      print("Error loading questions: $e");
      print(stackTrace);
    }
  }

  List<Question> get questions => _questions;

  List<Question> getQuestionsByCategory(String category) {
    return _questions.where((q) => q.categories.contains(category)).toList();
  }

  Question? getQuestionById(String id) {
    try {
      return _questions.firstWhere((q) => q.id == id);
    } catch (e) {
      return null;
    }
  }
}
