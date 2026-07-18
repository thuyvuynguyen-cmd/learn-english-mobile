import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/grammar_topics.dart';
import '../../models/grammar_question.dart';
import '../../providers/grammar_provider.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/loading_view.dart';
import 'grammar_score_screen.dart';

String _normalize(String? s) {
  return (s ?? '')
      .toLowerCase()
      .trim()
      .replaceAll(RegExp(r'[.!?,;]+$'), '')
      .replaceAll(RegExp(r'\s+'), ' ');
}

/// Port of the exercise-taking part of `src/pages/GrammarPage.jsx`.
class GrammarExerciseScreen extends ConsumerStatefulWidget {
  final ExerciseTypeId exerciseType;
  final String topicId;

  const GrammarExerciseScreen({
    super.key,
    required this.exerciseType,
    required this.topicId,
  });

  @override
  ConsumerState<GrammarExerciseScreen> createState() => _GrammarExerciseScreenState();
}

class _GrammarExerciseScreenState extends ConsumerState<GrammarExerciseScreen> {
  int _questionIndex = 0;
  int _score = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref
        .read(grammarControllerProvider.notifier)
        .generateQuestion(widget.exerciseType, widget.topicId));
  }

  void _restart() {
    ref.read(grammarControllerProvider.notifier).reset();
    Navigator.of(context).pop();
  }

  void _handleAnswer(bool correct) {
    final newScore = correct ? _score + 1 : _score;
    final nextIndex = _questionIndex + 1;
    if (nextIndex >= grammarSessionSize) {
      setState(() => _score = newScore);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => GrammarScoreScreen(
            score: newScore,
            total: grammarSessionSize,
            onRestart: _restart,
          ),
        ),
      );
    } else {
      setState(() {
        _score = newScore;
        _questionIndex = nextIndex;
      });
      ref.read(grammarControllerProvider.notifier).nextQuestion();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(grammarControllerProvider);
    final topicLabel =
        grammarTopics.firstWhere((t) => t.id == widget.topicId, orElse: () => grammarTopics.first).label;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: _restart,
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${_questionIndex + 1}/$grammarSessionSize câu · $topicLabel',
                style: const TextStyle(color: Colors.black87, fontSize: 13)),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: _questionIndex / grammarSessionSize,
                minHeight: 4,
                backgroundColor: Colors.grey.shade100,
                color: Colors.indigo.shade600,
              ),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Builder(builder: (context) {
          if (state.loading) {
            return const LoadingView(label: 'Đang tạo câu hỏi...');
          }
          if (state.error != null) {
            return Center(
              child: ErrorBanner(
                message: state.error!,
                onRetry: () => ref
                    .read(grammarControllerProvider.notifier)
                    .generateQuestion(widget.exerciseType, widget.topicId),
              ),
            );
          }
          final q = state.question;
          if (q == null) return const SizedBox.shrink();

          return SingleChildScrollView(
            key: ValueKey(_questionIndex),
            child: switch (q.type) {
              ExerciseTypeId.fillBlank => _FillBlankExercise(question: q, onAnswer: _handleAnswer),
              ExerciseTypeId.correction => _CorrectionExercise(question: q, onAnswer: _handleAnswer),
              ExerciseTypeId.transformation =>
                _TransformationExercise(question: q, onAnswer: _handleAnswer),
            },
          );
        }),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: child,
    );
  }
}

class _ExplanationBox extends StatelessWidget {
  final String? explanation;
  const _ExplanationBox({required this.explanation});

  @override
  Widget build(BuildContext context) {
    if (explanation == null || explanation!.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        border: Border.all(color: Colors.amber.shade200),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline, size: 16, color: Colors.amber.shade600),
          const SizedBox(width: 10),
          Expanded(
              child: Text(explanation!,
                  style: TextStyle(color: Colors.amber.shade900, fontSize: 13))),
        ],
      ),
    );
  }
}

class _NextButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Color color;
  const _NextButton({required this.onPressed, this.color = Colors.blue});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: const Text('Tiếp theo →', style: TextStyle(fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }
}

class _FillBlankExercise extends StatefulWidget {
  final GrammarQuestion question;
  final void Function(bool correct) onAnswer;

  const _FillBlankExercise({required this.question, required this.onAnswer});

  @override
  State<_FillBlankExercise> createState() => _FillBlankExerciseState();
}

