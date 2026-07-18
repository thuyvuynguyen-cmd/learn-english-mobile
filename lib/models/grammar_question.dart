enum ExerciseTypeId { fillBlank, correction, transformation }

ExerciseTypeId exerciseTypeFromId(String id) {
  switch (id) {
    case 'correction':
      return ExerciseTypeId.correction;
    case 'transformation':
      return ExerciseTypeId.transformation;
    default:
      return ExerciseTypeId.fillBlank;
  }
}

String exerciseTypeToId(ExerciseTypeId type) {
  switch (type) {
    case ExerciseTypeId.correction:
      return 'correction';
    case ExerciseTypeId.transformation:
      return 'transformation';
    case ExerciseTypeId.fillBlank:
      return 'fill_blank';
  }
}

/// One grammar exercise question. Fields are nullable because the shape
/// differs per [type] (fill_blank / correction / transformation), mirroring
/// the loosely-typed objects returned by the `generate-grammar-exercise`
/// edge function.
class GrammarQuestion {
  final ExerciseTypeId type;
  // fill_blank
  final String? sentence;
  final List<String>? options;
  final String? correct;
  // correction
  final String? correctSentence;
  // transformation
  final String? instruction;
  final String? original;
  // shared
  final String? explanation;
  final String? topicHint;

  GrammarQuestion({
    required this.type,
    this.sentence,
    this.options,
    this.correct,
    this.correctSentence,
    this.instruction,
    this.original,
    this.explanation,
    this.topicHint,
  });

  factory GrammarQuestion.fromJson(Map<String, dynamic> json) {
    return GrammarQuestion(
      type: exerciseTypeFromId(json['type'] as String? ?? 'fill_blank'),
      sentence: json['sentence'] as String?,
      options: (json['options'] as List?)?.map((e) => e.toString()).toList(),
      correct: json['correct'] as String?,
      correctSentence: json['correct_sentence'] as String?,
      instruction: json['instruction'] as String?,
      original: json['original'] as String?,
      explanation: json['explanation'] as String?,
      topicHint: json['topic_hint'] as String?,
    );
  }
}

class GrammarTopic {
  final String id;
  final String label;
  final String emoji;

  const GrammarTopic({required this.id, required this.label, required this.emoji});
}

class ExerciseTypeMeta {
  final ExerciseTypeId id;
  final String label;
  final String desc;
  final String emoji;

  const ExerciseTypeMeta({
    required this.id,
    required this.label,
    required this.desc,
    required this.emoji,
  });
}
