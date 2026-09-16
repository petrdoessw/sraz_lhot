import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

/// Při startu a při každém návratu appky do popředí zkusí stáhnout nový
/// bundle a aktuality. Throttling řeší notifiery.
class LifecycleRefresher extends ConsumerStatefulWidget {
  const LifecycleRefresher({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LifecycleRefresher> createState() => _LifecycleRefresherState();
}

class _LifecycleRefresherState extends ConsumerState<LifecycleRefresher> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Bundle se nejdřív musí načíst z disku; refresh naváže, až je k dispozici.
    ref.listenManual(bundleProvider, (previous, next) {
      if (previous?.hasValue != true && next.hasValue) _refresh(force: true);
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  void _refresh({bool force = false}) {
    ref.read(bundleProvider.notifier).refresh(force: force);
    ref.read(newsProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
