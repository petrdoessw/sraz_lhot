import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/widgets/markdown_view.dart';

class InfoPageScreen extends ConsumerWidget {
  const InfoPageScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(bundleProvider).valueOrNull?.infoPageById(id);

    return Scaffold(
      appBar: AppBar(title: Text(page?.title ?? 'Informace')),
      body: page == null
          ? const Center(child: Text('Stránka není k dispozici.'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [MarkdownView(page.body)],
            ),
    );
  }
}
