import 'package:flutter/material.dart';

class LoadingView extends StatelessWidget {
  final String label;

  const LoadingView({super.key, this.label = 'Đang tải...'});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 12),
          Text(label, style: TextStyle(color: Colors.grey.shade500)),
        ],
      ),
    );
  }
}
