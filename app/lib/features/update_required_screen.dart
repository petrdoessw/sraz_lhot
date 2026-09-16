import 'package:flutter/material.dart';

/// Bundle vyžaduje novější appku (minAppVersion). Odkazy do obchodů se
/// doplní, až appka v obchodech bude.
class UpdateRequiredScreen extends StatelessWidget {
  const UpdateRequiredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.system_update, size: 56, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text('Aktualizujte si aplikaci',
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700), textAlign: TextAlign.center),
              const SizedBox(height: 8),
              const Text(
                'Program má nový formát, kterému tahle verze nerozumí. Stáhněte si prosím aktualizaci z obchodu.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
