import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/writing_prompts.dart';
import '../../models/writing_result.dart';
import '../../providers/writing_provider.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/loading_view.dart';

/// Port of `src/pages/WritingPractice.jsx`.
class WritingScreen extends ConsumerStatefulWidget {
  const WritingScreen({super.key});

  @override
  ConsumerState<WritingScreen> createState() => _WritingScreenState();
}

class _WritingScreenState extends ConsumerState<WritingScreen> {
  WritingPrompt? _currentPrompt;
  final _textCtrl = TextEditingController();
  bool _submitted = false;
  bool _showFreeInput = false;
  final _freeTopicCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _pickRandomPrompt(null);
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    _freeTopicCtrl.dispose();
    super.dispose();
  }

  void _pickRandomPrompt(int? excludeId) {
    final pool = excludeId != null
        ? writingPrompts.where((p) => p.id != excludeId).toList()
        : writingPrompts;
    setState(() {
      _currentPrompt = pool[Random().nextInt(pool.length)];
      _showFreeInput = false;
      _freeTopicCtrl.clear();
    });
  }

  void _handleNewPrompt() {
    _pickRandomPrompt(_currentPrompt?.id);
    _textCtrl.clear();
    setState(() => _submitted = false);
    ref.read(writingControllerProvider.notifier).reset();
  }

  void _handleFreeTopicConfirm() {
    final topic = _freeTopicCtrl.text.trim();
    if (topic.isEmpty) return;
    setState(() {
      _currentPrompt = WritingPrompt(
        id: -1,
        category: 'Free Topic',
        categoryVi: 'Đề tài tự do',
        emoji: '✏️',
        prompt: 'Write about: "$topic". Share your thoughts, experiences, or opinions on this subject freely.',
        promptVi: 'Viết về: "$topic". Tự do chia sẻ suy nghĩ, trải nghiệm hoặc quan điểm của bạn về chủ đề này.',
      );
      _showFreeInput = false;
      _freeTopicCtrl.clear();
      _textCtrl.clear();
      _submitted = false;
    });
    ref.read(writingControllerProvider.notifier).reset();
  }

  void _handleSubmit(bool loading) {
    if (_textCtrl.text.trim().length < 20 || loading) return;
    setState(() => _submitted = true);
    ref.read(writingControllerProvider.notifier).analyzeWriting(_textCtrl.text.trim());
  }

  void _handleTryAgain() {
    _textCtrl.clear();
    setState(() => _submitted = false);
    ref.read(writingControllerProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(writingControllerProvider);
    final wordCount =
        _textCtrl.text.trim().isEmpty ? 0 : _textCtrl.text.trim().split(RegExp(r'\s+')).length;
    final canSubmit = _textCtrl.text.trim().length >= 20 && !state.loading && !_submitted;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: const Text('Luyện viết & ngữ pháp', style: TextStyle(color: Colors.black87, fontSize: 15)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (_currentPrompt != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        Text(_currentPrompt!.emoji, style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.purple.shade50,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(_currentPrompt!.categoryVi,
                              style: TextStyle(color: Colors.purple.shade700, fontSize: 11)),
                        ),
                      ]),
                      if (!_submitted)
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          TextButton.icon(
                            onPressed: _handleNewPrompt,
                            icon: const Icon(Icons.shuffle, size: 14),
                            label: const Text('Ngẫu nhiên', style: TextStyle(fontSize: 12)),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.grey.shade500,
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => setState(() => _showFreeInput = !_showFreeInput),
                            icon: const Icon(Icons.edit_outlined, size: 14),
                            label: const Text('Tự do', style: TextStyle(fontSize: 12)),
                            style: TextButton.styleFrom(
                              foregroundColor:
                                  _showFreeInput ? Colors.purple.shade600 : Colors.grey.shade500,
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                        ]),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(_currentPrompt!.prompt,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(_currentPrompt!.promptVi,
                      style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
                  if (_showFreeInput && !_submitted) ...[
                    const Divider(height: 24),
                    Row(children: [
                      Expanded(
                        child: TextField(
                          controller: _freeTopicCtrl,
                          autofocus: true,
                          onSubmitted: (_) => _handleFreeTopicConfirm(),
                          decoration: InputDecoration(
                            hintText: 'Nhập chủ đề bạn muốn viết...',
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _handleFreeTopicConfirm,
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple.shade600, foregroundColor: Colors.white),
                        child: const Text('Xác nhận'),
                      ),
                    ]),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 16),
          if (!_submitted)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _textCtrl,
                    maxLines: 8,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.all(16),
                      hintText: 'Viết đoạn văn của bạn ở đây (ít nhất 20 ký tự)...',
                      border: InputBorder.none,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('$wordCount từ', style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
                        ElevatedButton.icon(
                          onPressed: canSubmit ? () => _handleSubmit(state.loading) : null,
                          icon: const Icon(Icons.send, size: 14),
                          label: const Text('Phân tích bài viết'),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.purple.shade600, foregroundColor: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Bài viết của bạn',
                          style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w600, fontSize: 13)),
                      TextButton.icon(
                        onPressed: _handleTryAgain,
                        icon: const Icon(Icons.refresh, size: 14),
                        label: const Text('Viết lại', style: TextStyle(fontSize: 12)),
                        style: TextButton.styleFrom(foregroundColor: Colors.purple.shade600),
                      ),
                    ],
                  ),
                  Text(_textCtrl.text, style: const TextStyle(fontSize: 14)),
                ],
              ),
            ),
          const SizedBox(height: 16),
          if (state.loading) const LoadingView(label: 'Đang phân tích bài viết của bạn...'),
          if (state.error != null) ...[
            ErrorBanner(
              message: state.error!,
              amber: state.error!.contains('lượt'),
              onRetry: state.error!.contains('lượt')
                  ? null
                  : () {
                      ref.read(writingControllerProvider.notifier).reset();
                      setState(() => _submitted = false);
                    },
            ),
            const SizedBox(height: 16),
          ],
          if (state.result != null && !state.loading) _ResultView(result: state.result!),
          if (state.result != null && !state.loading) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _handleTryAgain,
                    icon: const Icon(Icons.refresh, size: 15),
                    label: const Text('Viết lại'),
                    style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.grey.shade700,
                        padding: const EdgeInsets.symmetric(vertical: 13)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _handleNewPrompt,
                    icon: const Icon(Icons.message_outlined, size: 15),
                    label: const Text('Đề tài mới'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  final WritingResult result;
  const _ResultView({required this.result});

  @override
  Widget build(BuildContext context) {
    final score = result.score;
    final scoreColor = score >= 8
        ? Colors.green
        : score >= 5
            ? Colors.amber
            : Colors.red;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scoreColor.shade50,
                  border: Border.all(color: scoreColor.shade200, width: 2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('$score',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold, color: scoreColor.shade600)),
                    Text('/10', style: TextStyle(fontSize: 10, color: Colors.grey.shade400)),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Điểm tổng thể',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 4),
                    Text(result.overallFeedback,
                        style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Icon(Icons.warning_amber_rounded, size: 16, color: Colors.red),
                const SizedBox(width: 8),
                const Text('Lỗi ngữ pháp', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration:
                      BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(999)),
                  child: Text('${result.grammarErrors.length} lỗi',
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                ),
              ]),
              const SizedBox(height: 12),
              if (result.grammarErrors.isEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration:
                      BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(16)),
                  child: Row(children: [
                    Icon(Icons.check_circle, size: 16, color: Colors.green.shade600),
                    const SizedBox(width: 8),
                    Text('Không có lỗi ngữ pháp! Tuyệt vời 🎉',
                        style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.w600, fontSize: 12)),
                  ]),
                )
              else
                for (var i = 0; i < result.grammarErrors.length; i++) ...[
                  _GrammarErrorCard(index: i, error: result.grammarErrors[i]),
                  if (i != result.grammarErrors.length - 1) const SizedBox(height: 10),
                ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(Icons.auto_awesome, size: 16, color: Colors.purple.shade600),
                const SizedBox(width: 8),
                const Text('Phiên bản hay hơn', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ]),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.purple.shade50,
                  border: Border.all(color: Colors.purple.shade100),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(result.improvedVersion, style: const TextStyle(fontSize: 13)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GrammarErrorCard extends StatelessWidget {
  final int index;
  final GrammarError error;
  const _GrammarErrorCard({required this.index, required this.error});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        border: Border.all(color: Colors.red.shade100),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                child: Text('${index + 1}',
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(error.explanation,
                    style: TextStyle(color: Colors.red.shade700, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Lỗi: ${error.original}',
                    style: TextStyle(
                        color: Colors.red.shade500, fontSize: 12, decoration: TextDecoration.lineThrough)),
                const SizedBox(height: 2),
                Text('Sửa: ${error.corrected}',
                    style: TextStyle(color: Colors.green.shade700, fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
