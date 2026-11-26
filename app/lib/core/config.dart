import 'dart:io';

/// Konfigurace prostředí. V produkci se předává při buildu:
///   flutter build apk --dart-define=API_BASE_URL=https://sraz.example.cz
/// Bez ní míří appka na lokální backend (F5 ve VS / `dotnet run` na portu 5279,
/// viz backend/src/SrazLhot.Web/Properties/launchSettings.json).
class AppConfig {
  AppConfig._();

  static const _fromDefine = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    if (_fromDefine.isNotEmpty) return _fromDefine;
    // Android emulátor vidí hostitelský localhost jako 10.0.2.2.
    if (Platform.isAndroid) return 'http://10.0.2.2:5279';
    return 'http://localhost:5279';
  }

  /// Jak často nejdřív zkoušet nový bundle při návratu do popředí.
  static const refreshThrottle = Duration(minutes: 5);

  /// Položka programu se bere jako „právě hraje“ nejdéle takhle dlouho od začátku
  /// (program nemá časy konce).
  static const nowPlayingWindow = Duration(hours: 3);
}
