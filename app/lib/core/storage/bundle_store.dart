import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Bundle uložený na disku + ETag poslední stažené verze.
///
/// Pořadí při startu: disk → asset (`assets/data/bundle.json`, snapshot
/// z doby releasu). Asset zaručí, že první spuštění na louce bez signálu
/// ukáže program.
class BundleStore {
  static const _assetPath = 'assets/data/bundle.json';

  Directory? _dir;

  Future<Directory> _directory() async {
    if (_dir != null) return _dir!;
    final base = await getApplicationSupportDirectory();
    final dir = Directory('${base.path}/bundle');
    await dir.create(recursive: true);
    return _dir = dir;
  }

  Future<File> _jsonFile() async => File('${(await _directory()).path}/bundle.json');
  Future<File> _etagFile() async => File('${(await _directory()).path}/bundle.etag');

  /// JSON z disku, nebo null když ještě nic staženo nebylo.
  Future<String?> readLocal() async {
    final file = await _jsonFile();
    if (!await file.exists()) return null;
    try {
      return await file.readAsString();
    } on FileSystemException {
      return null;
    }
  }

  Future<String?> readEtag() async {
    final file = await _etagFile();
    if (!await file.exists()) return null;
    final value = (await file.readAsString()).trim();
    return value.isEmpty ? null : value;
  }

  Future<String> readAsset() => rootBundle.loadString(_assetPath);

  /// Zapisuje přes dočasný soubor, ať pád uprostřed zápisu nerozbije cache.
  Future<void> write(String json, String? etag) async {
    final target = await _jsonFile();
    final tmp = File('${target.path}.tmp');
    await tmp.writeAsString(json, flush: true);
    await tmp.rename(target.path);

    final etagFile = await _etagFile();
    if (etag == null) {
      if (await etagFile.exists()) await etagFile.delete();
    } else {
      await etagFile.writeAsString(etag, flush: true);
    }
  }
}
