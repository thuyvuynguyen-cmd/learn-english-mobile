class VocabWord {
  final String word;
  final String ipa;
  final String meaning;
  final String type;
  final String example;
  final String exampleMeaning;

  VocabWord({
    required this.word,
    required this.ipa,
    required this.meaning,
    required this.type,
    required this.example,
    required this.exampleMeaning,
  });

  factory VocabWord.fromJson(Map<String, dynamic> json) {
    return VocabWord(
      word: (json['word'] as String?)?.trim() ?? '',
      ipa: (json['ipa'] as String?)?.trim() ?? '',
      meaning: (json['meaning'] as String?)?.trim() ?? '',
      type: (json['type'] as String?)?.trim() ?? 'noun',
      example: (json['example'] as String?)?.trim() ?? '',
      exampleMeaning: (json['exampleMeaning'] as String?)?.trim() ?? '',
    );
  }

  Map<String, dynamic> toCreateProgressBody() => {
        'word': word,
        'ipa': ipa,
        'meaning': meaning,
        'type': type,
        'example': example,
        'example_meaning': exampleMeaning,
      };
}
