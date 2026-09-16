import 'dart:convert';

import '../api/api_client.dart';
import '../models/bundle.dart';
import '../storage/bundle_store.dart';
import '../storage/image_store.dart';

/// Zdroj pravdy pro obsah appky. Viz PLAN.md, „Chování offline“.
class BundleRepository {
  BundleRepository(this._api, this._store, this._images);

  final ApiClient _api;
  final BundleStore _store;
  final ImageStore _images;

  /// Okamžitě dostupný bundle: z disku, jinak snapshot z assetů.
  Future<Bundle> loadLocal() async {
    final local = await _store.readLocal();
    if (local != null) {
      try {
        return _parse(local);
      } on FormatException {
        // Poškozený soubor – níže spadneme na asset, další refresh ho přepíše.
      }
    }
    return _parse(await _store.readAsset());
  }

  /// Zeptá se serveru na novější verzi. Vrací nový bundle, nebo null když
  /// server vrátil 304 / není dostupný. Nikdy nevyhazuje – offline je
  /// normální stav.
  Future<Bundle?> refresh({required int currentVersion}) async {
    final etag = await _store.readEtag();
    final BundleFetchResult result;
    try {
      result = await _api.fetchBundle(etag: etag);
    } catch (_) {
      return null;
    }

    switch (result) {
      case BundleNotModified():
        return null;
      case BundleUpdated(:final json, :final etag):
        final Bundle bundle;
        try {
          bundle = _parse(json);
        } on FormatException {
          return null;
        }
        // Server může vrátit 200 i pro stejnou verzi (např. po smazání ETagu).
        if (bundle.version <= currentVersion) {
          await _store.write(json, etag);
          return null;
        }
        await _store.write(json, etag);
        // Obrázky na pozadí – nečekáme, UI se překreslí, až budou.
        // ignore: unawaited_futures
        _images.prefetch(_imageUrls(bundle));
        return bundle;
    }
  }

  /// Dotáhnout obrázky i pro bundle, který přišel z disku/assetu
  /// (např. po reinstalaci, nebo když se stahování dřív nepovedlo).
  Future<void> prefetchImages(Bundle bundle) => _images.prefetch(_imageUrls(bundle));

  static Bundle _parse(String json) {
    final decoded = jsonDecode(json);
    if (decoded is! Map<String, dynamic>) throw const FormatException('bundle není objekt');
    return Bundle.fromJson(decoded);
  }

  static Iterable<String> _imageUrls(Bundle bundle) sync* {
    if (bundle.event.mapImageUrl case final url?) yield url;
    for (final a in bundle.artists) {
      if (a.photoUrl case final url?) yield url;
    }
  }
}
