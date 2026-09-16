import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'api/api_client.dart';
import 'config.dart';
import 'models/bundle.dart';
import 'models/news_item.dart';
import 'repositories/bundle_repository.dart';
import 'repositories/news_repository.dart';
import 'storage/bundle_store.dart';
import 'storage/image_store.dart';

// ---------- infrastruktura ----------

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());
final bundleStoreProvider = Provider<BundleStore>((ref) => BundleStore());
final imageStoreProvider = Provider<ImageStore>((ref) => ImageStore(ref.watch(apiClientProvider)));

final bundleRepositoryProvider = Provider<BundleRepository>((ref) => BundleRepository(
      ref.watch(apiClientProvider),
      ref.watch(bundleStoreProvider),
      ref.watch(imageStoreProvider),
    ));

final newsRepositoryProvider = Provider<NewsRepository>((ref) => NewsRepository(ref.watch(apiClientProvider)));

// ---------- bundle ----------

/// Obsah appky. Načte se okamžitě z disku/assetu; [BundleNotifier.refresh]
/// pak na pozadí zkusí novější verzi (volá [LifecycleRefresher]).
final bundleProvider = AsyncNotifierProvider<BundleNotifier, Bundle>(BundleNotifier.new);

class BundleNotifier extends AsyncNotifier<Bundle> {
  DateTime? _lastAttempt;

  @override
  Future<Bundle> build() async {
    final repo = ref.read(bundleRepositoryProvider);
    final bundle = await repo.loadLocal();
    // Obrázky pro lokální bundle (po reinstalaci, nebo když dřív nebyl signál).
    // ignore: unawaited_futures
    repo.prefetchImages(bundle);
    return bundle;
  }

  /// Zkusí stáhnout novější bundle. Bez [force] nejvýš jednou za
  /// [AppConfig.refreshThrottle]. Offline = tiše nic.
  Future<void> refresh({bool force = false}) async {
    final current = state.valueOrNull;
    if (current == null) return;

    final now = DateTime.now();
    if (!force && _lastAttempt != null && now.difference(_lastAttempt!) < AppConfig.refreshThrottle) {
      return;
    }
    _lastAttempt = now;

    final updated = await ref.read(bundleRepositoryProvider).refresh(currentVersion: current.version);
    if (updated != null) state = AsyncData(updated);
  }
}

// ---------- aktuality ----------

final newsProvider = AsyncNotifierProvider<NewsNotifier, List<NewsItem>>(NewsNotifier.new);

class NewsNotifier extends AsyncNotifier<List<NewsItem>> {
  @override
  Future<List<NewsItem>> build() => ref.read(newsRepositoryProvider).loadCached();

  /// Stáhne čerstvé aktuality. Při chybě nechá poslední známý stav a vrátí
  /// false, ať může UI ukázat „nepodařilo se obnovit“.
  Future<bool> refresh() async {
    try {
      state = AsyncData(await ref.read(newsRepositoryProvider).fetch());
      return true;
    } catch (_) {
      return false;
    }
  }
}

// ---------- čas ----------

/// „Teď“, obnovované každých 30 s – pro „právě hraje“ a banner po akci.
final nowProvider = StreamProvider<DateTime>((ref) async* {
  yield DateTime.now();
  yield* Stream.periodic(const Duration(seconds: 30), (_) => DateTime.now());
});

class NowPlaying {
  const NowPlaying({this.current, this.next});
  final ProgramItem? current;
  final ProgramItem? next;
}

/// Právě probíhající a následující položka programu.
final nowPlayingProvider = Provider<NowPlaying>((ref) {
  final bundle = ref.watch(bundleProvider).valueOrNull;
  final now = ref.watch(nowProvider).valueOrNull ?? DateTime.now();
  if (bundle == null) return const NowPlaying();

  ProgramItem? current;
  ProgramItem? next;
  for (final item in bundle.program) {
    if (!item.startsAt.isAfter(now)) {
      // Program nemá konce – položka „hraje“ jen omezenou dobu od začátku.
      if (now.difference(item.startsAt.utc) < AppConfig.nowPlayingWindow) current = item;
    } else {
      next = item;
      break;
    }
  }
  return NowPlaying(current: current, next: next);
});

// ---------- verze appky ----------

final appVersionProvider = FutureProvider<String>((ref) async => (await PackageInfo.fromPlatform()).version);

/// True, když bundle vyžaduje novější appku, než je nainstalovaná.
final updateRequiredProvider = Provider<bool>((ref) {
  final bundle = ref.watch(bundleProvider).valueOrNull;
  final installed = ref.watch(appVersionProvider).valueOrNull;
  if (bundle == null || installed == null) return false;
  return _compareVersions(installed, bundle.minAppVersion) < 0;
});

int _compareVersions(String a, String b) {
  List<int> parts(String v) =>
      v.split('+').first.split('.').map((p) => int.tryParse(p) ?? 0).toList();
  final pa = parts(a);
  final pb = parts(b);
  for (var i = 0; i < 3; i++) {
    final x = i < pa.length ? pa[i] : 0;
    final y = i < pb.length ? pb[i] : 0;
    if (x != y) return x.compareTo(y);
  }
  return 0;
}
