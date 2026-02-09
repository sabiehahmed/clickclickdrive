import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/question.dart';

class AIProvider with ChangeNotifier {
  String? _apiKey;
  GenerativeModel? _model;
  bool _isLoading = false;
  String? _lastExplanation;

  bool get isLoading => _isLoading;
  String? get lastExplanation => _lastExplanation;
  bool get hasKey => _apiKey != null && _apiKey!.isNotEmpty;

  AIProvider() {
    _loadApiKey();
  }

  Future<void> _loadApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    _apiKey = prefs.getString('gemini_api_key');
    if (_apiKey != null) {
      _initModel();
    }
    notifyListeners();
  }

  Future<void> setApiKey(String key) async {
    _apiKey = key;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('gemini_api_key', key);
    _initModel();
    notifyListeners();
  }

  void _initModel() {
    if (_apiKey != null) {
      _model = GenerativeModel(model: 'gemini-pro', apiKey: _apiKey!);
    }
  }

  Future<void> explainQuestion(Question question) async {
    if (_model == null) {
      _lastExplanation = "Please set your Gemini API Key first.";
      notifyListeners();
      return;
    }

    _isLoading = true;
    _lastExplanation = null;
    notifyListeners();

    try {
      final prompt =
          '''
      You are a friendly and expert driving instructor in Berlin, Germany.
      Please explain the following driving exam question clearly and concisely to a student.
      Explain WHY the correct answers are correct and why the others are wrong (if applicable).
      Keep it encouraging.

      Question: "${question.text}"
      
      Options:
      ${question.options.map((o) => "- ${o.text} (${o.correct ? 'Correct' : 'Incorrect'})").join('\n')}
      
      Additional Context (if any): ${question.comment ?? ''}
      ''';

      final content = [Content.text(prompt)];
      final response = await _model!.generateContent(content);
      _lastExplanation = response.text;
    } catch (e) {
      _lastExplanation =
          "Failed to get explanation. Please check your API key or internet connection.\nError: $e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearExplanation() {
    _lastExplanation = null;
    notifyListeners();
  }
}
