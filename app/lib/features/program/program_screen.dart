import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/models/bundle.dart';
import '../../core/providers.dart';
import '../../core/widgets/error_view.dart';
import 'program_item_tile.dart';

/// Program po dnech – záložka na každý den, pod ní lineární seznam.
class ProgramScreen extends ConsumerWidget {
  const ProgramScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bundle = ref.watch(bundleProvider);
    return bundle.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(appBar: AppBar(title: const Text('Program')), body: ErrorView(error: e)),
      data: (b) => _ProgramTabs(bundle: b),
    );
  }
}

class _ProgramTabs extends ConsumerStatefulWidget {
  const _ProgramTabs({required this.bundle});

  final Bundle bundle;

  @override
  ConsumerState<_ProgramTabs> createState() => _ProgramTabsState();
}

class _ProgramTabsState extends ConsumerState<_ProgramTabs> with SingleTickerProviderStateMixin {
  late TabController _tabs;

  List<DateTime> get _days => widget.bundle.programDays;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: _days.length, vsync: this, initialIndex: _initialIndex());
  }

  @override
  void didUpdateWidget(covariant _ProgramTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bundle.programDays.length != _days.length) {
      _tabs.dispose();
      _tabs = TabController(length: _days.length, vsync: this, initialIndex: _initialIndex());
    }
  }

  /// Během akce otevřít dnešní den, jinak první.
  int _initialIndex() {
    final today = DateTime.now();
    final index = _days.indexWhere((d) => d.year == today.year && d.month == today.month && d.day == today.day);
    return index < 0 ? 0 : index;
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final days = _days;
    final current = ref.watch(nowPlayingProvider).current;

    if (days.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Program')),
        body: const Center(child: Text('Program zatím není zveřejněný.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Program'),
        bottom: TabBar(
          controller: _tabs,
          isScrollable: days.length > 4,
          tabAlignment: days.length > 4 ? TabAlignment.start : TabAlignment.fill,
          tabs: [for (final d in days) Tab(text: Fmt.day(d))],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          for (final d in days)
            _DayList(items: widget.bundle.programOn(d), currentId: current?.id),
        ],
      ),
    );
  }
}

class _DayList extends StatelessWidget {
  const _DayList({required this.items, required this.currentId});

  final List<ProgramItem> items;
  final int? currentId;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: items.length,
      separatorBuilder: (_, _) => const Divider(indent: 16, endIndent: 16),
      itemBuilder: (context, i) => ProgramItemTile(item: items[i], highlighted: items[i].id == currentId),
    );
  }
}
