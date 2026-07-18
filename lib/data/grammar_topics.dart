import '../models/grammar_question.dart';

/// Port of `GRAMMAR_TOPICS` from `src/hooks/useGrammarPractice.js`.
const List<GrammarTopic> grammarTopics = [
  GrammarTopic(id: 'random', label: 'Ngẫu nhiên', emoji: '🎲'),
  GrammarTopic(id: 'simple_present', label: 'Hiện tại đơn', emoji: '⏰'),
  GrammarTopic(id: 'simple_past', label: 'Quá khứ đơn', emoji: '⏪'),
  GrammarTopic(id: 'present_continuous', label: 'Hiện tại tiếp diễn', emoji: '▶️'),
  GrammarTopic(id: 'past_continuous', label: 'Quá khứ tiếp diễn', emoji: '⏸️'),
  GrammarTopic(id: 'present_perfect', label: 'Hiện tại hoàn thành', emoji: '✅'),
  GrammarTopic(id: 'future_simple', label: 'Tương lai đơn', emoji: '🔮'),
  GrammarTopic(id: 'modal_verbs', label: 'Động từ khuyết thiếu', emoji: '🔑'),
  GrammarTopic(id: 'articles', label: 'Mạo từ', emoji: '📝'),
  GrammarTopic(id: 'prepositions', label: 'Giới từ', emoji: '📍'),
  GrammarTopic(id: 'conditionals', label: 'Câu điều kiện', emoji: '❓'),
];

/// Port of `EXERCISE_TYPES` from `src/hooks/useGrammarPractice.js`.
const List<ExerciseTypeMeta> exerciseTypes = [
  ExerciseTypeMeta(
    id: ExerciseTypeId.fillBlank,
    label: 'Điền vào chỗ trống',
    desc: 'Chọn đáp án đúng để hoàn thành câu',
    emoji: '✏️',
  ),
  ExerciseTypeMeta(
    id: ExerciseTypeId.correction,
    label: 'Sửa lỗi câu',
    desc: 'Tìm và sửa lỗi ngữ pháp trong câu',
    emoji: '🔍',
  ),
  ExerciseTypeMeta(
    id: ExerciseTypeId.transformation,
    label: 'Biến đổi câu',
    desc: 'Chuyển đổi câu theo yêu cầu',
    emoji: '🔄',
  ),
];

const int grammarSessionSize = 5;
const int grammarBatchSize = 5;
