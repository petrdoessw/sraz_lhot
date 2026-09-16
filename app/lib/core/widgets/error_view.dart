import 'package:flutter/material.dart';

/// Zobrazí se jen když selže i načtení bundlu z assetů – prakticky nikdy.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 40),
            const SizedBox(height: 12),
            const Text('Obsah se nepodařilo načíst.', textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text('$error', style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
