import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';

/// Obrázek z bundlu: lokální soubor (stažený natrvalo), případně ho stáhne.
/// Bez URL, během stahování nebo když stažení selže → [fallback].
class BundleImage extends ConsumerStatefulWidget {
  const BundleImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.fallback,
  });

  final String? url;
  final BoxFit fit;
  final Widget? fallback;

  @override
  ConsumerState<BundleImage> createState() => _BundleImageState();
}

class _BundleImageState extends ConsumerState<BundleImage> {
  Future<File?>? _file;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant BundleImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) _load();
  }

  void _load() {
    final url = widget.url;
    _file = url == null ? null : ref.read(imageStoreProvider).ensure(url);
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.url;
    final fallback = widget.fallback ?? const ColoredBox(color: Color(0xFFF4EEE2));
    if (url == null) return fallback;

    return FutureBuilder<File?>(
      future: _file,
      builder: (context, snapshot) {
        final file = snapshot.data;
        if (file != null) {
          return Image.file(file, fit: widget.fit);
        }
        // Stažení selhalo (nebo ještě běží) → zástupný obrázek. Druhý pokus přes
        // Image.network nemá timeout a při slabém signálu by visel; obrázek se
        // zkusí stáhnout znovu při dalším otevření obrazovky.
        return fallback;
      },
    );
  }
}
