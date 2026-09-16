import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../api/api_client.dart';
import '../models/news_item.dart';

/// Aktuality: poslední odpověď serveru se drží na disku, aby se offline
/// ukázalo aspoň to, co uživatel viděl naposledy.
class NewsRepository {
  NewsRepository(this._api);

  final ApiClient _api;

  Future<File> _cacheFile() async {
    final base = await getApplicationSupportDirectory();
    return File('${base.path}/news.json');
  }

  Future<List<NewsItem>> loadCached() async {
    final file = await _cacheFile();
    if (!await file.exists()) return const [];
    try {
      return NewsItem.listFromJson(jsonDecode(await file.readAsString()) as List<dynamic>);
    } catch (_) {
      return const [];
    }
  }

  /// Stáhne aktuality; při chybě vyhodí – volající rozhodne, jestli ukázat
  /// cache, nebo chybu.
  Future<List<NewsItem>> fetch() async {
    final json = await _api.fetchNews();
    final items = NewsItem.listFromJson(json);
    final file = await _cacheFile();
    await file.writeAsString(jsonEncode(json), flush: true);
    return items;
  }
}
