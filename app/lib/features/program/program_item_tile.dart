import 'package:flutter/material.dart';

import '../../app/router.dart';
import '../../core/format.dart';
import '../../core/models/bundle.dart';

/// Řádek programu: čas | název + místo. Klik → detail.
class ProgramItemTile extends StatelessWidget {
  const ProgramItemTile({super.key, required this.item, this.highlighted = false});

  final ProgramItem item;

  /// Právě probíhající položka.
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: highlighted ? theme.colorScheme.primaryContainer : Colors.transparent,
      child: InkWell(
        onTap: () => openProgramItem(context, item.id),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 56,
                child: Text(
                  Fmt.time(item.startsAt),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: highlighted ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.primary,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, style: theme.textTheme.titleMedium),
                    if (item.place.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          item.place,
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Color(0xFFC9C3B6)),
            ],
          ),
        ),
      ),
    );
  }
}
