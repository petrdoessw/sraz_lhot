import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/widgets/markdown_view.dart';

/// Info stránky (doprava, kemp, kontakty…) + kontakt a verze appky.
class InfoScreen extends ConsumerWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bundle = ref.watch(bundleProvider).valueOrNull;
    final version = ref.watch(appVersionProvider).valueOrNull;
    final pages = bundle?.infoPages ?? const [];
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Informace')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          if (pages.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('Informace zatím nejsou k dispozici.', textAlign: TextAlign.center),
            ),
          for (final page in pages)
            ListTile(
              leading: const Icon(Icons.article_outlined),
              title: Text(page.title),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go('/info/${page.id}'),
            ),
          const Divider(height: 24),
          if (bundle != null && bundle.event.contactEmail.isNotEmpty)
            ListTile(
              leading: const Icon(Icons.mail_outline),
              title: const Text('Kontakt na organizátory'),
              subtitle: Text(bundle.event.contactEmail),
              onTap: () => openExternal('mailto:${bundle.event.contactEmail}'),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              [
                if (bundle != null) '${bundle.event.name} · program verze ${bundle.version}',
                if (version != null) 'Aplikace $version',
              ].join('\n'),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
