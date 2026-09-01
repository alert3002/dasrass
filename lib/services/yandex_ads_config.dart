import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

/// Настройки рекламных блоков Яндекса (РСЯ).
class YandexAdsConfig {
  YandexAdsConfig._();

  /// Баннер на главной (вместо слайдера в приложении).
  static const _androidBannerUnitId = 'R-M-19821807-5';
  static const _iosBannerUnitId = 'R-M-19822010-4';

  /// Плитка между объявлениями в списках.
  static const _androidListUnitId = 'R-M-19821807-4';
  static const _iosListUnitId = 'R-M-19822010-3';

  /// Демо-блок Яндекса — на debug-сборках, чтобы не портить статистику.
  static const _demoUnitId = 'demo-banner-yandex';

  /// Реклама только на телефонах: на web/desktop плагина нет.
  static bool get isSupported {
    if (kIsWeb) return false;
    return Platform.isAndroid || Platform.isIOS;
  }

  /// Проверка настоящих блоков на debug-сборке:
  /// flutter run --dart-define=YANDEX_ADS_REAL=true
  static const _forceRealIds = bool.fromEnvironment('YANDEX_ADS_REAL');

  static String _resolve(String androidId, String iosId) {
    if (!isSupported) return '';
    if (kDebugMode && !_forceRealIds) return _demoUnitId;
    return Platform.isIOS ? iosId : androidId;
  }

  /// Верхний баннер на главной.
  static String get homeBannerUnitId =>
      _resolve(_androidBannerUnitId, _iosBannerUnitId);

  /// Реклама между карточками объявлений.
  static String get listUnitId => _resolve(_androidListUnitId, _iosListUnitId);

  /// Через сколько карточек вставлять блок в списке объявлений.
  static const int adsListInterval = 6;
}
