import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

/// Настройки рекламных блоков Яндекса (РСЯ).
class YandexAdsConfig {
  YandexAdsConfig._();

  static const _androidHomeUnitId = 'R-M-19821807-1';
  static const _iosHomeUnitId = 'R-M-19822010-1';

  /// Демо-блок Яндекса — на debug-сборках, чтобы не портить статистику.
  static const _demoUnitId = 'demo-banner-yandex';

  /// Реклама только на телефонах: на web/desktop плагина нет.
  static bool get isSupported {
    if (kIsWeb) return false;
    return Platform.isAndroid || Platform.isIOS;
  }

  /// Блок для главной страницы. Пусто = рекламу не показываем.
  static String get homeUnitId {
    if (!isSupported) return '';
    if (kDebugMode) return _demoUnitId;
    return Platform.isIOS ? _iosHomeUnitId : _androidHomeUnitId;
  }

  /// Через сколько карточек вставлять блок в списке объявлений.
  static const int adsListInterval = 6;
}
