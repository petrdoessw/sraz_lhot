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
          : _ZoomableImage(url: url),
    );
  }
}

class _ZoomableImage extends ConsumerWidget {
  const _ZoomableImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<File?>(
      future: ref.read(imageStoreProvider).ensure(url),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final file = snapshot.data;
        final ImageProvider provider = file != null ? FileImage(file) : NetworkImage(url);
        return PhotoView(
          imageProvider: provider,
          backgroundDecoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor),
          minScale: PhotoViewComputedScale.contained,
          maxScale: PhotoViewComputedScale.covered * 4,
          initialScale: PhotoViewComputedScale.contained,
          errorBuilder: (_, _, _) => const Center(
            child: Text('Plánek se nepodařilo načíst. Zkuste to, až budete online.'),
          ),
        );
      },
    );
  }
}
