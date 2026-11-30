import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

/// Настройки рекламных блоков Яндекса (РСЯ).
///
/// App ID (из кабинета РСЯ):
/// - Android: 19821807 (`com.dastrass.dastrass_app`)
/// - iOS: 19822010 (`com.dastrass.dastrassApp`)
class YandexAdsConfig {
  YandexAdsConfig._();

  /// Баннер на главной (як саҳифа дар карусели слайдер).
  static const _androidBannerUnitId = 'R-M-19821807-6';
  static const _iosBannerUnitId = 'R-M-19822010-5';

  /// Плитка между объявлениями в списках.
  static const _androidListUnitId = 'R-M-19821807-7';
  static const _iosListUnitId = 'R-M-19822010-6';

  /// Реклама только на телефонах: на web/desktop плагина нет.
  static bool get isSupported {
    if (kIsWeb) return false;
    return Platform.isAndroid || Platform.isIOS;
  }

  static String _resolve(String androidId, String iosId) {
    if (!isSupported) return '';
    return Platform.isIOS ? iosId : androidId;
  }

  /// Верхний баннер на главной.
  static String get homeBannerUnitId =>
      _resolve(_androidBannerUnitId, _iosBannerUnitId);

  /// Реклама между карточками объявлений.
  static String get listUnitId => _resolve(_androidListUnitId, _iosListUnitId);

  /// Через сколько объявлений вставлять полный баннер (место 2 карточек).
  static const int adsListInterval = 8;
}
