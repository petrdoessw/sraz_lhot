import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_view/photo_view.dart';

import '../../core/providers.dart';

/// Plánek areálu – jeden obrázek s piny nakreslenými přímo v něm, jen zoom/pan.
class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bundle = ref.watch(bundleProvider).valueOrNull;
    final url = bundle?.event.mapImageUrl;

    return Scaffold(
      appBar: AppBar(title: const Text('Plánek areálu')),
      body: url == null
          ? const Center(child: Text('Plánek areálu zatím není k dispozici.'))
          : _ZoomableImage(key: ValueKey(url), url: url),
    );
  }
}

/// Plánek se zobrazuje jen ze staženého souboru. Když stažení selže, ukáže
/// hlášku s tlačítkem „Zkusit znovu“ – druhý pokus přes síť bez timeoutu
/// (NetworkImage) by při slabém signálu jen nekonečně točil kolečko.
class _ZoomableImage extends ConsumerStatefulWidget {
  const _ZoomableImage({super.key, required this.url});

  final String url;

  @override
  ConsumerState<_ZoomableImage> createState() => _ZoomableImageState();
}

class _ZoomableImageState extends ConsumerState<_ZoomableImage> {
  late Future<File?> _file;

  @override
  void initState() {
    super.initState();
    _file = _load();
  }

  Future<File?> _load() => ref.read(imageStoreProvider).ensure(widget.url);

  void _retry() => setState(() => _file = _load());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<File?>(
      future: _file,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final file = snapshot.data;
        if (file == null) return _Error(onRetry: _retry);
        return PhotoView(
          imageProvider: FileImage(file),
          backgroundDecoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor),
          minScale: PhotoViewComputedScale.contained,
          maxScale: PhotoViewComputedScale.covered * 4,
          initialScale: PhotoViewComputedScale.contained,
          errorBuilder: (_, _, _) => _Error(onRetry: _retry),
        );
      },
    );
  }
}

class _Error extends StatelessWidget {
  const _Error({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 48),
            const SizedBox(height: 12),
            const Text(
              'Plánek se nepodařilo načíst. Zkuste to, až budete online.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Zkusit znovu'),
            ),
          ],
        ),
      ),
    );
  }
}
