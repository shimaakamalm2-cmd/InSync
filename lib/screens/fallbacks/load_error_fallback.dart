import 'package:flutter/material.dart';
import 'package:insync/screens/fallbacks/empty_fallback.dart';

//shown when a screen could not read its data , with a button to try again
class LoadErrorFallback extends StatelessWidget {
  final String text;
  final VoidCallback onRetry;

  const LoadErrorFallback({
    super.key,
    required this.text,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyFallback(
      icon: const Icon(Icons.error_outline_rounded, size: 76),
      child: Column(
        children: [
          Text(text, textAlign: .center),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
