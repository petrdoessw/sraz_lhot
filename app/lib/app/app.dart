import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/lifecycle_refresher.dart';
import '../core/providers.dart';
import '../features/update_required_screen.dart';
import 'router.dart';
import 'theme.dart';

class SjezdLhotApp extends ConsumerWidget {
  const SjezdLhotApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final updateRequired = ref.watch(updateRequiredProvider);

    return MaterialApp.router(
      title: 'Sjezd Lhot',
      theme: buildTheme(),
      routerConfig: router,
      locale: const Locale('cs'),
      supportedLocales: const [Locale('cs')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      debugShowCheckedModeBanner: false,
      builder: (context, child) => LifecycleRefresher(
        child: updateRequired ? const UpdateRequiredScreen() : child!,
      ),
    );
  }
}
