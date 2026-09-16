import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../../core/format.dart';
import '../../core/models/news_item.dart';
import '../../core/providers.dart';

/// Aktuality od organizátorů. Pull-to-refresh; offline ukáže poslední známé.
class NewsScreen extends ConsumerWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final news = ref.watch(newsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Aktuality')),
      body: RefreshIndicator(
        onRefresh: () async {
          final ok = await ref.read(newsProvider.notifier).refresh();
          if (!ok && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Aktuality se nepodařilo obnovit – jste offline?')),
            );
          }
        },
        child: news.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => _Empty(text: 'Aktuality se nepodařilo načíst.'),
          data: (items) => items.isEmpty
              ? const _Empty(text: 'Zatím žádné aktuality.')
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => NewsCard(item: items[i]),
                ),
        ),
      ),
    );
  }
}

class NewsCard extends StatelessWidget {
  const NewsCard({super.key, required this.item});

  final NewsItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openNewsItem(context, item.id),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Fmt.dateTime(item.publishedAt),
                style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 4),
              Text(item.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              if (item.body.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  _plain(item.body),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Náhled bez markdown značek (stejná logika jako v backendu pro push).
  static String _plain(String markdown) => markdown
      .replaceAll('**', '')
      .replaceAll('__', '')
      .replaceAll('*', '')
      .replaceAll('#', '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    // ListView, aby fungoval pull-to-refresh i na prázdné obrazovce.
    return ListView(
      children: [
        SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.6,
          child: Center(child: Text(text)),
        ),
      ],
    );
  }
}
