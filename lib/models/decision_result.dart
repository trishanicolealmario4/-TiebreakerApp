/// Model class to store the results of an AI decision analysis.
class DecisionResult {
  /// The original question or prompt provided by the user.
  final String prompt;

  /// Markdown content for the "Pros and Cons" section.
  final String prosCons;

  /// Markdown content for the "Comparison Table" section.
  final String comparison;

  /// Markdown content for the "SWOT Analysis" section.
  final String swot;

  /// The date and time when this analysis was generated.
  final DateTime timestamp;

  DecisionResult({
    required this.prompt,
    required this.prosCons,
    required this.comparison,
    required this.swot,
    required this.timestamp,
  });
}