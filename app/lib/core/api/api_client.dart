import 'dart:convert';

import 'package:dio/dio.dart';

import '../config.dart';

/// Výsledek dotazu na bundle: buď nová verze, nebo „nic nového“ (304).
sealed class BundleFetchResult {
  const BundleFetchResult();
}

class BundleUpdated extends BundleFetchResult {
  const BundleUpdated({required this.json, required this.etag});
  final String json;
  final String? etag;
}

class BundleNotModified extends BundleFetchResult {
  const BundleNotModified();
}

/// Tenký klient nad veřejným API. Žádná autentizace, jen čtení.
class ApiClient {
  ApiClient({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: AppConfig.apiBaseUrl,
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 20),
              responseType: ResponseType.plain,
            ));

  final Dio _dio;

  /// `GET /api/v1/bundle` s `If-None-Match`. 304 → [BundleNotModified].
  Future<BundleFetchResult> fetchBundle({String? etag}) async {
    final response = await _dio.get<String>(
      '/api/v1/bundle',
      options: Options(
        headers: {'If-None-Match': ?etag},
        validateStatus: (status) => status == 200 || status == 304,
      ),
    );
    if (response.statusCode == 304) return const BundleNotModified();
    return BundleUpdated(
      json: response.data ?? '',
      etag: response.headers.value('etag'),
    );
  }

  /// `GET /api/v1/news` – syrový JSON (list). Parsuje repozitář.
  Future<List<dynamic>> fetchNews() async {
    final response = await _dio.get<String>('/api/v1/news');
    return jsonDecode(response.data ?? '[]') as List<dynamic>;
  }

  /// Stáhne soubor (obrázek) na disk. Vrací false při chybě – volající
  /// pak zobrazí obrázek ze sítě, nebo placeholder.
  Future<bool> download(String url, String toPath) async {
    try {
      await _dio.download(url, toPath);
      return true;
    } on DioException {
      return false;
    }
  }
}
