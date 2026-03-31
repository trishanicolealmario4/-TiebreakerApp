import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/decision_result.dart';

/// Service class to handle AI decision analysis and maintain history.
class DecisionService extends ChangeNotifier {
  /// Indicates if an AI analysis is currently in progress.
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Stores the last error message if an analysis fails.
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// The most recent analysis result.
  DecisionResult? _currentResult;
  DecisionResult? get currentResult => _currentResult;

  /// Internal list to store the history of all analysis results.
  final List<DecisionResult> _history = [];
  /// Public getter to access the history as an unmodifiable list.
  List<DecisionResult> get history => List.unmodifiable(_history);

  /// API Key for Google Generative AI (Gemini).
  final String _apiKey = 'AIzaSyBjF1f5nw9_gdCicGi1t6G8aKqSnzaIRak';

  /// Calls the Gemini AI to analyze a user's decision prompt.
  Future<void> analyzeDecision(String decisionPrompt) async {
    _isLoading = true;
    _errorMessage = null;
    _currentResult = null;
    notifyListeners(); // Notify UI to show loading state

    try {
      // Initialize the Gemini model (using 2.5 flash as requested)
      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: _apiKey,
      );

      // Define the prompt with specific formatting instructions for markdown sections
      final promptText = '''
You are an expert decision-making assistant. The user is trying to make a decision: "$decisionPrompt".
Please provide exactly sections of markdown:
1. ### Pros and Cons
Provide a detailed pros and cons list.
2. ### Comparison Table
If applicable, provide a comparison table comparing the main alternatives.
3. ### SWOT Analysis
Provide a SWOT (Strengths, Weaknesses, Opportunities, Threats) analysis for the decision.

Ensure the markdown is well-formatted and easy to read. Do not include extra text outside of these headers.
''';

      final content = [Content.text(promptText)];
      // Generate content using the AI model
      final response = await model.generateContent(content);
      final text = response.text ?? '';

      if (text.isEmpty) {
        throw Exception("AI returned an empty response.");
      }

      // Parse the raw markdown response into the DecisionResult model
      _currentResult = _parseResponse(text, decisionPrompt);
      // Add the new result to the top of the history list
      _history.insert(0, _currentResult!);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners(); // Notify UI to show results or error
    }
  }

  /// Parses the AI's markdown response into structured sections using Regular Expressions.
  DecisionResult _parseResponse(String text, String prompt) {
    String prosCons = '';
    String comparison = '';
    String swot = '';

    // Regex to extract text between the ### headers
    final prosConsRegex = RegExp(r'### Pros and Cons(.*?)(?=### Comparison Table|### SWOT Analysis|$)', dotAll: true);
    final comparisonRegex = RegExp(r'### Comparison Table(.*?)(?=### SWOT Analysis|$)', dotAll: true);
    final swotRegex = RegExp(r'### SWOT Analysis(.*?)$', dotAll: true);

    prosCons = prosConsRegex.firstMatch(text)?.group(1)?.trim() ?? 'No Pros and Cons found.';
    comparison = comparisonRegex.firstMatch(text)?.group(1)?.trim() ?? 'No Comparison Table found.';
    swot = swotRegex.firstMatch(text)?.group(1)?.trim() ?? 'No SWOT Analysis found.';

    return DecisionResult(
      prompt: prompt,
      prosCons: prosCons,
      comparison: comparison,
      swot: swot,
      timestamp: DateTime.now(),
    );
  }

  /// Clears all items from the decision history.
  void clearHistory() {
    _history.clear();
    notifyListeners();
  }
}