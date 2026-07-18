import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import 'grammar/grammar_setup_screen.dart';
import 'vocab/vocab_topic_screen.dart';
import 'writing/writing_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider).value;
    final profile = auth?.profile;
    final email = profile?.email ?? auth?.session?.user.email ?? '';
    final name = email.contains('@') ? email.split('@').first : 'bạn';
    final streak = profile?.longestStreak ?? 0;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: Row(
          children: const [
            Text('🇬🇧', style: TextStyle(fontSize: 20)),
            SizedBox(width: 8),
            Text('EnglishApp',
                style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Đăng xuất',
            icon: const Icon(Icons.logout, color: Colors.grey),
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.indigo.shade600, Colors.blue.shade500],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Xin chào',
                          style: TextStyle(color: Colors.blue.shade100, fontSize: 13)),
                      const SizedBox(height: 4),
                      Text('$name!',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                if (streak > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Text('🔥', style: TextStyle(fontSize: 18)),
                        Text('$streak',
                            style: const TextStyle(
                                color: Colors.white, fontWeight: FontWeight.bold)),
                        Text('ngày',
                            style: TextStyle(color: Colors.blue.shade100, fontSize: 10)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('LUYỆN TẬP',
              style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1)),
          const SizedBox(height: 12),
          _FeatureCard(
            emoji: '📚',
            color: Colors.blue,
            title: 'Từ vựng',
            subtitle: 'Gợi ý từ vựng theo chủ đề, phát âm & lưu để ôn tập',
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const VocabTopicScreen())),
          ),
          const SizedBox(height: 12),
          _FeatureCard(
            emoji: '🧠',
            color: Colors.indigo,
            title: 'Luyện Grammar',
            subtitle: 'Ngữ pháp theo chủ điểm & dạng bài',
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const GrammarSetupScreen())),
          ),
          const SizedBox(height: 12),
          _FeatureCard(
            emoji: '✏️',
            color: Colors.purple,
            title: 'Luyện viết & ngữ pháp',
            subtitle: 'Viết đoạn văn và nhận phản hồi AI',
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const WritingScreen())),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final String emoji;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _FeatureCard({
    required this.emoji,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(emoji, style: const TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }
}
