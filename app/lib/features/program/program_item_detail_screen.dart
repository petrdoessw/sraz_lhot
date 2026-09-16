import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../../core/format.dart';
import '../../core/models/bundle.dart';
import '../../core/providers.dart';
import '../../core/widgets/bundle_image.dart';
import '../../core/widgets/markdown_view.dart';

/// Detail položky programu; když má umělce, je pod ní jeho profil s odkazy
/// a dalšími vystoupeními.
class ProgramItemDetailScreen extends ConsumerWidget {
  const ProgramItemDetailScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bundle = ref.watch(bundleProvider).valueOrNull;
    final item = bundle?.programItemById(id);
    if (bundle == null || item == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Položka programu už není v aktuálním programu.')),
      );
    }

    final artist = bundle.artistById(item.artistId);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(Fmt.day(item.startsAt.day))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(item.title, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Chip(avatar: const Icon(Icons.schedule, size: 16), label: Text(Fmt.time(item.startsAt))),
              if (item.place.isNotEmpty) Chip(avatar: const Icon(Icons.place_outlined, size: 16), label: Text(item.place)),
            ],
          ),
          if (item.description.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(item.description, style: theme.textTheme.bodyLarge),
          ],
          if (artist != null) ...[
            const SizedBox(height: 24),
            _ArtistSection(artist: artist, bundle: bundle, currentItemId: item.id),
          ],
        ],
      ),
    );
  }
}

class _ArtistSection extends StatelessWidget {
  const _ArtistSection({required this.artist, required this.bundle, required this.currentItemId});

  final Artist artist;
  final Bundle bundle;
  final int currentItemId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final otherShows = bundle.programOf(artist).where((p) => p.id != currentItemId).toList();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (artist.photoUrl != null)
            AspectRatio(
              aspectRatio: 16 / 10,
              child: BundleImage(url: artist.photoUrl),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(artist.name, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                if (artist.description.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  MarkdownView(artist.description),
                ],
                if (artist.links.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final link in artist.links)
                        ActionChip(
                          avatar: Icon(_iconFor(link.type), size: 18),
                          label: Text(link.label),
                          onPressed: () => openExternal(link.url),
                        ),
                    ],
                  ),
                ],
                if (otherShows.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text('Další vystoupení', style: theme.textTheme.labelLarge),
                  for (final show in otherShows)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text(show.title),
                      subtitle: Text('${Fmt.day(show.startsAt.day)} ${Fmt.time(show.startsAt)}'
                          '${show.place.isEmpty ? '' : ' · ${show.place}'}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => openProgramItem(context, show.id),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static IconData _iconFor(String type) => switch (type) {
        'spotify' || 'bandzone' => Icons.music_note,
        'youtube' => Icons.play_circle_outline,
        'instagram' || 'facebook' => Icons.people_outline,
        _ => Icons.link,
      };
}
