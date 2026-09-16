import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Markdown z adminu (info stránky, aktuality). Odkazy se otevírají mimo appku.
class MarkdownView extends StatelessWidget {
  const MarkdownView(this.data, {super.key});

  final String data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MarkdownBody(
      data: data,
      selectable: false,
      styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
        p: theme.textTheme.bodyLarge,
        h1: theme.textTheme.headlineSmall,
        h2: theme.textTheme.titleLarge,
        h3: theme.textTheme.titleMedium,
        a: TextStyle(color: theme.colorScheme.primary, decoration: TextDecoration.underline),
        blockSpacing: 12,
      ),
      onTapLink: (text, href, title) => openExternal(href),
    );
  }
}

/// Otevře URL v prohlížeči / příslušné appce (Spotify, Instagram…).
Future<void> openExternal(String? href) async {
  if (href == null) return;
  final uri = Uri.tryParse(href);
  if (uri == null) return;
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}
