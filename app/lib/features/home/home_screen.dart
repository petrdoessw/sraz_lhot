import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../core/format.dart';
import '../../core/models/bundle.dart';
import '../../core/providers.dart';
import '../news/news_screen.dart';

/// Úvod: co hraje teď a co následuje, poslední aktuality, zkratky.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bundle = ref.watch(bundleProvider).valueOrNull;
    final now = ref.watch(nowProvider).valueOrNull ?? DateTime.now();
    final playing = ref.watch(nowPlayingProvider);
    final news = ref.watch(newsProvider).valueOrNull ?? const [];
    final theme = Theme.of(context);

    if (bundle == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final event = bundle.event;
    final range = '${DateFormat('d. M.', 'cs').format(event.start)}–${DateFormat('d. M. yyyy', 'cs').format(event.end)}';

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(bundleProvider.notifier).refresh(force: true);
          await ref.read(newsProvider.notifier).refresh();
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 150,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsetsDirectional.only(start: 16, bottom: 14),
                title: Text(event.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
                background: DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.greenDark, AppColors.green],
                    ),
                  ),
                  child: Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 56, 16, 0),
                      child: Text(range, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList.list(
                children: [
                  if (event.isOver(now))
                    const _Banner(
                      icon: Icons.celebration_outlined,
                      text: 'Letošní sjezd skončil. Děkujeme, že jste přijeli – program tu zůstává na památku.',
                    )
                  else if (now.isBefore(event.start))
                    _Banner(
                      icon: Icons.event_outlined,
                      text: 'Sjezd začíná ${Fmt.dayInSentence(event.start)} – za ${_daysUntil(now, event.start)}.',
                    )
                  else
                    _NowPlaying(playing: playing),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(child: _Shortcut(icon: Icons.schedule, label: 'Program', onTap: () => context.go('/program'))),
                      const SizedBox(width: 12),
                      Expanded(child: _Shortcut(icon: Icons.map_outlined, label: 'Plánek', onTap: () => context.go('/planek'))),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Text('Aktuality', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                      const Spacer(),
                      TextButton(onPressed: () => context.go('/aktuality'), child: const Text('Všechny')),
                    ],
                  ),
                  if (news.isEmpty)
                    Text('Zatím žádné aktuality.', style: theme.textTheme.bodyMedium)
                  else
                    for (final item in news.take(3)) ...[
                      NewsCard(item: item),
                      const SizedBox(height: 12),
                    ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _daysUntil(DateTime now, DateTime start) {
    final days = start.difference(DateTime(now.year, now.month, now.day)).inDays;
    return switch (days) {
      1 => '1 den',
      >= 2 && <= 4 => '$days dny',
      _ => '$days dní',
    };
  }
}

class _NowPlaying extends StatelessWidget {
  const _NowPlaying({required this.playing});

  final NowPlaying playing;

  @override
  Widget build(BuildContext context) {
    final current = playing.current;
    final next = playing.next;
    if (current == null && next == null) {
      return const _Banner(icon: Icons.nightlight_outlined, text: 'Pro dnešek je program u konce.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (current != null) _StageCard(label: 'Právě hraje', item: current, accent: true),
        if (current != null && next != null) const SizedBox(height: 12),
        if (next != null) _StageCard(label: 'Následuje', item: next, accent: false),
      ],
    );
  }
}

class _StageCard extends StatelessWidget {
  const _StageCard({required this.label, required this.item, required this.accent});

  final String label;
  final ProgramItem item;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fg = accent ? Colors.white : theme.colorScheme.onSurface;
    return Card(
      color: accent ? AppColors.red : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openProgramItem(context, item.id),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(color: fg.withValues(alpha: 0.8), letterSpacing: 1)),
              const SizedBox(height: 4),
              Text(item.title, style: theme.textTheme.titleLarge?.copyWith(color: fg, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(
                '${Fmt.time(item.startsAt)}${item.place.isEmpty ? '' : ' · ${item.place}'}',
                style: theme.textTheme.bodyMedium?.copyWith(color: fg.withValues(alpha: 0.85)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.highlight,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: AppColors.greenDark),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyLarge)),
          ],
        ),
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Column(
            children: [
              Icon(icon, size: 28, color: theme.colorScheme.primary),
              const SizedBox(height: 6),
              Text(label, style: theme.textTheme.labelLarge),
            ],
          ),
        ),
      ),
    );
  }
}
