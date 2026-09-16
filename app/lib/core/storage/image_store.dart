import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../api/api_client.dart';

/// Obrázky z bundlu (fotky umělců, plánek) uložené natrvalo v appce.
///
/// Backend dává souborům unikátní názvy, takže stažený obrázek se nikdy
/// nemění – stačí ho mít jednou. Díky tomu appka zůstane kompletní i po
/// akci, až se vypne server.
class ImageStore {
  ImageStore(this._api);

  final ApiClient _api;
  final _inFlight = <String, Future<File?>>{};
  Directory? _dir;

  Future<Directory> _directory() async {
    if (_dir != null) return _dir!;
    final base = await getApplicationSupportDirectory();
    final dir = Directory('${base.path}/images');
    await dir.create(recursive: true);
    return _dir = dir;
  }

  /// Lokální soubor pro URL (poslední segment cesty = název souboru na serveru).
  Future<File> fileFor(String url) async {
    final name = Uri.parse(url).pathSegments.last;
    return File('${(await _directory()).path}/$name');
  }

  /// Soubor, pokud už je stažený; jinak null a nic nestahuje.
  Future<File?> local(String url) async {
    final file = await fileFor(url);
    return await file.exists() ? file : null;
  }

  /// Vrátí lokální soubor; když chybí, stáhne ho. Souběžné požadavky na
  /// stejnou URL sdílejí jedno stahování.
  Future<File?> ensure(String url) {
    return _inFlight.putIfAbsent(url, () async {
      try {
        final file = await fileFor(url);
        if (await file.exists()) return file;
        final tmp = File('${file.path}.part');
        if (!await _api.download(url, tmp.path)) {
          if (await tmp.exists()) await tmp.delete();
          return null;
        }
        await tmp.rename(file.path);
        return file;
      } finally {
        _inFlight.remove(url);
      }
    });
  }

  /// Po stažení nového bundlu: dotáhnout vše, co ještě nemáme. Chyby se
  /// ignorují – obrázek se zobrazí ze sítě, až bude signál.
  Future<void> prefetch(Iterable<String> urls) async {
    for (final url in urls) {
      await ensure(url);
    }
  }
}
