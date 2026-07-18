class GrammarError {
  final String original;
  final String corrected;
  final String explanation;

  GrammarError({
    required this.original,
    required this.corrected,
    required this.explanation,
  });

  factory GrammarError.fromJson(Map<String, dynamic> json) {
    return GrammarError(
      original: (json['original'] as String?) ?? '',
      corrected: (json['corrected'] as String?) ?? '',
      explanation: (json['explanation'] as String?) ?? '',
    );
  }
}

class WritingResult {
  final List<GrammarError> grammarErrors;
  final String improvedVersion;
  final String overallFeedback;
  final num score;

  WritingResult({
    required this.grammarErrors,
    required this.improvedVersion,
    required this.overallFeedback,
    required this.score,
  });

  factory WritingResult.fromJson(Map<String, dynamic> json) {
    final errors = (json['grammar_errors'] as List? ?? [])
        .map((e) => GrammarError.fromJson(e as Map<String, dynamic>))
        .toList();
    return WritingResult(
      grammarErrors: errors,
      improvedVersion: (json['improved_version'] as String?) ?? '',
      overallFeedback: (json['overall_feedback'] as String?) ?? '',
      score: (json['score'] as num?) ?? 0,
    );
  }
}

class WritingPrompt {
  final int id;
  final String category;
  final String categoryVi;
  final String emoji;
  final String prompt;
  final String promptVi;

  const WritingPrompt({
    required this.id,
    required this.category,
    required this.categoryVi,
    required this.emoji,
    required this.prompt,
    required this.promptVi,
  });
}