class _FillBlankExerciseState extends State<_FillBlankExercise> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final answered = _selected != null;
    final parts = (q.sentence ?? '').split('___');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (q.topicHint != null && q.topicHint!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(q.topicHint!,
                      style: TextStyle(color: Colors.blue.shade700, fontSize: 11)),
                ),
              RichText(
                text: TextSpan(
                  style: const TextStyle(color: Colors.black87, fontSize: 16, height: 1.5),
                  children: [
                    TextSpan(text: parts.isNotEmpty ? parts[0] : ''),
                    TextSpan(
                      text: answered ? ' $_selected ' : '  ____  ',
                      style: TextStyle(
                          color: Colors.blue.shade600, fontWeight: FontWeight.bold),
                    ),
                    TextSpan(text: parts.length > 1 ? parts[1] : ''),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.6,
          children: (q.options ?? []).map((opt) {
            final isSelected = _selected == opt;
            final isCorrect = opt == q.correct;
            Color border = Colors.grey.shade200;
            Color bg = Colors.white;
            if (answered) {
              if (isCorrect) {
                border = Colors.green.shade300;
                bg = Colors.green.shade50;
              } else if (isSelected) {
                border = Colors.red.shade300;
                bg = Colors.red.shade50;
              } else {
                bg = Colors.grey.shade50;
              }
            }
            return Material(
              color: bg,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: answered ? null : () => setState(() => _selected = opt),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    border: Border.all(color: border, width: 2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(child: Text(opt, style: const TextStyle(fontSize: 13))),
                      if (answered && isCorrect)
                        Icon(Icons.check_circle, size: 15, color: Colors.green.shade500),
                      if (answered && isSelected && !isCorrect)
                        Icon(Icons.cancel, size: 15, color: Colors.red.shade400),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        if (answered) ...[
          _ExplanationBox(explanation: q.explanation),
          _NextButton(onPressed: () => widget.onAnswer(_selected == q.correct)),
        ],
      ],
    );
  }
}

class _CorrectionExercise extends StatefulWidget {
  final GrammarQuestion question;
  final void Function(bool correct) onAnswer;

  const _CorrectionExercise({required this.question, required this.onAnswer});

  @override
  State<_CorrectionExercise> createState() => _CorrectionExerciseState();
}

class _CorrectionExerciseState extends State<_CorrectionExercise> {
  final _ctrl = TextEditingController();
  bool _submitted = false;
  bool _isCorrect = false;

  void _submit() {
    final correct = _normalize(_ctrl.text) == _normalize(widget.question.correctSentence);
    setState(() {
      _isCorrect = correct;
      _submitted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (q.topicHint != null && q.topicHint!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(q.topicHint!,
                      style: TextStyle(color: Colors.pink.shade600, fontSize: 12)),
                ),
              Text('Câu có lỗi ngữ pháp:',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  border: Border.all(color: Colors.red.shade100),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(q.sentence ?? '', style: const TextStyle(fontSize: 15)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (!_submitted) ...[
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _ctrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                      hintText: 'Gõ câu đã sửa lỗi vào đây...', border: InputBorder.none),
                ),
                const Divider(height: 20),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: _ctrl.text.trim().isEmpty ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pink.shade600,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Kiểm tra'),
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _isCorrect ? Colors.green.shade50 : Colors.red.shade50,
              border: Border.all(color: _isCorrect ? Colors.green.shade200 : Colors.red.shade200),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(_isCorrect ? Icons.check_circle : Icons.cancel,
                      size: 16, color: _isCorrect ? Colors.green.shade600 : Colors.red.shade400),
                  const SizedBox(width: 8),
                  Text(_isCorrect ? 'Chính xác!' : 'Chưa đúng',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _isCorrect ? Colors.green.shade700 : Colors.red.shade700)),
                ]),
                if (!_isCorrect) ...[
                  const SizedBox(height: 8),
                  Text('Câu của bạn:', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                  Text(_ctrl.text,
                      style: TextStyle(
                          decoration: TextDecoration.lineThrough, color: Colors.grey.shade500)),
                ],
                const SizedBox(height: 8),
                Text('Câu đúng:', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                Text(q.correctSentence ?? '',
                    style: TextStyle(
                        fontWeight: FontWeight.w600, color: Colors.green.shade700)),
              ],
            ),
          ),
          _ExplanationBox(explanation: q.explanation),
          _NextButton(onPressed: () => widget.onAnswer(_isCorrect), color: Colors.pink.shade600),
        ],
      ],
    );
  }
}

class _TransformationExercise extends StatefulWidget {
  final GrammarQuestion question;
  final void Function(bool correct) onAnswer;

  const _TransformationExercise({required this.question, required this.onAnswer});

  @override
  State<_TransformationExercise> createState() => _TransformationExerciseState();
}

class _TransformationExerciseState extends State<_TransformationExercise> {
  final _ctrl = TextEditingController();
  bool _submitted = false;
  bool _isCorrect = false;

  void _submit() {
    final correct = _normalize(_ctrl.text) == _normalize(widget.question.correct);
    setState(() {
      _isCorrect = correct;
      _submitted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.deepPurple.shade50,
                  border: Border.all(color: Colors.deepPurple.shade100),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(q.instruction ?? '',
                    style: TextStyle(
                        color: Colors.deepPurple.shade700,
                        fontWeight: FontWeight.w600,
                        fontSize: 12)),
              ),
              Text('Câu gốc:', style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
              const SizedBox(height: 6),
              Text(q.original ?? '', style: const TextStyle(fontSize: 15)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (!_submitted) ...[
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _ctrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                      hintText: 'Viết câu đã biến đổi vào đây...', border: InputBorder.none),
                ),
                const Divider(height: 20),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: _ctrl.text.trim().isEmpty ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple.shade600,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Kiểm tra'),
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _isCorrect ? Colors.green.shade50 : Colors.orange.shade50,
              border: Border.all(
                  color: _isCorrect ? Colors.green.shade200 : Colors.orange.shade200),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(_isCorrect ? Icons.check_circle : Icons.cancel,
                      size: 16,
                      color: _isCorrect ? Colors.green.shade600 : Colors.orange.shade400),
                  const SizedBox(width: 8),
                  Text(_isCorrect ? 'Chính xác!' : 'Xem đáp án',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _isCorrect ? Colors.green.shade700 : Colors.orange.shade700)),
                ]),
                if (!_isCorrect) ...[
                  const SizedBox(height: 8),
                  Text('Câu của bạn:', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                  Text(_ctrl.text, style: TextStyle(color: Colors.grey.shade600)),
                ],
                const SizedBox(height: 8),
                Text('Câu đúng:', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                Text(q.correct ?? '',
                    style: TextStyle(fontWeight: FontWeight.w600, color: Colors.green.shade700)),
              ],
            ),
          ),
          _ExplanationBox(explanation: q.explanation),
          _NextButton(
              onPressed: () => widget.onAnswer(_isCorrect), color: Colors.deepPurple.shade600),
        ],
      ],
    );
  }
}
